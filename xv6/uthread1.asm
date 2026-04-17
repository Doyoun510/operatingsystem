
_uthread1:     file format elf32-i386


Disassembly of section .text:

00000000 <mythread>:
static void thread_schedule(void);

/* [수정] 선배님 버전의 Exit 로직이 반영된 mythread */
static void 
mythread(void)
{
   0:	55                   	push   %ebp
   1:	89 e5                	mov    %esp,%ebp
   3:	83 ec 18             	sub    $0x18,%esp
  int i;
  // 스레드 시작 시 본인을 RUNNABLE로 설정
  current_thread->state = RUNNABLE;
   6:	a1 00 0d 00 00       	mov    0xd00,%eax
   b:	c7 80 04 20 00 00 02 	movl   $0x2,0x2004(%eax)
  12:	00 00 00 

  // 무한 루프 대신 100번만 실행 
  for (i = 0; i < 100; i++) {
  15:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  1c:	eb 41                	jmp    5f <mythread+0x5f>
    printf(1, "my thread 0x%x\n", (int)current_thread);
  1e:	a1 00 0d 00 00       	mov    0xd00,%eax
  23:	83 ec 04             	sub    $0x4,%esp
  26:	50                   	push   %eax
  27:	68 e7 09 00 00       	push   $0x9e7
  2c:	6a 01                	push   $0x1
  2e:	e8 fd 05 00 00       	call   630 <printf>
  33:	83 c4 10             	add    $0x10,%esp
    
    // 루프 중간중간 상태를 RUNNABLE로 갱신
    current_thread->state = RUNNABLE;
  36:	a1 00 0d 00 00       	mov    0xd00,%eax
  3b:	c7 80 04 20 00 00 02 	movl   $0x2,0x2004(%eax)
  42:	00 00 00 

    // 너무 빨리 끝나면 교차 출력이 안 보일 수 있으니 짧은 지연 루프
    for (int j = 0; j < 100000; j++); 
  45:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  4c:	eb 04                	jmp    52 <mythread+0x52>
  4e:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
  52:	81 7d f0 9f 86 01 00 	cmpl   $0x1869f,-0x10(%ebp)
  59:	7e f3                	jle    4e <mythread+0x4e>
  for (i = 0; i < 100; i++) {
  5b:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
  5f:	83 7d f4 63          	cmpl   $0x63,-0xc(%ebp)
  63:	7e b9                	jle    1e <mythread+0x1e>
  }

  // 루프 종료 후 퇴근 보고 
  printf(1, "my thread: exit\n");
  65:	83 ec 08             	sub    $0x8,%esp
  68:	68 f7 09 00 00       	push   $0x9f7
  6d:	6a 01                	push   $0x1
  6f:	e8 bc 05 00 00       	call   630 <printf>
  74:	83 c4 10             	add    $0x10,%esp

  // 상태를 FREE로 변경하고 다음 스레드에게 양보 
  current_thread->state = FREE;
  77:	a1 00 0d 00 00       	mov    0xd00,%eax
  7c:	c7 80 04 20 00 00 00 	movl   $0x0,0x2004(%eax)
  83:	00 00 00 
  thread_schedule();
  86:	e8 ae 00 00 00       	call   139 <thread_schedule>
}
  8b:	90                   	nop
  8c:	c9                   	leave
  8d:	c3                   	ret

0000008e <thread_create>:

/* 스레드 생성 함수 */
void 
thread_create(void (*func)())
{
  8e:	55                   	push   %ebp
  8f:	89 e5                	mov    %esp,%ebp
  91:	83 ec 10             	sub    $0x10,%esp
  thread_p t;
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  94:	c7 45 fc 20 0d 00 00 	movl   $0xd20,-0x4(%ebp)
  9b:	eb 14                	jmp    b1 <thread_create+0x23>
    if (t->state == FREE) break;
  9d:	8b 45 fc             	mov    -0x4(%ebp),%eax
  a0:	8b 80 04 20 00 00    	mov    0x2004(%eax),%eax
  a6:	85 c0                	test   %eax,%eax
  a8:	74 13                	je     bd <thread_create+0x2f>
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  aa:	81 45 fc 08 20 00 00 	addl   $0x2008,-0x4(%ebp)
  b1:	b8 40 8d 00 00       	mov    $0x8d40,%eax
  b6:	39 45 fc             	cmp    %eax,-0x4(%ebp)
  b9:	72 e2                	jb     9d <thread_create+0xf>
  bb:	eb 01                	jmp    be <thread_create+0x30>
    if (t->state == FREE) break;
  bd:	90                   	nop
  }
  t->sp = (int)(t->stack + STACK_SIZE);
  be:	8b 45 fc             	mov    -0x4(%ebp),%eax
  c1:	83 c0 04             	add    $0x4,%eax
  c4:	05 00 20 00 00       	add    $0x2000,%eax
  c9:	89 c2                	mov    %eax,%edx
  cb:	8b 45 fc             	mov    -0x4(%ebp),%eax
  ce:	89 10                	mov    %edx,(%eax)
  t->sp -= 4;
  d0:	8b 45 fc             	mov    -0x4(%ebp),%eax
  d3:	8b 00                	mov    (%eax),%eax
  d5:	8d 50 fc             	lea    -0x4(%eax),%edx
  d8:	8b 45 fc             	mov    -0x4(%ebp),%eax
  db:	89 10                	mov    %edx,(%eax)
  *(int*)(t->sp) = (int)func;
  dd:	8b 45 fc             	mov    -0x4(%ebp),%eax
  e0:	8b 00                	mov    (%eax),%eax
  e2:	89 c2                	mov    %eax,%edx
  e4:	8b 45 08             	mov    0x8(%ebp),%eax
  e7:	89 02                	mov    %eax,(%edx)
  t->sp -= 32; 
  e9:	8b 45 fc             	mov    -0x4(%ebp),%eax
  ec:	8b 00                	mov    (%eax),%eax
  ee:	8d 50 e0             	lea    -0x20(%eax),%edx
  f1:	8b 45 fc             	mov    -0x4(%ebp),%eax
  f4:	89 10                	mov    %edx,(%eax)
  t->state = RUNNABLE;
  f6:	8b 45 fc             	mov    -0x4(%ebp),%eax
  f9:	c7 80 04 20 00 00 02 	movl   $0x2,0x2004(%eax)
 100:	00 00 00 
}
 103:	90                   	nop
 104:	c9                   	leave
 105:	c3                   	ret

00000106 <thread_init>:

