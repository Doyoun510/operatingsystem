#include "types.h"
#include "stat.h"
#include "user.h"

/* 스레드 상태 정의 */
#define FREE        0x0
#define RUNNABLE    0x1
#define RUNNING     0x2

#define STACK_SIZE  8192
#define MAX_THREAD  4

struct thread {
  uint sp;                // 스택 포인터 (반드시 첫 번째 필드여야 함)
  char stack[STACK_SIZE]; // 스레드 전용 스택
  int state;              // 스레드 상태
  int tid;                // 스레드 ID
};

struct thread all_thread[MAX_THREAD];
struct thread *current_thread;
struct thread *next_thread;
extern void thread_switch(void);
static void thread_schedule(void);

/* 스케줄러: 다음 실행할 스레드를 찾아 교체함 */
static void 
thread_schedule(void)
{
  struct thread *t;
  next_thread = 0;

  // 1. 현재 스레드 다음부터 순회하며 RUNNABLE 스레드 찾기
  for (t = current_thread + 1; t < &all_thread[MAX_THREAD]; t++) {
    if (t->state == RUNNABLE) {
      next_thread = t;
      break;
    }
  }

  // 2. 못 찾았으면 처음부터 다시 현재 스레드까지 순회
  if (!next_thread) {
    for (t = all_thread; t <= current_thread; t++) {
      if (t->state == RUNNABLE) {
        next_thread = t;
        break;
      }
    }
  }

  // 3. 스위칭 수행 및 플래그 리셋
  if (next_thread) {
    // 커널의 is_scheduling 플래그를 0으로 리셋
    // 다음 스레드가 현재와 같더라도, 일단 스케줄러가 호출되었다면 
    // 다음 타이머 인터럽트를 받기 위해 반드시 리셋해야 합니다.
    uthread_reset(); 

    if (next_thread != current_thread) {
      next_thread->state = RUNNING;
      // thread_switch()는 어셈블리에서 current_thread와 next_thread를 사용
      thread_switch();
    }
  } else {
    printf(2, "thread_schedule: no runnable threads\n");
    exit();
  }
}

/* 스레드 생성: 함수 주소를 받아 스택을 초기화함 */
int 
thread_create(void (*func)()) 
{
  struct thread *t;

  for (t = all_thread; t < &all_thread[MAX_THREAD]; t++) {
    if (t->state == FREE) break;
  }
  
  if (t >= &all_thread[MAX_THREAD]) return -1;

  // 스택 초기화 로직
  t->sp = (uint)t->stack + STACK_SIZE; // 스택 꼭대기
  t->sp -= 4;                          // 1. 리턴 주소 자리 마련 (ret가 꺼내갈 자리)
  *(uint*)(t->sp) = (uint)func;        // 2. 실행할 함수(mythread) 주소를 넣음
  t->sp -= 32;                         // 3. pushal 자리를 비움 (popal이 먹고 버릴 32바이트 공간)
  
  t->state = RUNNABLE;
  return 0;
}

/* 테스트용 스레드 함수 */
void 
mythread(void)
{
  int i;
  for (i = 0; i < 100; i++) {
    printf(1, "my thread %d: hello\n", current_thread->tid);
    // 타이머 인터럽트가 발생하면 자동으로 thread_schedule이 호출됨
    // 만약 인터럽트가 너무 느리면 강제로 넘기기 위해 sleep(1) 등을 쓸 수 있음
  }
  current_thread->state = FREE;
  thread_schedule();
}

int 
main(int argc, char *argv[]) 
{
  // 1. 커널에 스케줄러 주소 등록 (시스템 콜)
  uthread_init((int)thread_schedule);

  // 2. 메인 스레드(0번) 초기화
  current_thread = &all_thread[0];
  current_thread->state = RUNNING;
  current_thread->tid = 0;

  // 3. 추가 스레드 생성
  thread_create(mythread);
  thread_create(mythread);

  // 4. 스케줄링 시작
  thread_schedule();

  return 0;
}