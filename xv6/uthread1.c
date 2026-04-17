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
  int sp;                 // 스택 포인터
  char stack[STACK_SIZE]; // 스레드 스택
  int state;              // FREE, RUNNING, RUNNABLE
} thread_t, *thread_p;

static thread_t all_thread[MAX_THREAD];
thread_p current_thread;
thread_p next_thread;

extern void thread_switch(void);
static void thread_schedule(void);

/* [수정] 선배님 버전의 Exit 로직이 반영된 mythread */
static void 
mythread(void)
{
  int i;
  // 스레드 시작 시 본인을 RUNNABLE로 설정
  current_thread->state = RUNNABLE;

  // 무한 루프 대신 100번만 실행 
  for (i = 0; i < 100; i++) {
    printf(1, "my thread 0x%x\n", (int)current_thread);
    
    // 루프 중간중간 상태를 RUNNABLE로 갱신
    current_thread->state = RUNNABLE;

    // 너무 빨리 끝나면 교차 출력이 안 보일 수 있으니 짧은 지연 루프
    for (int j = 0; j < 100000; j++); 
  }

  // 루프 종료 후 퇴근 보고 
  printf(1, "my thread: exit\n");

  // 상태를 FREE로 변경하고 다음 스레드에게 양보 
  current_thread->state = FREE;
  thread_schedule();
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
  t->sp -= 32; 
  t->state = RUNNABLE;
}

/* thread_init: 시스템 콜 호출 및 메인 스레드 설정 */
void 
thread_init(void)
{
  uthread_init((int)thread_schedule);
  current_thread = &all_thread[0];
  current_thread->state = RUNNING; 
}

/* 스케줄러 구현 */
static void 
thread_schedule(void)
{
  thread_p t;
  int found = 0;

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

  /* 메인 스레드는 계속 대기 */
  while (1) {
     // 만약 모든 서브 스레드가 FREE가 되었는지 체크하고 exit() 하고 싶다면 
     // 여기에 체크 로직을 넣을 수 있지만, 일단은 원본 흐름을 유지합니다.
     // (Ctrl+C로 끄거나, 타이머 인터럽트가 계속 돌게 둠)
  }
  exit();
}