/* thread_init: 시스템 콜 호출 및 메인 스레드 설정 */
void 
thread_init(void)
{
 106:	55                   	push   %ebp
 107:	89 e5                	mov    %esp,%ebp
 109:	83 ec 08             	sub    $0x8,%esp
  uthread_init((int)thread_schedule);
 10c:	b8 39 01 00 00       	mov    $0x139,%eax
 111:	83 ec 0c             	sub    $0xc,%esp
 114:	50                   	push   %eax
 115:	e8 3a 04 00 00       	call   554 <uthread_init>
 11a:	83 c4 10             	add    $0x10,%esp
  current_thread = &all_thread[0];
 11d:	c7 05 00 0d 00 00 20 	movl   $0xd20,0xd00
 124:	0d 00 00 
  current_thread->state = RUNNING; 
 127:	a1 00 0d 00 00       	mov    0xd00,%eax
 12c:	c7 80 04 20 00 00 01 	movl   $0x1,0x2004(%eax)
 133:	00 00 00 
}
 136:	90                   	nop
 137:	c9                   	leave
 138:	c3                   	ret

00000139 <thread_schedule>:

/* 스케줄러 구현 */
static void 
thread_schedule(void)
{
 139:	55                   	push   %ebp
 13a:	89 e5                	mov    %esp,%ebp
 13c:	83 ec 18             	sub    $0x18,%esp
  thread_p t;
  int found = 0;
 13f:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)

  for (t = current_thread + 1; t < all_thread + MAX_THREAD; t++) {
 146:	a1 00 0d 00 00       	mov    0xd00,%eax
 14b:	05 08 20 00 00       	add    $0x2008,%eax
 150:	89 45 f4             	mov    %eax,-0xc(%ebp)
 153:	eb 26                	jmp    17b <thread_schedule+0x42>
    if (t->state == RUNNABLE) {
 155:	8b 45 f4             	mov    -0xc(%ebp),%eax
 158:	8b 80 04 20 00 00    	mov    0x2004(%eax),%eax
 15e:	83 f8 02             	cmp    $0x2,%eax
 161:	75 11                	jne    174 <thread_schedule+0x3b>
      next_thread = t;
 163:	8b 45 f4             	mov    -0xc(%ebp),%eax
 166:	a3 04 0d 00 00       	mov    %eax,0xd04
      found = 1;
 16b:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      break;
 172:	eb 11                	jmp    185 <thread_schedule+0x4c>
  for (t = current_thread + 1; t < all_thread + MAX_THREAD; t++) {
 174:	81 45 f4 08 20 00 00 	addl   $0x2008,-0xc(%ebp)
 17b:	b8 40 8d 00 00       	mov    $0x8d40,%eax
 180:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 183:	72 d0                	jb     155 <thread_schedule+0x1c>
    }
  }
  if (!found) {
 185:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 189:	75 39                	jne    1c4 <thread_schedule+0x8b>
    for (t = all_thread; t <= current_thread; t++) {
 18b:	c7 45 f4 20 0d 00 00 	movl   $0xd20,-0xc(%ebp)
 192:	eb 26                	jmp    1ba <thread_schedule+0x81>
      if (t->state == RUNNABLE) {
 194:	8b 45 f4             	mov    -0xc(%ebp),%eax
 197:	8b 80 04 20 00 00    	mov    0x2004(%eax),%eax
 19d:	83 f8 02             	cmp    $0x2,%eax
 1a0:	75 11                	jne    1b3 <thread_schedule+0x7a>
        next_thread = t;
 1a2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 1a5:	a3 04 0d 00 00       	mov    %eax,0xd04
        found = 1;
 1aa:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
        break;
 1b1:	eb 11                	jmp    1c4 <thread_schedule+0x8b>
    for (t = all_thread; t <= current_thread; t++) {
 1b3:	81 45 f4 08 20 00 00 	addl   $0x2008,-0xc(%ebp)
 1ba:	a1 00 0d 00 00       	mov    0xd00,%eax
 1bf:	3b 45 f4             	cmp    -0xc(%ebp),%eax
 1c2:	73 d0                	jae    194 <thread_schedule+0x5b>
      }
    }
  }

  if (found) {
 1c4:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 1c8:	74 2f                	je     1f9 <thread_schedule+0xc0>
    if (current_thread != next_thread) {
 1ca:	8b 15 00 0d 00 00    	mov    0xd00,%edx
 1d0:	a1 04 0d 00 00       	mov    0xd04,%eax
 1d5:	39 c2                	cmp    %eax,%edx
 1d7:	74 16                	je     1ef <thread_schedule+0xb6>
      next_thread->state = RUNNING;
 1d9:	a1 04 0d 00 00       	mov    0xd04,%eax
 1de:	c7 80 04 20 00 00 01 	movl   $0x1,0x2004(%eax)
 1e5:	00 00 00 
      thread_switch();
 1e8:	e8 5a 00 00 00       	call   247 <thread_switch>
    } else {
      next_thread = 0;
    }
  }
}
 1ed:	eb 0a                	jmp    1f9 <thread_schedule+0xc0>
      next_thread = 0;
 1ef:	c7 05 04 0d 00 00 00 	movl   $0x0,0xd04
 1f6:	00 00 00 
}
 1f9:	90                   	nop
 1fa:	c9                   	leave
 1fb:	c3                   	ret

000001fc <main>:

