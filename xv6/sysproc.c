#include "types.h"
#include "x86.h"
#include "defs.h"
#include "date.h"
#include "param.h"
#include "memlayout.h"
#include "mmu.h"
#include "proc.h"

int
sys_fork(void)
{
  return fork();
}

int
sys_exit(void)
{
  exit();
  return 0;  // not reached
}

int
sys_wait(void)
{
  return wait();
}

int
sys_kill(void)
{
  int pid;

  if(argint(0, &pid) < 0)
    return -1;
  return kill(pid);
}

int
sys_getpid(void)
{
  return myproc()->pid;
}

int
sys_sbrk(void)
{
  int addr;
  int n;

  if(argint(0, &n) < 0)
    return -1;
  addr = myproc()->sz;
  if(growproc(n) < 0)
    return -1;
  return addr;
}

int
sys_sleep(void)
{
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
    return -1;
  acquire(&tickslock);
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

int
sys_exit2(void)
{
  int status;
  // 유저가 넘긴 첫 번째 인자(status)를 정수형으로 가져옵니다.
  if(argint(0, &status) < 0)
    return -1;
  
  exit2(status);
  return 0;  // not reached
}

int
sys_wait2(void)
{
  int *status;
  // 유저가 넘긴 첫 번째 인자(포인터 주소)를 가져옵니다.
  if(argptr(0, (void*)&status, sizeof(int)) < 0)
    return -1;
  
  return wait2(status);
}

// sysproc.c
int
sys_uthread_init(void)
{
  int addr;
  if(argint(0, &addr) < 0) // 유저가 보낸 주소값을 읽어옴
    return -1;

  myproc()->scheduler = (uint)addr; // proc 구조체에 저장
  myproc()->is_scheduling = 0;    // 플래그 초기화
  return 0;
}

// sysproc.c
int
sys_uthread_reset(void)
{
  myproc()->is_scheduling = 0; // 플래그를 다시 0으로 초기화
  return 0;
}