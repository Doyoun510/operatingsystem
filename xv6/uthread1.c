#include "types.h"
#include "stat.h"
#include "user.h"

/* 1. 기본 설정 및 구조체 정의 */
#define FREE        0x0
#define RUNNING     0x1
#define RUNNABLE    0x2
#define STACK_SIZE  8192
#define MAX_THREAD  4

typedef struct thread {
  int sp;                // 스택 포인터
  char stack[STACK_SIZE]; // 스레드 스택
  int state;             // FREE, RUNNING, RUNNABLE
} thread_t, *thread_p;

static thread_t all_thread[MAX_THREAD];
thread_p current_thread;
thread_p next_thread;

// uthread_switch.S에 정의된 함수
extern void thread_switch(void);

/* [보고서 1, 3번] thread_schedule 선언을 위로 올림 (위치 변경) */
static void thread_schedule(void);

/* [보고서 4번] mythread 함수 내부에 RUNNABLE 설정 추가 */
static void 
mythread(void)
{
  while (1) {
    // [운영체제 2] 스레드가 스스로 본인 상태를 RUNNABLE로 설정
    // 타이머 인터럽트가 발생했을 때 스케줄러가 이 스레드를 선택할 수 있게 함
    current_thread->state = RUNNABLE;
    
    printf(1, "my thread running\n");
    printf(1, "my thread 0x%x\n", (int)current_thread);
    
    // 시간 지연 루프
    for (int i = 0; i < 1000000; i++) {
        if(i % 100000 == 0) {
             // 루프 도중에도 상태를 RUNNABLE로 유지하여 스케줄링 대비
             current_thread->state = RUNNABLE;
        }
    }
  }
}

/* 스레드 생성 함수 */
void 
thread_create(void (*func)())
{
  thread_p t;
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
    if (t->state == FREE) break;
  }
  t->sp = (int)(t->stack + STACK_SIZE);
  t->sp -= 4;
  *(int*)(t->sp) = (int)func;
  t->sp -= 32; // pushal 공간
  t->state = RUNNABLE;
}

/* [보고서 2번] thread_init: 시스템 콜 호출 및 메인 스레드 설정 */
void 
thread_init(void)
{
  // [운영체제 1] 타입캐스팅하여 스케줄러 주소를 커널에 전달
  uthread_init((int)thread_schedule);

  // 메인 스레드(0번) 설정
  current_thread = &all_thread[0];
  current_thread->state = RUNNING; // 메인은 RUNNING 상태 유지 (종료 방지)
}

/* 스케줄러 구현 (이미지 2aafa6.png 로직 반영) */
static void 
thread_schedule(void)
{
  thread_p t;
  int found = 0;

  // 다음 RUNNABLE 스레드 찾기
  for (t = current_thread + 1; t < all_thread + MAX_THREAD; t++) {
    if (t->state == RUNNABLE) {
      next_thread = t;
      found = 1;
      break;
    }
  }
  if (!found) {
    for (t = all_thread; t <= current_thread; t++) {
      if (t->state == RUNNABLE) {
        next_thread = t;
        found = 1;
        break;
      }
    }
  }

  if (found) {
    if (current_thread != next_thread) {
      next_thread->state = RUNNING;
      // [중요] 스위칭 전 현재 상태를 RUNNABLE로 바꾸지 않음 (메인 보호 및 인터럽트 로직용)
      thread_switch();
    } else {
      next_thread = 0;
    }
  }

}

int 
main(int argc, char *argv[]) 
{
  thread_init(); 
  
  thread_create(mythread);
  thread_create(mythread);

  printf(1, "Main thread starting...\n");

  while (1) {
    // 메인 스레드는 계속 실행 중(RUNNING) 상태
    // 타이머 인터럽트가 발생하면 커널이 이 흐름을 끊고 thread_schedule로 점프시킴
  }
  exit();
}