int 
main(int argc, char *argv[]) 
{
 1fc:	8d 4c 24 04          	lea    0x4(%esp),%ecx
 200:	83 e4 f0             	and    $0xfffffff0,%esp
 203:	ff 71 fc             	push   -0x4(%ecx)
 206:	55                   	push   %ebp
 207:	89 e5                	mov    %esp,%ebp
 209:	51                   	push   %ecx
 20a:	83 ec 04             	sub    $0x4,%esp
  thread_init(); 
 20d:	e8 f4 fe ff ff       	call   106 <thread_init>
  
  thread_create(mythread);
 212:	83 ec 0c             	sub    $0xc,%esp
 215:	68 00 00 00 00       	push   $0x0
 21a:	e8 6f fe ff ff       	call   8e <thread_create>
 21f:	83 c4 10             	add    $0x10,%esp
  thread_create(mythread);
 222:	83 ec 0c             	sub    $0xc,%esp
 225:	68 00 00 00 00       	push   $0x0
 22a:	e8 5f fe ff ff       	call   8e <thread_create>
 22f:	83 c4 10             	add    $0x10,%esp

  printf(1, "Main thread starting...\n");
 232:	83 ec 08             	sub    $0x8,%esp
 235:	68 08 0a 00 00       	push   $0xa08
 23a:	6a 01                	push   $0x1
 23c:	e8 ef 03 00 00       	call   630 <printf>
 241:	83 c4 10             	add    $0x10,%esp

  /* 메인 스레드는 계속 대기 */
  while (1) {
 244:	90                   	nop
 245:	eb fd                	jmp    244 <main+0x48>

00000247 <thread_switch>:
.text
.globl thread_switch
thread_switch:

    /* [1단계] 현재 스레드의 상태 저장 */
    pushal                      # 1. 현재 CPU의 모든 범용 레지스터 값을 현재 스택에 압축해서(push) 저장합니다.
 247:	60                   	pusha
    
    movl current_thread, %eax   # 2. current_thread(현재 스레드 구조체)의 메모리 주소를 eax 레지스터에 가져옵니다.
 248:	a1 00 0d 00 00       	mov    0xd00,%eax
    movl %esp, (%eax)           # 3. 현재 스택 포인터(esp) 값을 current_thread->sp 에 저장합니다. (다음에 돌아올 때를 대비한 백업)
 24d:	89 20                	mov    %esp,(%eax)

    /* [2단계] 스택 스위칭 (진짜 교체가 일어나는 마법의 순간!) */
    movl next_thread, %eax      # 4. 다음에 실행할 스레드(next_thread)의 주소를 eax에 가져옵니다.
 24f:	a1 04 0d 00 00       	mov    0xd04,%eax
    movl (%eax), %esp           # 5. next_thread->sp 값을 CPU의 스택 포인터(esp)에 덮어씁니다. 
 254:	8b 20                	mov    (%eax),%esp
                                #    !!! 이 순간부터 CPU는 새로운 스레드의 스택을 바라보게 됩니다 !!!

    /* [3단계] 새로운 스레드로 상태 업데이트 및 복원 */
    movl %eax, current_thread   # 6. 이제 next_thread가 현재 스레드가 되었으므로, current_thread 변수를 업데이트합니다.
 256:	a3 00 0d 00 00       	mov    %eax,0xd00
    
    popal                       # 7. 변경된(새로운) 스택에서 레지스터 값들을 쫙 빼내어(pop) CPU 레지스터에 복원합니다.
 25b:	61                   	popa
    
 25c:	c3                   	ret

0000025d <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 25d:	55                   	push   %ebp
 25e:	89 e5                	mov    %esp,%ebp
 260:	57                   	push   %edi
 261:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 262:	8b 4d 08             	mov    0x8(%ebp),%ecx
 265:	8b 55 10             	mov    0x10(%ebp),%edx
 268:	8b 45 0c             	mov    0xc(%ebp),%eax
 26b:	89 cb                	mov    %ecx,%ebx
 26d:	89 df                	mov    %ebx,%edi
 26f:	89 d1                	mov    %edx,%ecx
 271:	fc                   	cld
 272:	f3 aa                	rep stos %al,%es:(%edi)
 274:	89 ca                	mov    %ecx,%edx
 276:	89 fb                	mov    %edi,%ebx
 278:	89 5d 08             	mov    %ebx,0x8(%ebp)
 27b:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 27e:	90                   	nop
 27f:	5b                   	pop    %ebx
 280:	5f                   	pop    %edi
 281:	5d                   	pop    %ebp
 282:	c3                   	ret

00000283 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 283:	55                   	push   %ebp
 284:	89 e5                	mov    %esp,%ebp
 286:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 289:	8b 45 08             	mov    0x8(%ebp),%eax
 28c:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 28f:	90                   	nop
 290:	8b 55 0c             	mov    0xc(%ebp),%edx
 293:	8d 42 01             	lea    0x1(%edx),%eax
 296:	89 45 0c             	mov    %eax,0xc(%ebp)
 299:	8b 45 08             	mov    0x8(%ebp),%eax
 29c:	8d 48 01             	lea    0x1(%eax),%ecx
 29f:	89 4d 08             	mov    %ecx,0x8(%ebp)
 2a2:	0f b6 12             	movzbl (%edx),%edx
 2a5:	88 10                	mov    %dl,(%eax)
 2a7:	0f b6 00             	movzbl (%eax),%eax
 2aa:	84 c0                	test   %al,%al
 2ac:	75 e2                	jne    290 <strcpy+0xd>
    ;
  return os;
 2ae:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 2b1:	c9                   	leave
 2b2:	c3                   	ret

000002b3 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 2b3:	55                   	push   %ebp
 2b4:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 2b6:	eb 08                	jmp    2c0 <strcmp+0xd>
    p++, q++;
 2b8:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 2bc:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 2c0:	8b 45 08             	mov    0x8(%ebp),%eax
 2c3:	0f b6 00             	movzbl (%eax),%eax
 2c6:	84 c0                	test   %al,%al
 2c8:	74 10                	je     2da <strcmp+0x27>
 2ca:	8b 45 08             	mov    0x8(%ebp),%eax
 2cd:	0f b6 10             	movzbl (%eax),%edx
 2d0:	8b 45 0c             	mov    0xc(%ebp),%eax
 2d3:	0f b6 00             	movzbl (%eax),%eax
 2d6:	38 c2                	cmp    %al,%dl
 2d8:	74 de                	je     2b8 <strcmp+0x5>
  return (uchar)*p - (uchar)*q;
 2da:	8b 45 08             	mov    0x8(%ebp),%eax
 2dd:	0f b6 00             	movzbl (%eax),%eax
 2e0:	0f b6 d0             	movzbl %al,%edx
 2e3:	8b 45 0c             	mov    0xc(%ebp),%eax
 2e6:	0f b6 00             	movzbl (%eax),%eax
 2e9:	0f b6 c0             	movzbl %al,%eax
 2ec:	29 c2                	sub    %eax,%edx
 2ee:	89 d0                	mov    %edx,%eax
}
 2f0:	5d                   	pop    %ebp
 2f1:	c3                   	ret

000002f2 <strlen>:

uint
strlen(char *s)
{
 2f2:	55                   	push   %ebp
 2f3:	89 e5                	mov    %esp,%ebp
 2f5:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 2f8:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 2ff:	eb 04                	jmp    305 <strlen+0x13>
 301:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 305:	8b 55 fc             	mov    -0x4(%ebp),%edx
 308:	8b 45 08             	mov    0x8(%ebp),%eax
 30b:	01 d0                	add    %edx,%eax
 30d:	0f b6 00             	movzbl (%eax),%eax
 310:	84 c0                	test   %al,%al
 312:	75 ed                	jne    301 <strlen+0xf>
    ;
  return n;
 314:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 317:	c9                   	leave
 318:	c3                   	ret

00000319 <memset>:

void*
memset(void *dst, int c, uint n)
{
 319:	55                   	push   %ebp
 31a:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 31c:	8b 45 10             	mov    0x10(%ebp),%eax
 31f:	50                   	push   %eax
 320:	ff 75 0c             	push   0xc(%ebp)
 323:	ff 75 08             	push   0x8(%ebp)
 326:	e8 32 ff ff ff       	call   25d <stosb>
 32b:	83 c4 0c             	add    $0xc,%esp
  return dst;
 32e:	8b 45 08             	mov    0x8(%ebp),%eax
}
 331:	c9                   	leave
 332:	c3                   	ret

00000333 <strchr>:

char*
strchr(const char *s, char c)
{
 333:	55                   	push   %ebp
 334:	89 e5                	mov    %esp,%ebp
 336:	83 ec 04             	sub    $0x4,%esp
 339:	8b 45 0c             	mov    0xc(%ebp),%eax
 33c:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 33f:	eb 14                	jmp    355 <strchr+0x22>
    if(*s == c)
 341:	8b 45 08             	mov    0x8(%ebp),%eax
 344:	0f b6 00             	movzbl (%eax),%eax
 347:	38 45 fc             	cmp    %al,-0x4(%ebp)
 34a:	75 05                	jne    351 <strchr+0x1e>
      return (char*)s;
 34c:	8b 45 08             	mov    0x8(%ebp),%eax
 34f:	eb 13                	jmp    364 <strchr+0x31>
  for(; *s; s++)
 351:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 355:	8b 45 08             	mov    0x8(%ebp),%eax
 358:	0f b6 00             	movzbl (%eax),%eax
 35b:	84 c0                	test   %al,%al
 35d:	75 e2                	jne    341 <strchr+0xe>
  return 0;
 35f:	b8 00 00 00 00       	mov    $0x0,%eax
}
 364:	c9                   	leave
 365:	c3                   	ret

00000366 <gets>:

char*
gets(char *buf, int max)
{
 366:	55                   	push   %ebp
 367:	89 e5                	mov    %esp,%ebp
 369:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 36c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 373:	eb 42                	jmp    3b7 <gets+0x51>
    cc = read(0, &c, 1);
 375:	83 ec 04             	sub    $0x4,%esp
 378:	6a 01                	push   $0x1
 37a:	8d 45 ef             	lea    -0x11(%ebp),%eax
 37d:	50                   	push   %eax
 37e:	6a 00                	push   $0x0
 380:	e8 47 01 00 00       	call   4cc <read>
 385:	83 c4 10             	add    $0x10,%esp
 388:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 38b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 38f:	7e 33                	jle    3c4 <gets+0x5e>
      break;
    buf[i++] = c;
 391:	8b 45 f4             	mov    -0xc(%ebp),%eax
 394:	8d 50 01             	lea    0x1(%eax),%edx
 397:	89 55 f4             	mov    %edx,-0xc(%ebp)
 39a:	89 c2                	mov    %eax,%edx
 39c:	8b 45 08             	mov    0x8(%ebp),%eax
 39f:	01 c2                	add    %eax,%edx
 3a1:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 3a5:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 3a7:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 3ab:	3c 0a                	cmp    $0xa,%al
 3ad:	74 16                	je     3c5 <gets+0x5f>
 3af:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 3b3:	3c 0d                	cmp    $0xd,%al
 3b5:	74 0e                	je     3c5 <gets+0x5f>
  for(i=0; i+1 < max; ){
 3b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3ba:	83 c0 01             	add    $0x1,%eax
 3bd:	39 45 0c             	cmp    %eax,0xc(%ebp)
 3c0:	7f b3                	jg     375 <gets+0xf>
 3c2:	eb 01                	jmp    3c5 <gets+0x5f>
      break;
 3c4:	90                   	nop
      break;
  }
  buf[i] = '\0';
 3c5:	8b 55 f4             	mov    -0xc(%ebp),%edx
 3c8:	8b 45 08             	mov    0x8(%ebp),%eax
 3cb:	01 d0                	add    %edx,%eax
 3cd:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 3d0:	8b 45 08             	mov    0x8(%ebp),%eax
}
 3d3:	c9                   	leave
 3d4:	c3                   	ret

000003d5 <stat>:

int
stat(char *n, struct stat *st)
{
 3d5:	55                   	push   %ebp
 3d6:	89 e5                	mov    %esp,%ebp
 3d8:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3db:	83 ec 08             	sub    $0x8,%esp
 3de:	6a 00                	push   $0x0
 3e0:	ff 75 08             	push   0x8(%ebp)
 3e3:	e8 0c 01 00 00       	call   4f4 <open>
 3e8:	83 c4 10             	add    $0x10,%esp
 3eb:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 3ee:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 3f2:	79 07                	jns    3fb <stat+0x26>
    return -1;
 3f4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 3f9:	eb 25                	jmp    420 <stat+0x4b>
  r = fstat(fd, st);
 3fb:	83 ec 08             	sub    $0x8,%esp
 3fe:	ff 75 0c             	push   0xc(%ebp)
 401:	ff 75 f4             	push   -0xc(%ebp)
 404:	e8 03 01 00 00       	call   50c <fstat>
 409:	83 c4 10             	add    $0x10,%esp
 40c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 40f:	83 ec 0c             	sub    $0xc,%esp
 412:	ff 75 f4             	push   -0xc(%ebp)
 415:	e8 c2 00 00 00       	call   4dc <close>
 41a:	83 c4 10             	add    $0x10,%esp
  return r;
 41d:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 420:	c9                   	leave
 421:	c3                   	ret

00000422 <atoi>:

int
atoi(const char *s)
{
 422:	55                   	push   %ebp
 423:	89 e5                	mov    %esp,%ebp
 425:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 428:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 42f:	eb 25                	jmp    456 <atoi+0x34>
    n = n*10 + *s++ - '0';
 431:	8b 55 fc             	mov    -0x4(%ebp),%edx
 434:	89 d0                	mov    %edx,%eax
 436:	c1 e0 02             	shl    $0x2,%eax
 439:	01 d0                	add    %edx,%eax
 43b:	01 c0                	add    %eax,%eax
 43d:	89 c1                	mov    %eax,%ecx
 43f:	8b 45 08             	mov    0x8(%ebp),%eax
 442:	8d 50 01             	lea    0x1(%eax),%edx
 445:	89 55 08             	mov    %edx,0x8(%ebp)
 448:	0f b6 00             	movzbl (%eax),%eax
 44b:	0f be c0             	movsbl %al,%eax
 44e:	01 c8                	add    %ecx,%eax
 450:	83 e8 30             	sub    $0x30,%eax
 453:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 456:	8b 45 08             	mov    0x8(%ebp),%eax
 459:	0f b6 00             	movzbl (%eax),%eax
 45c:	3c 2f                	cmp    $0x2f,%al
 45e:	7e 0a                	jle    46a <atoi+0x48>
 460:	8b 45 08             	mov    0x8(%ebp),%eax
 463:	0f b6 00             	movzbl (%eax),%eax
 466:	3c 39                	cmp    $0x39,%al
 468:	7e c7                	jle    431 <atoi+0xf>
  return n;
 46a:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 46d:	c9                   	leave
 46e:	c3                   	ret

0000046f <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 46f:	55                   	push   %ebp
 470:	89 e5                	mov    %esp,%ebp
 472:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;

  dst = vdst;
 475:	8b 45 08             	mov    0x8(%ebp),%eax
 478:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 47b:	8b 45 0c             	mov    0xc(%ebp),%eax
 47e:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 481:	eb 17                	jmp    49a <memmove+0x2b>
    *dst++ = *src++;
 483:	8b 55 f8             	mov    -0x8(%ebp),%edx
 486:	8d 42 01             	lea    0x1(%edx),%eax
 489:	89 45 f8             	mov    %eax,-0x8(%ebp)
 48c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 48f:	8d 48 01             	lea    0x1(%eax),%ecx
 492:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 495:	0f b6 12             	movzbl (%edx),%edx
 498:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 49a:	8b 45 10             	mov    0x10(%ebp),%eax
 49d:	8d 50 ff             	lea    -0x1(%eax),%edx
 4a0:	89 55 10             	mov    %edx,0x10(%ebp)
 4a3:	85 c0                	test   %eax,%eax
 4a5:	7f dc                	jg     483 <memmove+0x14>
  return vdst;
 4a7:	8b 45 08             	mov    0x8(%ebp),%eax
}
 4aa:	c9                   	leave
 4ab:	c3                   	ret

000004ac <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 4ac:	b8 01 00 00 00       	mov    $0x1,%eax
 4b1:	cd 40                	int    $0x40
 4b3:	c3                   	ret

000004b4 <exit>:
SYSCALL(exit)
 4b4:	b8 02 00 00 00       	mov    $0x2,%eax
 4b9:	cd 40                	int    $0x40
 4bb:	c3                   	ret

000004bc <wait>:
SYSCALL(wait)
 4bc:	b8 03 00 00 00       	mov    $0x3,%eax
 4c1:	cd 40                	int    $0x40
 4c3:	c3                   	ret

000004c4 <pipe>:
SYSCALL(pipe)
 4c4:	b8 04 00 00 00       	mov    $0x4,%eax
 4c9:	cd 40                	int    $0x40
 4cb:	c3                   	ret

000004cc <read>:
SYSCALL(read)
 4cc:	b8 05 00 00 00       	mov    $0x5,%eax
 4d1:	cd 40                	int    $0x40
 4d3:	c3                   	ret

000004d4 <write>:
SYSCALL(write)
 4d4:	b8 10 00 00 00       	mov    $0x10,%eax
 4d9:	cd 40                	int    $0x40
 4db:	c3                   	ret

000004dc <close>:
SYSCALL(close)
 4dc:	b8 15 00 00 00       	mov    $0x15,%eax
 4e1:	cd 40                	int    $0x40
 4e3:	c3                   	ret

000004e4 <kill>:
SYSCALL(kill)
 4e4:	b8 06 00 00 00       	mov    $0x6,%eax
 4e9:	cd 40                	int    $0x40
 4eb:	c3                   	ret

000004ec <exec>:
SYSCALL(exec)
 4ec:	b8 07 00 00 00       	mov    $0x7,%eax
 4f1:	cd 40                	int    $0x40
 4f3:	c3                   	ret

000004f4 <open>:
SYSCALL(open)
 4f4:	b8 0f 00 00 00       	mov    $0xf,%eax
 4f9:	cd 40                	int    $0x40
 4fb:	c3                   	ret

000004fc <mknod>:
SYSCALL(mknod)
 4fc:	b8 11 00 00 00       	mov    $0x11,%eax
 501:	cd 40                	int    $0x40
 503:	c3                   	ret

00000504 <unlink>:
SYSCALL(unlink)
 504:	b8 12 00 00 00       	mov    $0x12,%eax
 509:	cd 40                	int    $0x40
 50b:	c3                   	ret

0000050c <fstat>:
SYSCALL(fstat)
 50c:	b8 08 00 00 00       	mov    $0x8,%eax
 511:	cd 40                	int    $0x40
 513:	c3                   	ret

00000514 <link>:
SYSCALL(link)
 514:	b8 13 00 00 00       	mov    $0x13,%eax
 519:	cd 40                	int    $0x40
 51b:	c3                   	ret

0000051c <mkdir>:
SYSCALL(mkdir)
 51c:	b8 14 00 00 00       	mov    $0x14,%eax
 521:	cd 40                	int    $0x40
 523:	c3                   	ret

00000524 <chdir>:
SYSCALL(chdir)
 524:	b8 09 00 00 00       	mov    $0x9,%eax
 529:	cd 40                	int    $0x40
 52b:	c3                   	ret

0000052c <dup>:
SYSCALL(dup)
 52c:	b8 0a 00 00 00       	mov    $0xa,%eax
 531:	cd 40                	int    $0x40
 533:	c3                   	ret

00000534 <getpid>:
SYSCALL(getpid)
 534:	b8 0b 00 00 00       	mov    $0xb,%eax
 539:	cd 40                	int    $0x40
 53b:	c3                   	ret

0000053c <sbrk>:
SYSCALL(sbrk)
 53c:	b8 0c 00 00 00       	mov    $0xc,%eax
 541:	cd 40                	int    $0x40
 543:	c3                   	ret

00000544 <sleep>:
SYSCALL(sleep)
 544:	b8 0d 00 00 00       	mov    $0xd,%eax
 549:	cd 40                	int    $0x40
 54b:	c3                   	ret

0000054c <uptime>:
SYSCALL(uptime)
 54c:	b8 0e 00 00 00       	mov    $0xe,%eax
 551:	cd 40                	int    $0x40
 553:	c3                   	ret

00000554 <uthread_init>:
 554:	b8 16 00 00 00       	mov    $0x16,%eax
 559:	cd 40                	int    $0x40
 55b:	c3                   	ret

0000055c <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 55c:	55                   	push   %ebp
 55d:	89 e5                	mov    %esp,%ebp
 55f:	83 ec 18             	sub    $0x18,%esp
 562:	8b 45 0c             	mov    0xc(%ebp),%eax
 565:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 568:	83 ec 04             	sub    $0x4,%esp
 56b:	6a 01                	push   $0x1
 56d:	8d 45 f4             	lea    -0xc(%ebp),%eax
 570:	50                   	push   %eax
 571:	ff 75 08             	push   0x8(%ebp)
 574:	e8 5b ff ff ff       	call   4d4 <write>
 579:	83 c4 10             	add    $0x10,%esp
}
 57c:	90                   	nop
 57d:	c9                   	leave
 57e:	c3                   	ret

0000057f <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 57f:	55                   	push   %ebp
 580:	89 e5                	mov    %esp,%ebp
 582:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 585:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 58c:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 590:	74 17                	je     5a9 <printint+0x2a>
 592:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 596:	79 11                	jns    5a9 <printint+0x2a>
    neg = 1;
 598:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 59f:	8b 45 0c             	mov    0xc(%ebp),%eax
 5a2:	f7 d8                	neg    %eax
 5a4:	89 45 ec             	mov    %eax,-0x14(%ebp)
 5a7:	eb 06                	jmp    5af <printint+0x30>
  } else {
    x = xx;
 5a9:	8b 45 0c             	mov    0xc(%ebp),%eax
 5ac:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 5af:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 5b6:	8b 4d 10             	mov    0x10(%ebp),%ecx
 5b9:	8b 45 ec             	mov    -0x14(%ebp),%eax
 5bc:	ba 00 00 00 00       	mov    $0x0,%edx
 5c1:	f7 f1                	div    %ecx
 5c3:	89 d1                	mov    %edx,%ecx
 5c5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5c8:	8d 50 01             	lea    0x1(%eax),%edx
 5cb:	89 55 f4             	mov    %edx,-0xc(%ebp)
 5ce:	0f b6 91 ec 0c 00 00 	movzbl 0xcec(%ecx),%edx
 5d5:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 5d9:	8b 4d 10             	mov    0x10(%ebp),%ecx
 5dc:	8b 45 ec             	mov    -0x14(%ebp),%eax
 5df:	ba 00 00 00 00       	mov    $0x0,%edx
 5e4:	f7 f1                	div    %ecx
 5e6:	89 45 ec             	mov    %eax,-0x14(%ebp)
 5e9:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 5ed:	75 c7                	jne    5b6 <printint+0x37>
  if(neg)
 5ef:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 5f3:	74 2d                	je     622 <printint+0xa3>
    buf[i++] = '-';
 5f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5f8:	8d 50 01             	lea    0x1(%eax),%edx
 5fb:	89 55 f4             	mov    %edx,-0xc(%ebp)
 5fe:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 603:	eb 1d                	jmp    622 <printint+0xa3>
    putc(fd, buf[i]);
 605:	8d 55 dc             	lea    -0x24(%ebp),%edx
 608:	8b 45 f4             	mov    -0xc(%ebp),%eax
 60b:	01 d0                	add    %edx,%eax
 60d:	0f b6 00             	movzbl (%eax),%eax
 610:	0f be c0             	movsbl %al,%eax
 613:	83 ec 08             	sub    $0x8,%esp
 616:	50                   	push   %eax
 617:	ff 75 08             	push   0x8(%ebp)
 61a:	e8 3d ff ff ff       	call   55c <putc>
 61f:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 622:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 626:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 62a:	79 d9                	jns    605 <printint+0x86>
}
 62c:	90                   	nop
 62d:	90                   	nop
 62e:	c9                   	leave
 62f:	c3                   	ret

00000630 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 630:	55                   	push   %ebp
 631:	89 e5                	mov    %esp,%ebp
 633:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 636:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 63d:	8d 45 0c             	lea    0xc(%ebp),%eax
 640:	83 c0 04             	add    $0x4,%eax
 643:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 646:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 64d:	e9 59 01 00 00       	jmp    7ab <printf+0x17b>
    c = fmt[i] & 0xff;
 652:	8b 55 0c             	mov    0xc(%ebp),%edx
 655:	8b 45 f0             	mov    -0x10(%ebp),%eax
 658:	01 d0                	add    %edx,%eax
 65a:	0f b6 00             	movzbl (%eax),%eax
 65d:	0f be c0             	movsbl %al,%eax
 660:	25 ff 00 00 00       	and    $0xff,%eax
 665:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 668:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 66c:	75 2c                	jne    69a <printf+0x6a>
      if(c == '%'){
 66e:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 672:	75 0c                	jne    680 <printf+0x50>
        state = '%';
 674:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 67b:	e9 27 01 00 00       	jmp    7a7 <printf+0x177>
      } else {
        putc(fd, c);
 680:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 683:	0f be c0             	movsbl %al,%eax
 686:	83 ec 08             	sub    $0x8,%esp
 689:	50                   	push   %eax
 68a:	ff 75 08             	push   0x8(%ebp)
 68d:	e8 ca fe ff ff       	call   55c <putc>
 692:	83 c4 10             	add    $0x10,%esp
 695:	e9 0d 01 00 00       	jmp    7a7 <printf+0x177>
      }
    } else if(state == '%'){
 69a:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 69e:	0f 85 03 01 00 00    	jne    7a7 <printf+0x177>
      if(c == 'd'){
 6a4:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 6a8:	75 1e                	jne    6c8 <printf+0x98>
        printint(fd, *ap, 10, 1);
 6aa:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6ad:	8b 00                	mov    (%eax),%eax
 6af:	6a 01                	push   $0x1
 6b1:	6a 0a                	push   $0xa
 6b3:	50                   	push   %eax
 6b4:	ff 75 08             	push   0x8(%ebp)
 6b7:	e8 c3 fe ff ff       	call   57f <printint>
 6bc:	83 c4 10             	add    $0x10,%esp
        ap++;
 6bf:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 6c3:	e9 d8 00 00 00       	jmp    7a0 <printf+0x170>
      } else if(c == 'x' || c == 'p'){
 6c8:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 6cc:	74 06                	je     6d4 <printf+0xa4>
 6ce:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 6d2:	75 1e                	jne    6f2 <printf+0xc2>
        printint(fd, *ap, 16, 0);
 6d4:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6d7:	8b 00                	mov    (%eax),%eax
 6d9:	6a 00                	push   $0x0
 6db:	6a 10                	push   $0x10
 6dd:	50                   	push   %eax
 6de:	ff 75 08             	push   0x8(%ebp)
 6e1:	e8 99 fe ff ff       	call   57f <printint>
 6e6:	83 c4 10             	add    $0x10,%esp
        ap++;
 6e9:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 6ed:	e9 ae 00 00 00       	jmp    7a0 <printf+0x170>
      } else if(c == 's'){
 6f2:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 6f6:	75 43                	jne    73b <printf+0x10b>
        s = (char*)*ap;
 6f8:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6fb:	8b 00                	mov    (%eax),%eax
 6fd:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 700:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 704:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 708:	75 25                	jne    72f <printf+0xff>
          s = "(null)";
 70a:	c7 45 f4 21 0a 00 00 	movl   $0xa21,-0xc(%ebp)
        while(*s != 0){
 711:	eb 1c                	jmp    72f <printf+0xff>
          putc(fd, *s);
 713:	8b 45 f4             	mov    -0xc(%ebp),%eax
 716:	0f b6 00             	movzbl (%eax),%eax
 719:	0f be c0             	movsbl %al,%eax
 71c:	83 ec 08             	sub    $0x8,%esp
 71f:	50                   	push   %eax
 720:	ff 75 08             	push   0x8(%ebp)
 723:	e8 34 fe ff ff       	call   55c <putc>
 728:	83 c4 10             	add    $0x10,%esp
          s++;
 72b:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 72f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 732:	0f b6 00             	movzbl (%eax),%eax
 735:	84 c0                	test   %al,%al
 737:	75 da                	jne    713 <printf+0xe3>
 739:	eb 65                	jmp    7a0 <printf+0x170>
        }
      } else if(c == 'c'){
 73b:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 73f:	75 1d                	jne    75e <printf+0x12e>
        putc(fd, *ap);
 741:	8b 45 e8             	mov    -0x18(%ebp),%eax
 744:	8b 00                	mov    (%eax),%eax
 746:	0f be c0             	movsbl %al,%eax
 749:	83 ec 08             	sub    $0x8,%esp
 74c:	50                   	push   %eax
 74d:	ff 75 08             	push   0x8(%ebp)
 750:	e8 07 fe ff ff       	call   55c <putc>
 755:	83 c4 10             	add    $0x10,%esp
        ap++;
 758:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 75c:	eb 42                	jmp    7a0 <printf+0x170>
      } else if(c == '%'){
 75e:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 762:	75 17                	jne    77b <printf+0x14b>
        putc(fd, c);
 764:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 767:	0f be c0             	movsbl %al,%eax
 76a:	83 ec 08             	sub    $0x8,%esp
 76d:	50                   	push   %eax
 76e:	ff 75 08             	push   0x8(%ebp)
 771:	e8 e6 fd ff ff       	call   55c <putc>
 776:	83 c4 10             	add    $0x10,%esp
 779:	eb 25                	jmp    7a0 <printf+0x170>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 77b:	83 ec 08             	sub    $0x8,%esp
 77e:	6a 25                	push   $0x25
 780:	ff 75 08             	push   0x8(%ebp)
 783:	e8 d4 fd ff ff       	call   55c <putc>
 788:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 78b:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 78e:	0f be c0             	movsbl %al,%eax
 791:	83 ec 08             	sub    $0x8,%esp
 794:	50                   	push   %eax
 795:	ff 75 08             	push   0x8(%ebp)
 798:	e8 bf fd ff ff       	call   55c <putc>
 79d:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 7a0:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 7a7:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 7ab:	8b 55 0c             	mov    0xc(%ebp),%edx
 7ae:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7b1:	01 d0                	add    %edx,%eax
 7b3:	0f b6 00             	movzbl (%eax),%eax
 7b6:	84 c0                	test   %al,%al
 7b8:	0f 85 94 fe ff ff    	jne    652 <printf+0x22>
    }
  }
}
 7be:	90                   	nop
 7bf:	90                   	nop
 7c0:	c9                   	leave
 7c1:	c3                   	ret

000007c2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 7c2:	55                   	push   %ebp
 7c3:	89 e5                	mov    %esp,%ebp
 7c5:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 7c8:	8b 45 08             	mov    0x8(%ebp),%eax
 7cb:	83 e8 08             	sub    $0x8,%eax
 7ce:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7d1:	a1 48 8d 00 00       	mov    0x8d48,%eax
 7d6:	89 45 fc             	mov    %eax,-0x4(%ebp)
 7d9:	eb 24                	jmp    7ff <free+0x3d>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 7db:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7de:	8b 00                	mov    (%eax),%eax
 7e0:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 7e3:	72 12                	jb     7f7 <free+0x35>
 7e5:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7e8:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 7eb:	72 24                	jb     811 <free+0x4f>
 7ed:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7f0:	8b 00                	mov    (%eax),%eax
 7f2:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 7f5:	72 1a                	jb     811 <free+0x4f>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7f7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7fa:	8b 00                	mov    (%eax),%eax
 7fc:	89 45 fc             	mov    %eax,-0x4(%ebp)
 7ff:	8b 45 f8             	mov    -0x8(%ebp),%eax
 802:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 805:	73 d4                	jae    7db <free+0x19>
 807:	8b 45 fc             	mov    -0x4(%ebp),%eax
 80a:	8b 00                	mov    (%eax),%eax
 80c:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 80f:	73 ca                	jae    7db <free+0x19>
      break;
  if(bp + bp->s.size == p->s.ptr){
 811:	8b 45 f8             	mov    -0x8(%ebp),%eax
 814:	8b 40 04             	mov    0x4(%eax),%eax
 817:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 81e:	8b 45 f8             	mov    -0x8(%ebp),%eax
 821:	01 c2                	add    %eax,%edx
 823:	8b 45 fc             	mov    -0x4(%ebp),%eax
 826:	8b 00                	mov    (%eax),%eax
 828:	39 c2                	cmp    %eax,%edx
 82a:	75 24                	jne    850 <free+0x8e>
    bp->s.size += p->s.ptr->s.size;
 82c:	8b 45 f8             	mov    -0x8(%ebp),%eax
 82f:	8b 50 04             	mov    0x4(%eax),%edx
 832:	8b 45 fc             	mov    -0x4(%ebp),%eax
 835:	8b 00                	mov    (%eax),%eax
 837:	8b 40 04             	mov    0x4(%eax),%eax
 83a:	01 c2                	add    %eax,%edx
 83c:	8b 45 f8             	mov    -0x8(%ebp),%eax
 83f:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 842:	8b 45 fc             	mov    -0x4(%ebp),%eax
 845:	8b 00                	mov    (%eax),%eax
 847:	8b 10                	mov    (%eax),%edx
 849:	8b 45 f8             	mov    -0x8(%ebp),%eax
 84c:	89 10                	mov    %edx,(%eax)
 84e:	eb 0a                	jmp    85a <free+0x98>
  } else
    bp->s.ptr = p->s.ptr;
 850:	8b 45 fc             	mov    -0x4(%ebp),%eax
 853:	8b 10                	mov    (%eax),%edx
 855:	8b 45 f8             	mov    -0x8(%ebp),%eax
 858:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 85a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 85d:	8b 40 04             	mov    0x4(%eax),%eax
 860:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 867:	8b 45 fc             	mov    -0x4(%ebp),%eax
 86a:	01 d0                	add    %edx,%eax
 86c:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 86f:	75 20                	jne    891 <free+0xcf>
    p->s.size += bp->s.size;
 871:	8b 45 fc             	mov    -0x4(%ebp),%eax
 874:	8b 50 04             	mov    0x4(%eax),%edx
 877:	8b 45 f8             	mov    -0x8(%ebp),%eax
 87a:	8b 40 04             	mov    0x4(%eax),%eax
 87d:	01 c2                	add    %eax,%edx
 87f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 882:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 885:	8b 45 f8             	mov    -0x8(%ebp),%eax
 888:	8b 10                	mov    (%eax),%edx
 88a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 88d:	89 10                	mov    %edx,(%eax)
 88f:	eb 08                	jmp    899 <free+0xd7>
  } else
    p->s.ptr = bp;
 891:	8b 45 fc             	mov    -0x4(%ebp),%eax
 894:	8b 55 f8             	mov    -0x8(%ebp),%edx
 897:	89 10                	mov    %edx,(%eax)
  freep = p;
 899:	8b 45 fc             	mov    -0x4(%ebp),%eax
 89c:	a3 48 8d 00 00       	mov    %eax,0x8d48
}
 8a1:	90                   	nop
 8a2:	c9                   	leave
 8a3:	c3                   	ret

000008a4 <morecore>:

static Header*
morecore(uint nu)
{
 8a4:	55                   	push   %ebp
 8a5:	89 e5                	mov    %esp,%ebp
 8a7:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 8aa:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 8b1:	77 07                	ja     8ba <morecore+0x16>
    nu = 4096;
 8b3:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 8ba:	8b 45 08             	mov    0x8(%ebp),%eax
 8bd:	c1 e0 03             	shl    $0x3,%eax
 8c0:	83 ec 0c             	sub    $0xc,%esp
 8c3:	50                   	push   %eax
 8c4:	e8 73 fc ff ff       	call   53c <sbrk>
 8c9:	83 c4 10             	add    $0x10,%esp
 8cc:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 8cf:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 8d3:	75 07                	jne    8dc <morecore+0x38>
    return 0;
 8d5:	b8 00 00 00 00       	mov    $0x0,%eax
 8da:	eb 26                	jmp    902 <morecore+0x5e>
  hp = (Header*)p;
 8dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8df:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 8e2:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8e5:	8b 55 08             	mov    0x8(%ebp),%edx
 8e8:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 8eb:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8ee:	83 c0 08             	add    $0x8,%eax
 8f1:	83 ec 0c             	sub    $0xc,%esp
 8f4:	50                   	push   %eax
 8f5:	e8 c8 fe ff ff       	call   7c2 <free>
 8fa:	83 c4 10             	add    $0x10,%esp
  return freep;
 8fd:	a1 48 8d 00 00       	mov    0x8d48,%eax
}
 902:	c9                   	leave
 903:	c3                   	ret

00000904 <malloc>:

void*
malloc(uint nbytes)
{
 904:	55                   	push   %ebp
 905:	89 e5                	mov    %esp,%ebp
 907:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 90a:	8b 45 08             	mov    0x8(%ebp),%eax
 90d:	83 c0 07             	add    $0x7,%eax
 910:	c1 e8 03             	shr    $0x3,%eax
 913:	83 c0 01             	add    $0x1,%eax
 916:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 919:	a1 48 8d 00 00       	mov    0x8d48,%eax
 91e:	89 45 f0             	mov    %eax,-0x10(%ebp)
 921:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 925:	75 23                	jne    94a <malloc+0x46>
    base.s.ptr = freep = prevp = &base;
 927:	c7 45 f0 40 8d 00 00 	movl   $0x8d40,-0x10(%ebp)
 92e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 931:	a3 48 8d 00 00       	mov    %eax,0x8d48
 936:	a1 48 8d 00 00       	mov    0x8d48,%eax
 93b:	a3 40 8d 00 00       	mov    %eax,0x8d40
    base.s.size = 0;
 940:	c7 05 44 8d 00 00 00 	movl   $0x0,0x8d44
 947:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 94a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 94d:	8b 00                	mov    (%eax),%eax
 94f:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 952:	8b 45 f4             	mov    -0xc(%ebp),%eax
 955:	8b 40 04             	mov    0x4(%eax),%eax
 958:	3b 45 ec             	cmp    -0x14(%ebp),%eax
 95b:	72 4d                	jb     9aa <malloc+0xa6>
      if(p->s.size == nunits)
 95d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 960:	8b 40 04             	mov    0x4(%eax),%eax
 963:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 966:	75 0c                	jne    974 <malloc+0x70>
        prevp->s.ptr = p->s.ptr;
 968:	8b 45 f4             	mov    -0xc(%ebp),%eax
 96b:	8b 10                	mov    (%eax),%edx
 96d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 970:	89 10                	mov    %edx,(%eax)
 972:	eb 26                	jmp    99a <malloc+0x96>
      else {
        p->s.size -= nunits;
 974:	8b 45 f4             	mov    -0xc(%ebp),%eax
 977:	8b 40 04             	mov    0x4(%eax),%eax
 97a:	2b 45 ec             	sub    -0x14(%ebp),%eax
 97d:	89 c2                	mov    %eax,%edx
 97f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 982:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 985:	8b 45 f4             	mov    -0xc(%ebp),%eax
 988:	8b 40 04             	mov    0x4(%eax),%eax
 98b:	c1 e0 03             	shl    $0x3,%eax
 98e:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 991:	8b 45 f4             	mov    -0xc(%ebp),%eax
 994:	8b 55 ec             	mov    -0x14(%ebp),%edx
 997:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 99a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 99d:	a3 48 8d 00 00       	mov    %eax,0x8d48
      return (void*)(p + 1);
 9a2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9a5:	83 c0 08             	add    $0x8,%eax
 9a8:	eb 3b                	jmp    9e5 <malloc+0xe1>
    }
    if(p == freep)
 9aa:	a1 48 8d 00 00       	mov    0x8d48,%eax
 9af:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 9b2:	75 1e                	jne    9d2 <malloc+0xce>
      if((p = morecore(nunits)) == 0)
 9b4:	83 ec 0c             	sub    $0xc,%esp
 9b7:	ff 75 ec             	push   -0x14(%ebp)
 9ba:	e8 e5 fe ff ff       	call   8a4 <morecore>
 9bf:	83 c4 10             	add    $0x10,%esp
 9c2:	89 45 f4             	mov    %eax,-0xc(%ebp)
 9c5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 9c9:	75 07                	jne    9d2 <malloc+0xce>
        return 0;
 9cb:	b8 00 00 00 00       	mov    $0x0,%eax
 9d0:	eb 13                	jmp    9e5 <malloc+0xe1>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9d5:	89 45 f0             	mov    %eax,-0x10(%ebp)
 9d8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9db:	8b 00                	mov    (%eax),%eax
 9dd:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 9e0:	e9 6d ff ff ff       	jmp    952 <malloc+0x4e>
  }
}
 9e5:	c9                   	leave
 9e6:	c3                   	ret
