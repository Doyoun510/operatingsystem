
_uthread1:     file format elf32-i386


Disassembly of section .text:

00000000 <mythread>:
static void thread_schedule(void);

/* [보고서 4번] mythread 함수 내부에 RUNNABLE 설정 추가 */
static void 
mythread(void)
{
   0:	55                   	push   %ebp
   1:	89 e5                	mov    %esp,%ebp
   3:	83 ec 18             	sub    $0x18,%esp
  while (1) {
    // [운영체제 2] 스레드가 스스로 본인 상태를 RUNNABLE로 설정
    // 타이머 인터럽트가 발생했을 때 스케줄러가 이 스레드를 선택할 수 있게 함
    current_thread->state = RUNNABLE;
   6:	a1 00 0d 00 00       	mov    0xd00,%eax
   b:	c7 80 04 20 00 00 02 	movl   $0x2,0x2004(%eax)
  12:	00 00 00 
    
    printf(1, "my thread running\n");
  15:	83 ec 08             	sub    $0x8,%esp
  18:	68 e8 09 00 00       	push   $0x9e8
  1d:	6a 01                	push   $0x1
  1f:	e8 0d 06 00 00       	call   631 <printf>
  24:	83 c4 10             	add    $0x10,%esp
    printf(1, "my thread 0x%x\n", (int)current_thread);
  27:	a1 00 0d 00 00       	mov    0xd00,%eax
  2c:	83 ec 04             	sub    $0x4,%esp
  2f:	50                   	push   %eax
  30:	68 fb 09 00 00       	push   $0x9fb
  35:	6a 01                	push   $0x1
  37:	e8 f5 05 00 00       	call   631 <printf>
  3c:	83 c4 10             	add    $0x10,%esp
    
    // 시간 지연 루프
    for (int i = 0; i < 1000000; i++) {
  3f:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  46:	eb 39                	jmp    81 <mythread+0x81>
        if(i % 100000 == 0) {
  48:	8b 4d f4             	mov    -0xc(%ebp),%ecx
  4b:	ba 89 b5 f8 14       	mov    $0x14f8b589,%edx
  50:	89 c8                	mov    %ecx,%eax
  52:	f7 ea                	imul   %edx
  54:	89 d0                	mov    %edx,%eax
  56:	c1 f8 0d             	sar    $0xd,%eax
  59:	89 ca                	mov    %ecx,%edx
  5b:	c1 fa 1f             	sar    $0x1f,%edx
  5e:	29 d0                	sub    %edx,%eax
  60:	69 d0 a0 86 01 00    	imul   $0x186a0,%eax,%edx
  66:	89 c8                	mov    %ecx,%eax
  68:	29 d0                	sub    %edx,%eax
  6a:	85 c0                	test   %eax,%eax
  6c:	75 0f                	jne    7d <mythread+0x7d>
             // 루프 도중에도 상태를 RUNNABLE로 유지하여 스케줄링 대비
             current_thread->state = RUNNABLE;
  6e:	a1 00 0d 00 00       	mov    0xd00,%eax
  73:	c7 80 04 20 00 00 02 	movl   $0x2,0x2004(%eax)
  7a:	00 00 00 
    for (int i = 0; i < 1000000; i++) {
  7d:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
  81:	81 7d f4 3f 42 0f 00 	cmpl   $0xf423f,-0xc(%ebp)
  88:	7e be                	jle    48 <mythread+0x48>
    current_thread->state = RUNNABLE;
  8a:	e9 77 ff ff ff       	jmp    6 <mythread+0x6>

0000008f <thread_create>:
}

/* 스레드 생성 함수 */
void 
thread_create(void (*func)())
{
  8f:	55                   	push   %ebp
  90:	89 e5                	mov    %esp,%ebp
  92:	83 ec 10             	sub    $0x10,%esp
  thread_p t;
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  95:	c7 45 fc 20 0d 00 00 	movl   $0xd20,-0x4(%ebp)
  9c:	eb 14                	jmp    b2 <thread_create+0x23>
    if (t->state == FREE) break;
  9e:	8b 45 fc             	mov    -0x4(%ebp),%eax
  a1:	8b 80 04 20 00 00    	mov    0x2004(%eax),%eax
  a7:	85 c0                	test   %eax,%eax
  a9:	74 13                	je     be <thread_create+0x2f>
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  ab:	81 45 fc 08 20 00 00 	addl   $0x2008,-0x4(%ebp)
  b2:	b8 40 8d 00 00       	mov    $0x8d40,%eax
  b7:	39 45 fc             	cmp    %eax,-0x4(%ebp)
  ba:	72 e2                	jb     9e <thread_create+0xf>
  bc:	eb 01                	jmp    bf <thread_create+0x30>
    if (t->state == FREE) break;
  be:	90                   	nop
  }
  t->sp = (int)(t->stack + STACK_SIZE);
  bf:	8b 45 fc             	mov    -0x4(%ebp),%eax
  c2:	83 c0 04             	add    $0x4,%eax
  c5:	05 00 20 00 00       	add    $0x2000,%eax
  ca:	89 c2                	mov    %eax,%edx
  cc:	8b 45 fc             	mov    -0x4(%ebp),%eax
  cf:	89 10                	mov    %edx,(%eax)
  t->sp -= 4;
  d1:	8b 45 fc             	mov    -0x4(%ebp),%eax
  d4:	8b 00                	mov    (%eax),%eax
  d6:	8d 50 fc             	lea    -0x4(%eax),%edx
  d9:	8b 45 fc             	mov    -0x4(%ebp),%eax
  dc:	89 10                	mov    %edx,(%eax)
  *(int*)(t->sp) = (int)func;
  de:	8b 45 fc             	mov    -0x4(%ebp),%eax
  e1:	8b 00                	mov    (%eax),%eax
  e3:	89 c2                	mov    %eax,%edx
  e5:	8b 45 08             	mov    0x8(%ebp),%eax
  e8:	89 02                	mov    %eax,(%edx)
  t->sp -= 32; // pushal 공간
  ea:	8b 45 fc             	mov    -0x4(%ebp),%eax
  ed:	8b 00                	mov    (%eax),%eax
  ef:	8d 50 e0             	lea    -0x20(%eax),%edx
  f2:	8b 45 fc             	mov    -0x4(%ebp),%eax
  f5:	89 10                	mov    %edx,(%eax)
  t->state = RUNNABLE;
  f7:	8b 45 fc             	mov    -0x4(%ebp),%eax
  fa:	c7 80 04 20 00 00 02 	movl   $0x2,0x2004(%eax)
 101:	00 00 00 
}
 104:	90                   	nop
 105:	c9                   	leave
 106:	c3                   	ret

00000107 <thread_init>:

/* [보고서 2번] thread_init: 시스템 콜 호출 및 메인 스레드 설정 */
void 
thread_init(void)
{
 107:	55                   	push   %ebp
 108:	89 e5                	mov    %esp,%ebp
 10a:	83 ec 08             	sub    $0x8,%esp
  // [운영체제 1] 타입캐스팅하여 스케줄러 주소를 커널에 전달
  uthread_init((int)thread_schedule);
 10d:	b8 3a 01 00 00       	mov    $0x13a,%eax
 112:	83 ec 0c             	sub    $0xc,%esp
 115:	50                   	push   %eax
 116:	e8 3a 04 00 00       	call   555 <uthread_init>
 11b:	83 c4 10             	add    $0x10,%esp

  // 메인 스레드(0번) 설정
  current_thread = &all_thread[0];
 11e:	c7 05 00 0d 00 00 20 	movl   $0xd20,0xd00
 125:	0d 00 00 
  current_thread->state = RUNNING; // 메인은 RUNNING 상태 유지 (종료 방지)
 128:	a1 00 0d 00 00       	mov    0xd00,%eax
 12d:	c7 80 04 20 00 00 01 	movl   $0x1,0x2004(%eax)
 134:	00 00 00 
}
 137:	90                   	nop
 138:	c9                   	leave
 139:	c3                   	ret

0000013a <thread_schedule>:

/* 스케줄러 구현 (이미지 2aafa6.png 로직 반영) */
static void 
thread_schedule(void)
{
 13a:	55                   	push   %ebp
 13b:	89 e5                	mov    %esp,%ebp
 13d:	83 ec 18             	sub    $0x18,%esp
  thread_p t;
  int found = 0;
 140:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)

  // 다음 RUNNABLE 스레드 찾기
  for (t = current_thread + 1; t < all_thread + MAX_THREAD; t++) {
 147:	a1 00 0d 00 00       	mov    0xd00,%eax
 14c:	05 08 20 00 00       	add    $0x2008,%eax
 151:	89 45 f4             	mov    %eax,-0xc(%ebp)
 154:	eb 26                	jmp    17c <thread_schedule+0x42>
    if (t->state == RUNNABLE) {
 156:	8b 45 f4             	mov    -0xc(%ebp),%eax
 159:	8b 80 04 20 00 00    	mov    0x2004(%eax),%eax
 15f:	83 f8 02             	cmp    $0x2,%eax
 162:	75 11                	jne    175 <thread_schedule+0x3b>
      next_thread = t;
 164:	8b 45 f4             	mov    -0xc(%ebp),%eax
 167:	a3 04 0d 00 00       	mov    %eax,0xd04
      found = 1;
 16c:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      break;
 173:	eb 11                	jmp    186 <thread_schedule+0x4c>
  for (t = current_thread + 1; t < all_thread + MAX_THREAD; t++) {
 175:	81 45 f4 08 20 00 00 	addl   $0x2008,-0xc(%ebp)
 17c:	b8 40 8d 00 00       	mov    $0x8d40,%eax
 181:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 184:	72 d0                	jb     156 <thread_schedule+0x1c>
    }
  }
  if (!found) {
 186:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 18a:	75 39                	jne    1c5 <thread_schedule+0x8b>
    for (t = all_thread; t <= current_thread; t++) {
 18c:	c7 45 f4 20 0d 00 00 	movl   $0xd20,-0xc(%ebp)
 193:	eb 26                	jmp    1bb <thread_schedule+0x81>
      if (t->state == RUNNABLE) {
 195:	8b 45 f4             	mov    -0xc(%ebp),%eax
 198:	8b 80 04 20 00 00    	mov    0x2004(%eax),%eax
 19e:	83 f8 02             	cmp    $0x2,%eax
 1a1:	75 11                	jne    1b4 <thread_schedule+0x7a>
        next_thread = t;
 1a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
 1a6:	a3 04 0d 00 00       	mov    %eax,0xd04
        found = 1;
 1ab:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
        break;
 1b2:	eb 11                	jmp    1c5 <thread_schedule+0x8b>
    for (t = all_thread; t <= current_thread; t++) {
 1b4:	81 45 f4 08 20 00 00 	addl   $0x2008,-0xc(%ebp)
 1bb:	a1 00 0d 00 00       	mov    0xd00,%eax
 1c0:	3b 45 f4             	cmp    -0xc(%ebp),%eax
 1c3:	73 d0                	jae    195 <thread_schedule+0x5b>
      }
    }
  }

  if (found) {
 1c5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 1c9:	74 2f                	je     1fa <thread_schedule+0xc0>
    if (current_thread != next_thread) {
 1cb:	8b 15 00 0d 00 00    	mov    0xd00,%edx
 1d1:	a1 04 0d 00 00       	mov    0xd04,%eax
 1d6:	39 c2                	cmp    %eax,%edx
 1d8:	74 16                	je     1f0 <thread_schedule+0xb6>
      next_thread->state = RUNNING;
 1da:	a1 04 0d 00 00       	mov    0xd04,%eax
 1df:	c7 80 04 20 00 00 01 	movl   $0x1,0x2004(%eax)
 1e6:	00 00 00 
      // [중요] 스위칭 전 현재 상태를 RUNNABLE로 바꾸지 않음 (메인 보호 및 인터럽트 로직용)
      thread_switch();
 1e9:	e8 5a 00 00 00       	call   248 <thread_switch>
    } else {
      next_thread = 0;
    }
  }

}
 1ee:	eb 0a                	jmp    1fa <thread_schedule+0xc0>
      next_thread = 0;
 1f0:	c7 05 04 0d 00 00 00 	movl   $0x0,0xd04
 1f7:	00 00 00 
}
 1fa:	90                   	nop
 1fb:	c9                   	leave
 1fc:	c3                   	ret

000001fd <main>:

int 
main(int argc, char *argv[]) 
{
 1fd:	8d 4c 24 04          	lea    0x4(%esp),%ecx
 201:	83 e4 f0             	and    $0xfffffff0,%esp
 204:	ff 71 fc             	push   -0x4(%ecx)
 207:	55                   	push   %ebp
 208:	89 e5                	mov    %esp,%ebp
 20a:	51                   	push   %ecx
 20b:	83 ec 04             	sub    $0x4,%esp
  thread_init(); 
 20e:	e8 f4 fe ff ff       	call   107 <thread_init>
  
  thread_create(mythread);
 213:	83 ec 0c             	sub    $0xc,%esp
 216:	68 00 00 00 00       	push   $0x0
 21b:	e8 6f fe ff ff       	call   8f <thread_create>
 220:	83 c4 10             	add    $0x10,%esp
  thread_create(mythread);
 223:	83 ec 0c             	sub    $0xc,%esp
 226:	68 00 00 00 00       	push   $0x0
 22b:	e8 5f fe ff ff       	call   8f <thread_create>
 230:	83 c4 10             	add    $0x10,%esp

  printf(1, "Main thread starting...\n");
 233:	83 ec 08             	sub    $0x8,%esp
 236:	68 0b 0a 00 00       	push   $0xa0b
 23b:	6a 01                	push   $0x1
 23d:	e8 ef 03 00 00       	call   631 <printf>
 242:	83 c4 10             	add    $0x10,%esp

  while (1) {
 245:	90                   	nop
 246:	eb fd                	jmp    245 <main+0x48>

00000248 <thread_switch>:
.text
.globl thread_switch
thread_switch:

    /* [1단계] 현재 스레드의 상태 저장 */
    pushal                      # 1. 현재 CPU의 모든 범용 레지스터 값을 현재 스택에 압축해서(push) 저장합니다.
 248:	60                   	pusha
    
    movl current_thread, %eax   # 2. current_thread(현재 스레드 구조체)의 메모리 주소를 eax 레지스터에 가져옵니다.
 249:	a1 00 0d 00 00       	mov    0xd00,%eax
    movl %esp, (%eax)           # 3. 현재 스택 포인터(esp) 값을 current_thread->sp 에 저장합니다. (다음에 돌아올 때를 대비한 백업)
 24e:	89 20                	mov    %esp,(%eax)

    /* [2단계] 스택 스위칭 (진짜 교체가 일어나는 마법의 순간!) */
    movl next_thread, %eax      # 4. 다음에 실행할 스레드(next_thread)의 주소를 eax에 가져옵니다.
 250:	a1 04 0d 00 00       	mov    0xd04,%eax
    movl (%eax), %esp           # 5. next_thread->sp 값을 CPU의 스택 포인터(esp)에 덮어씁니다. 
 255:	8b 20                	mov    (%eax),%esp
                                #    !!! 이 순간부터 CPU는 새로운 스레드의 스택을 바라보게 됩니다 !!!

    /* [3단계] 새로운 스레드로 상태 업데이트 및 복원 */
    movl %eax, current_thread   # 6. 이제 next_thread가 현재 스레드가 되었으므로, current_thread 변수를 업데이트합니다.
 257:	a3 00 0d 00 00       	mov    %eax,0xd00
    
    popal                       # 7. 변경된(새로운) 스택에서 레지스터 값들을 쫙 빼내어(pop) CPU 레지스터에 복원합니다.
 25c:	61                   	popa
    
 25d:	c3                   	ret

0000025e <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 25e:	55                   	push   %ebp
 25f:	89 e5                	mov    %esp,%ebp
 261:	57                   	push   %edi
 262:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 263:	8b 4d 08             	mov    0x8(%ebp),%ecx
 266:	8b 55 10             	mov    0x10(%ebp),%edx
 269:	8b 45 0c             	mov    0xc(%ebp),%eax
 26c:	89 cb                	mov    %ecx,%ebx
 26e:	89 df                	mov    %ebx,%edi
 270:	89 d1                	mov    %edx,%ecx
 272:	fc                   	cld
 273:	f3 aa                	rep stos %al,%es:(%edi)
 275:	89 ca                	mov    %ecx,%edx
 277:	89 fb                	mov    %edi,%ebx
 279:	89 5d 08             	mov    %ebx,0x8(%ebp)
 27c:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 27f:	90                   	nop
 280:	5b                   	pop    %ebx
 281:	5f                   	pop    %edi
 282:	5d                   	pop    %ebp
 283:	c3                   	ret

00000284 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 284:	55                   	push   %ebp
 285:	89 e5                	mov    %esp,%ebp
 287:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 28a:	8b 45 08             	mov    0x8(%ebp),%eax
 28d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 290:	90                   	nop
 291:	8b 55 0c             	mov    0xc(%ebp),%edx
 294:	8d 42 01             	lea    0x1(%edx),%eax
 297:	89 45 0c             	mov    %eax,0xc(%ebp)
 29a:	8b 45 08             	mov    0x8(%ebp),%eax
 29d:	8d 48 01             	lea    0x1(%eax),%ecx
 2a0:	89 4d 08             	mov    %ecx,0x8(%ebp)
 2a3:	0f b6 12             	movzbl (%edx),%edx
 2a6:	88 10                	mov    %dl,(%eax)
 2a8:	0f b6 00             	movzbl (%eax),%eax
 2ab:	84 c0                	test   %al,%al
 2ad:	75 e2                	jne    291 <strcpy+0xd>
    ;
  return os;
 2af:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 2b2:	c9                   	leave
 2b3:	c3                   	ret

000002b4 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 2b4:	55                   	push   %ebp
 2b5:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 2b7:	eb 08                	jmp    2c1 <strcmp+0xd>
    p++, q++;
 2b9:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 2bd:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 2c1:	8b 45 08             	mov    0x8(%ebp),%eax
 2c4:	0f b6 00             	movzbl (%eax),%eax
 2c7:	84 c0                	test   %al,%al
 2c9:	74 10                	je     2db <strcmp+0x27>
 2cb:	8b 45 08             	mov    0x8(%ebp),%eax
 2ce:	0f b6 10             	movzbl (%eax),%edx
 2d1:	8b 45 0c             	mov    0xc(%ebp),%eax
 2d4:	0f b6 00             	movzbl (%eax),%eax
 2d7:	38 c2                	cmp    %al,%dl
 2d9:	74 de                	je     2b9 <strcmp+0x5>
  return (uchar)*p - (uchar)*q;
 2db:	8b 45 08             	mov    0x8(%ebp),%eax
 2de:	0f b6 00             	movzbl (%eax),%eax
 2e1:	0f b6 d0             	movzbl %al,%edx
 2e4:	8b 45 0c             	mov    0xc(%ebp),%eax
 2e7:	0f b6 00             	movzbl (%eax),%eax
 2ea:	0f b6 c0             	movzbl %al,%eax
 2ed:	29 c2                	sub    %eax,%edx
 2ef:	89 d0                	mov    %edx,%eax
}
 2f1:	5d                   	pop    %ebp
 2f2:	c3                   	ret

000002f3 <strlen>:

uint
strlen(char *s)
{
 2f3:	55                   	push   %ebp
 2f4:	89 e5                	mov    %esp,%ebp
 2f6:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 2f9:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 300:	eb 04                	jmp    306 <strlen+0x13>
 302:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 306:	8b 55 fc             	mov    -0x4(%ebp),%edx
 309:	8b 45 08             	mov    0x8(%ebp),%eax
 30c:	01 d0                	add    %edx,%eax
 30e:	0f b6 00             	movzbl (%eax),%eax
 311:	84 c0                	test   %al,%al
 313:	75 ed                	jne    302 <strlen+0xf>
    ;
  return n;
 315:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 318:	c9                   	leave
 319:	c3                   	ret

0000031a <memset>:

void*
memset(void *dst, int c, uint n)
{
 31a:	55                   	push   %ebp
 31b:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 31d:	8b 45 10             	mov    0x10(%ebp),%eax
 320:	50                   	push   %eax
 321:	ff 75 0c             	push   0xc(%ebp)
 324:	ff 75 08             	push   0x8(%ebp)
 327:	e8 32 ff ff ff       	call   25e <stosb>
 32c:	83 c4 0c             	add    $0xc,%esp
  return dst;
 32f:	8b 45 08             	mov    0x8(%ebp),%eax
}
 332:	c9                   	leave
 333:	c3                   	ret

00000334 <strchr>:

char*
strchr(const char *s, char c)
{
 334:	55                   	push   %ebp
 335:	89 e5                	mov    %esp,%ebp
 337:	83 ec 04             	sub    $0x4,%esp
 33a:	8b 45 0c             	mov    0xc(%ebp),%eax
 33d:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 340:	eb 14                	jmp    356 <strchr+0x22>
    if(*s == c)
 342:	8b 45 08             	mov    0x8(%ebp),%eax
 345:	0f b6 00             	movzbl (%eax),%eax
 348:	38 45 fc             	cmp    %al,-0x4(%ebp)
 34b:	75 05                	jne    352 <strchr+0x1e>
      return (char*)s;
 34d:	8b 45 08             	mov    0x8(%ebp),%eax
 350:	eb 13                	jmp    365 <strchr+0x31>
  for(; *s; s++)
 352:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 356:	8b 45 08             	mov    0x8(%ebp),%eax
 359:	0f b6 00             	movzbl (%eax),%eax
 35c:	84 c0                	test   %al,%al
 35e:	75 e2                	jne    342 <strchr+0xe>
  return 0;
 360:	b8 00 00 00 00       	mov    $0x0,%eax
}
 365:	c9                   	leave
 366:	c3                   	ret

00000367 <gets>:

char*
gets(char *buf, int max)
{
 367:	55                   	push   %ebp
 368:	89 e5                	mov    %esp,%ebp
 36a:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 36d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 374:	eb 42                	jmp    3b8 <gets+0x51>
    cc = read(0, &c, 1);
 376:	83 ec 04             	sub    $0x4,%esp
 379:	6a 01                	push   $0x1
 37b:	8d 45 ef             	lea    -0x11(%ebp),%eax
 37e:	50                   	push   %eax
 37f:	6a 00                	push   $0x0
 381:	e8 47 01 00 00       	call   4cd <read>
 386:	83 c4 10             	add    $0x10,%esp
 389:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 38c:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 390:	7e 33                	jle    3c5 <gets+0x5e>
      break;
    buf[i++] = c;
 392:	8b 45 f4             	mov    -0xc(%ebp),%eax
 395:	8d 50 01             	lea    0x1(%eax),%edx
 398:	89 55 f4             	mov    %edx,-0xc(%ebp)
 39b:	89 c2                	mov    %eax,%edx
 39d:	8b 45 08             	mov    0x8(%ebp),%eax
 3a0:	01 c2                	add    %eax,%edx
 3a2:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 3a6:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 3a8:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 3ac:	3c 0a                	cmp    $0xa,%al
 3ae:	74 16                	je     3c6 <gets+0x5f>
 3b0:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 3b4:	3c 0d                	cmp    $0xd,%al
 3b6:	74 0e                	je     3c6 <gets+0x5f>
  for(i=0; i+1 < max; ){
 3b8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3bb:	83 c0 01             	add    $0x1,%eax
 3be:	39 45 0c             	cmp    %eax,0xc(%ebp)
 3c1:	7f b3                	jg     376 <gets+0xf>
 3c3:	eb 01                	jmp    3c6 <gets+0x5f>
      break;
 3c5:	90                   	nop
      break;
  }
  buf[i] = '\0';
 3c6:	8b 55 f4             	mov    -0xc(%ebp),%edx
 3c9:	8b 45 08             	mov    0x8(%ebp),%eax
 3cc:	01 d0                	add    %edx,%eax
 3ce:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 3d1:	8b 45 08             	mov    0x8(%ebp),%eax
}
 3d4:	c9                   	leave
 3d5:	c3                   	ret

000003d6 <stat>:

int
stat(char *n, struct stat *st)
{
 3d6:	55                   	push   %ebp
 3d7:	89 e5                	mov    %esp,%ebp
 3d9:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3dc:	83 ec 08             	sub    $0x8,%esp
 3df:	6a 00                	push   $0x0
 3e1:	ff 75 08             	push   0x8(%ebp)
 3e4:	e8 0c 01 00 00       	call   4f5 <open>
 3e9:	83 c4 10             	add    $0x10,%esp
 3ec:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 3ef:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 3f3:	79 07                	jns    3fc <stat+0x26>
    return -1;
 3f5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 3fa:	eb 25                	jmp    421 <stat+0x4b>
  r = fstat(fd, st);
 3fc:	83 ec 08             	sub    $0x8,%esp
 3ff:	ff 75 0c             	push   0xc(%ebp)
 402:	ff 75 f4             	push   -0xc(%ebp)
 405:	e8 03 01 00 00       	call   50d <fstat>
 40a:	83 c4 10             	add    $0x10,%esp
 40d:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 410:	83 ec 0c             	sub    $0xc,%esp
 413:	ff 75 f4             	push   -0xc(%ebp)
 416:	e8 c2 00 00 00       	call   4dd <close>
 41b:	83 c4 10             	add    $0x10,%esp
  return r;
 41e:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 421:	c9                   	leave
 422:	c3                   	ret

00000423 <atoi>:

int
atoi(const char *s)
{
 423:	55                   	push   %ebp
 424:	89 e5                	mov    %esp,%ebp
 426:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 429:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 430:	eb 25                	jmp    457 <atoi+0x34>
    n = n*10 + *s++ - '0';
 432:	8b 55 fc             	mov    -0x4(%ebp),%edx
 435:	89 d0                	mov    %edx,%eax
 437:	c1 e0 02             	shl    $0x2,%eax
 43a:	01 d0                	add    %edx,%eax
 43c:	01 c0                	add    %eax,%eax
 43e:	89 c1                	mov    %eax,%ecx
 440:	8b 45 08             	mov    0x8(%ebp),%eax
 443:	8d 50 01             	lea    0x1(%eax),%edx
 446:	89 55 08             	mov    %edx,0x8(%ebp)
 449:	0f b6 00             	movzbl (%eax),%eax
 44c:	0f be c0             	movsbl %al,%eax
 44f:	01 c8                	add    %ecx,%eax
 451:	83 e8 30             	sub    $0x30,%eax
 454:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 457:	8b 45 08             	mov    0x8(%ebp),%eax
 45a:	0f b6 00             	movzbl (%eax),%eax
 45d:	3c 2f                	cmp    $0x2f,%al
 45f:	7e 0a                	jle    46b <atoi+0x48>
 461:	8b 45 08             	mov    0x8(%ebp),%eax
 464:	0f b6 00             	movzbl (%eax),%eax
 467:	3c 39                	cmp    $0x39,%al
 469:	7e c7                	jle    432 <atoi+0xf>
  return n;
 46b:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 46e:	c9                   	leave
 46f:	c3                   	ret

00000470 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 470:	55                   	push   %ebp
 471:	89 e5                	mov    %esp,%ebp
 473:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;

  dst = vdst;
 476:	8b 45 08             	mov    0x8(%ebp),%eax
 479:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 47c:	8b 45 0c             	mov    0xc(%ebp),%eax
 47f:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 482:	eb 17                	jmp    49b <memmove+0x2b>
    *dst++ = *src++;
 484:	8b 55 f8             	mov    -0x8(%ebp),%edx
 487:	8d 42 01             	lea    0x1(%edx),%eax
 48a:	89 45 f8             	mov    %eax,-0x8(%ebp)
 48d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 490:	8d 48 01             	lea    0x1(%eax),%ecx
 493:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 496:	0f b6 12             	movzbl (%edx),%edx
 499:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 49b:	8b 45 10             	mov    0x10(%ebp),%eax
 49e:	8d 50 ff             	lea    -0x1(%eax),%edx
 4a1:	89 55 10             	mov    %edx,0x10(%ebp)
 4a4:	85 c0                	test   %eax,%eax
 4a6:	7f dc                	jg     484 <memmove+0x14>
  return vdst;
 4a8:	8b 45 08             	mov    0x8(%ebp),%eax
}
 4ab:	c9                   	leave
 4ac:	c3                   	ret

000004ad <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 4ad:	b8 01 00 00 00       	mov    $0x1,%eax
 4b2:	cd 40                	int    $0x40
 4b4:	c3                   	ret

000004b5 <exit>:
SYSCALL(exit)
 4b5:	b8 02 00 00 00       	mov    $0x2,%eax
 4ba:	cd 40                	int    $0x40
 4bc:	c3                   	ret

000004bd <wait>:
SYSCALL(wait)
 4bd:	b8 03 00 00 00       	mov    $0x3,%eax
 4c2:	cd 40                	int    $0x40
 4c4:	c3                   	ret

000004c5 <pipe>:
SYSCALL(pipe)
 4c5:	b8 04 00 00 00       	mov    $0x4,%eax
 4ca:	cd 40                	int    $0x40
 4cc:	c3                   	ret

000004cd <read>:
SYSCALL(read)
 4cd:	b8 05 00 00 00       	mov    $0x5,%eax
 4d2:	cd 40                	int    $0x40
 4d4:	c3                   	ret

000004d5 <write>:
SYSCALL(write)
 4d5:	b8 10 00 00 00       	mov    $0x10,%eax
 4da:	cd 40                	int    $0x40
 4dc:	c3                   	ret

000004dd <close>:
SYSCALL(close)
 4dd:	b8 15 00 00 00       	mov    $0x15,%eax
 4e2:	cd 40                	int    $0x40
 4e4:	c3                   	ret

000004e5 <kill>:
SYSCALL(kill)
 4e5:	b8 06 00 00 00       	mov    $0x6,%eax
 4ea:	cd 40                	int    $0x40
 4ec:	c3                   	ret

000004ed <exec>:
SYSCALL(exec)
 4ed:	b8 07 00 00 00       	mov    $0x7,%eax
 4f2:	cd 40                	int    $0x40
 4f4:	c3                   	ret

000004f5 <open>:
SYSCALL(open)
 4f5:	b8 0f 00 00 00       	mov    $0xf,%eax
 4fa:	cd 40                	int    $0x40
 4fc:	c3                   	ret

000004fd <mknod>:
SYSCALL(mknod)
 4fd:	b8 11 00 00 00       	mov    $0x11,%eax
 502:	cd 40                	int    $0x40
 504:	c3                   	ret

00000505 <unlink>:
SYSCALL(unlink)
 505:	b8 12 00 00 00       	mov    $0x12,%eax
 50a:	cd 40                	int    $0x40
 50c:	c3                   	ret

0000050d <fstat>:
SYSCALL(fstat)
 50d:	b8 08 00 00 00       	mov    $0x8,%eax
 512:	cd 40                	int    $0x40
 514:	c3                   	ret

00000515 <link>:
SYSCALL(link)
 515:	b8 13 00 00 00       	mov    $0x13,%eax
 51a:	cd 40                	int    $0x40
 51c:	c3                   	ret

0000051d <mkdir>:
SYSCALL(mkdir)
 51d:	b8 14 00 00 00       	mov    $0x14,%eax
 522:	cd 40                	int    $0x40
 524:	c3                   	ret

00000525 <chdir>:
SYSCALL(chdir)
 525:	b8 09 00 00 00       	mov    $0x9,%eax
 52a:	cd 40                	int    $0x40
 52c:	c3                   	ret

0000052d <dup>:
SYSCALL(dup)
 52d:	b8 0a 00 00 00       	mov    $0xa,%eax
 532:	cd 40                	int    $0x40
 534:	c3                   	ret

00000535 <getpid>:
SYSCALL(getpid)
 535:	b8 0b 00 00 00       	mov    $0xb,%eax
 53a:	cd 40                	int    $0x40
 53c:	c3                   	ret

0000053d <sbrk>:
SYSCALL(sbrk)
 53d:	b8 0c 00 00 00       	mov    $0xc,%eax
 542:	cd 40                	int    $0x40
 544:	c3                   	ret

00000545 <sleep>:
SYSCALL(sleep)
 545:	b8 0d 00 00 00       	mov    $0xd,%eax
 54a:	cd 40                	int    $0x40
 54c:	c3                   	ret

0000054d <uptime>:
SYSCALL(uptime)
 54d:	b8 0e 00 00 00       	mov    $0xe,%eax
 552:	cd 40                	int    $0x40
 554:	c3                   	ret

00000555 <uthread_init>:
 555:	b8 16 00 00 00       	mov    $0x16,%eax
 55a:	cd 40                	int    $0x40
 55c:	c3                   	ret

0000055d <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 55d:	55                   	push   %ebp
 55e:	89 e5                	mov    %esp,%ebp
 560:	83 ec 18             	sub    $0x18,%esp
 563:	8b 45 0c             	mov    0xc(%ebp),%eax
 566:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 569:	83 ec 04             	sub    $0x4,%esp
 56c:	6a 01                	push   $0x1
 56e:	8d 45 f4             	lea    -0xc(%ebp),%eax
 571:	50                   	push   %eax
 572:	ff 75 08             	push   0x8(%ebp)
 575:	e8 5b ff ff ff       	call   4d5 <write>
 57a:	83 c4 10             	add    $0x10,%esp
}
 57d:	90                   	nop
 57e:	c9                   	leave
 57f:	c3                   	ret

00000580 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 580:	55                   	push   %ebp
 581:	89 e5                	mov    %esp,%ebp
 583:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 586:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 58d:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 591:	74 17                	je     5aa <printint+0x2a>
 593:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 597:	79 11                	jns    5aa <printint+0x2a>
    neg = 1;
 599:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 5a0:	8b 45 0c             	mov    0xc(%ebp),%eax
 5a3:	f7 d8                	neg    %eax
 5a5:	89 45 ec             	mov    %eax,-0x14(%ebp)
 5a8:	eb 06                	jmp    5b0 <printint+0x30>
  } else {
    x = xx;
 5aa:	8b 45 0c             	mov    0xc(%ebp),%eax
 5ad:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 5b0:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 5b7:	8b 4d 10             	mov    0x10(%ebp),%ecx
 5ba:	8b 45 ec             	mov    -0x14(%ebp),%eax
 5bd:	ba 00 00 00 00       	mov    $0x0,%edx
 5c2:	f7 f1                	div    %ecx
 5c4:	89 d1                	mov    %edx,%ecx
 5c6:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5c9:	8d 50 01             	lea    0x1(%eax),%edx
 5cc:	89 55 f4             	mov    %edx,-0xc(%ebp)
 5cf:	0f b6 91 ec 0c 00 00 	movzbl 0xcec(%ecx),%edx
 5d6:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 5da:	8b 4d 10             	mov    0x10(%ebp),%ecx
 5dd:	8b 45 ec             	mov    -0x14(%ebp),%eax
 5e0:	ba 00 00 00 00       	mov    $0x0,%edx
 5e5:	f7 f1                	div    %ecx
 5e7:	89 45 ec             	mov    %eax,-0x14(%ebp)
 5ea:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 5ee:	75 c7                	jne    5b7 <printint+0x37>
  if(neg)
 5f0:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 5f4:	74 2d                	je     623 <printint+0xa3>
    buf[i++] = '-';
 5f6:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5f9:	8d 50 01             	lea    0x1(%eax),%edx
 5fc:	89 55 f4             	mov    %edx,-0xc(%ebp)
 5ff:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 604:	eb 1d                	jmp    623 <printint+0xa3>
    putc(fd, buf[i]);
 606:	8d 55 dc             	lea    -0x24(%ebp),%edx
 609:	8b 45 f4             	mov    -0xc(%ebp),%eax
 60c:	01 d0                	add    %edx,%eax
 60e:	0f b6 00             	movzbl (%eax),%eax
 611:	0f be c0             	movsbl %al,%eax
 614:	83 ec 08             	sub    $0x8,%esp
 617:	50                   	push   %eax
 618:	ff 75 08             	push   0x8(%ebp)
 61b:	e8 3d ff ff ff       	call   55d <putc>
 620:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 623:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 627:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 62b:	79 d9                	jns    606 <printint+0x86>
}
 62d:	90                   	nop
 62e:	90                   	nop
 62f:	c9                   	leave
 630:	c3                   	ret

00000631 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 631:	55                   	push   %ebp
 632:	89 e5                	mov    %esp,%ebp
 634:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 637:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 63e:	8d 45 0c             	lea    0xc(%ebp),%eax
 641:	83 c0 04             	add    $0x4,%eax
 644:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 647:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 64e:	e9 59 01 00 00       	jmp    7ac <printf+0x17b>
    c = fmt[i] & 0xff;
 653:	8b 55 0c             	mov    0xc(%ebp),%edx
 656:	8b 45 f0             	mov    -0x10(%ebp),%eax
 659:	01 d0                	add    %edx,%eax
 65b:	0f b6 00             	movzbl (%eax),%eax
 65e:	0f be c0             	movsbl %al,%eax
 661:	25 ff 00 00 00       	and    $0xff,%eax
 666:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 669:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 66d:	75 2c                	jne    69b <printf+0x6a>
      if(c == '%'){
 66f:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 673:	75 0c                	jne    681 <printf+0x50>
        state = '%';
 675:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 67c:	e9 27 01 00 00       	jmp    7a8 <printf+0x177>
      } else {
        putc(fd, c);
 681:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 684:	0f be c0             	movsbl %al,%eax
 687:	83 ec 08             	sub    $0x8,%esp
 68a:	50                   	push   %eax
 68b:	ff 75 08             	push   0x8(%ebp)
 68e:	e8 ca fe ff ff       	call   55d <putc>
 693:	83 c4 10             	add    $0x10,%esp
 696:	e9 0d 01 00 00       	jmp    7a8 <printf+0x177>
      }
    } else if(state == '%'){
 69b:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 69f:	0f 85 03 01 00 00    	jne    7a8 <printf+0x177>
      if(c == 'd'){
 6a5:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 6a9:	75 1e                	jne    6c9 <printf+0x98>
        printint(fd, *ap, 10, 1);
 6ab:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6ae:	8b 00                	mov    (%eax),%eax
 6b0:	6a 01                	push   $0x1
 6b2:	6a 0a                	push   $0xa
 6b4:	50                   	push   %eax
 6b5:	ff 75 08             	push   0x8(%ebp)
 6b8:	e8 c3 fe ff ff       	call   580 <printint>
 6bd:	83 c4 10             	add    $0x10,%esp
        ap++;
 6c0:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 6c4:	e9 d8 00 00 00       	jmp    7a1 <printf+0x170>
      } else if(c == 'x' || c == 'p'){
 6c9:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 6cd:	74 06                	je     6d5 <printf+0xa4>
 6cf:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 6d3:	75 1e                	jne    6f3 <printf+0xc2>
        printint(fd, *ap, 16, 0);
 6d5:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6d8:	8b 00                	mov    (%eax),%eax
 6da:	6a 00                	push   $0x0
 6dc:	6a 10                	push   $0x10
 6de:	50                   	push   %eax
 6df:	ff 75 08             	push   0x8(%ebp)
 6e2:	e8 99 fe ff ff       	call   580 <printint>
 6e7:	83 c4 10             	add    $0x10,%esp
        ap++;
 6ea:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 6ee:	e9 ae 00 00 00       	jmp    7a1 <printf+0x170>
      } else if(c == 's'){
 6f3:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 6f7:	75 43                	jne    73c <printf+0x10b>
        s = (char*)*ap;
 6f9:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6fc:	8b 00                	mov    (%eax),%eax
 6fe:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 701:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 705:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 709:	75 25                	jne    730 <printf+0xff>
          s = "(null)";
 70b:	c7 45 f4 24 0a 00 00 	movl   $0xa24,-0xc(%ebp)
        while(*s != 0){
 712:	eb 1c                	jmp    730 <printf+0xff>
          putc(fd, *s);
 714:	8b 45 f4             	mov    -0xc(%ebp),%eax
 717:	0f b6 00             	movzbl (%eax),%eax
 71a:	0f be c0             	movsbl %al,%eax
 71d:	83 ec 08             	sub    $0x8,%esp
 720:	50                   	push   %eax
 721:	ff 75 08             	push   0x8(%ebp)
 724:	e8 34 fe ff ff       	call   55d <putc>
 729:	83 c4 10             	add    $0x10,%esp
          s++;
 72c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 730:	8b 45 f4             	mov    -0xc(%ebp),%eax
 733:	0f b6 00             	movzbl (%eax),%eax
 736:	84 c0                	test   %al,%al
 738:	75 da                	jne    714 <printf+0xe3>
 73a:	eb 65                	jmp    7a1 <printf+0x170>
        }
      } else if(c == 'c'){
 73c:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 740:	75 1d                	jne    75f <printf+0x12e>
        putc(fd, *ap);
 742:	8b 45 e8             	mov    -0x18(%ebp),%eax
 745:	8b 00                	mov    (%eax),%eax
 747:	0f be c0             	movsbl %al,%eax
 74a:	83 ec 08             	sub    $0x8,%esp
 74d:	50                   	push   %eax
 74e:	ff 75 08             	push   0x8(%ebp)
 751:	e8 07 fe ff ff       	call   55d <putc>
 756:	83 c4 10             	add    $0x10,%esp
        ap++;
 759:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 75d:	eb 42                	jmp    7a1 <printf+0x170>
      } else if(c == '%'){
 75f:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 763:	75 17                	jne    77c <printf+0x14b>
        putc(fd, c);
 765:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 768:	0f be c0             	movsbl %al,%eax
 76b:	83 ec 08             	sub    $0x8,%esp
 76e:	50                   	push   %eax
 76f:	ff 75 08             	push   0x8(%ebp)
 772:	e8 e6 fd ff ff       	call   55d <putc>
 777:	83 c4 10             	add    $0x10,%esp
 77a:	eb 25                	jmp    7a1 <printf+0x170>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 77c:	83 ec 08             	sub    $0x8,%esp
 77f:	6a 25                	push   $0x25
 781:	ff 75 08             	push   0x8(%ebp)
 784:	e8 d4 fd ff ff       	call   55d <putc>
 789:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 78c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 78f:	0f be c0             	movsbl %al,%eax
 792:	83 ec 08             	sub    $0x8,%esp
 795:	50                   	push   %eax
 796:	ff 75 08             	push   0x8(%ebp)
 799:	e8 bf fd ff ff       	call   55d <putc>
 79e:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 7a1:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 7a8:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 7ac:	8b 55 0c             	mov    0xc(%ebp),%edx
 7af:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7b2:	01 d0                	add    %edx,%eax
 7b4:	0f b6 00             	movzbl (%eax),%eax
 7b7:	84 c0                	test   %al,%al
 7b9:	0f 85 94 fe ff ff    	jne    653 <printf+0x22>
    }
  }
}
 7bf:	90                   	nop
 7c0:	90                   	nop
 7c1:	c9                   	leave
 7c2:	c3                   	ret

000007c3 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 7c3:	55                   	push   %ebp
 7c4:	89 e5                	mov    %esp,%ebp
 7c6:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 7c9:	8b 45 08             	mov    0x8(%ebp),%eax
 7cc:	83 e8 08             	sub    $0x8,%eax
 7cf:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7d2:	a1 48 8d 00 00       	mov    0x8d48,%eax
 7d7:	89 45 fc             	mov    %eax,-0x4(%ebp)
 7da:	eb 24                	jmp    800 <free+0x3d>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 7dc:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7df:	8b 00                	mov    (%eax),%eax
 7e1:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 7e4:	72 12                	jb     7f8 <free+0x35>
 7e6:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7e9:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 7ec:	72 24                	jb     812 <free+0x4f>
 7ee:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7f1:	8b 00                	mov    (%eax),%eax
 7f3:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 7f6:	72 1a                	jb     812 <free+0x4f>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7f8:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7fb:	8b 00                	mov    (%eax),%eax
 7fd:	89 45 fc             	mov    %eax,-0x4(%ebp)
 800:	8b 45 f8             	mov    -0x8(%ebp),%eax
 803:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 806:	73 d4                	jae    7dc <free+0x19>
 808:	8b 45 fc             	mov    -0x4(%ebp),%eax
 80b:	8b 00                	mov    (%eax),%eax
 80d:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 810:	73 ca                	jae    7dc <free+0x19>
      break;
  if(bp + bp->s.size == p->s.ptr){
 812:	8b 45 f8             	mov    -0x8(%ebp),%eax
 815:	8b 40 04             	mov    0x4(%eax),%eax
 818:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 81f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 822:	01 c2                	add    %eax,%edx
 824:	8b 45 fc             	mov    -0x4(%ebp),%eax
 827:	8b 00                	mov    (%eax),%eax
 829:	39 c2                	cmp    %eax,%edx
 82b:	75 24                	jne    851 <free+0x8e>
    bp->s.size += p->s.ptr->s.size;
 82d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 830:	8b 50 04             	mov    0x4(%eax),%edx
 833:	8b 45 fc             	mov    -0x4(%ebp),%eax
 836:	8b 00                	mov    (%eax),%eax
 838:	8b 40 04             	mov    0x4(%eax),%eax
 83b:	01 c2                	add    %eax,%edx
 83d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 840:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 843:	8b 45 fc             	mov    -0x4(%ebp),%eax
 846:	8b 00                	mov    (%eax),%eax
 848:	8b 10                	mov    (%eax),%edx
 84a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 84d:	89 10                	mov    %edx,(%eax)
 84f:	eb 0a                	jmp    85b <free+0x98>
  } else
    bp->s.ptr = p->s.ptr;
 851:	8b 45 fc             	mov    -0x4(%ebp),%eax
 854:	8b 10                	mov    (%eax),%edx
 856:	8b 45 f8             	mov    -0x8(%ebp),%eax
 859:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 85b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 85e:	8b 40 04             	mov    0x4(%eax),%eax
 861:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 868:	8b 45 fc             	mov    -0x4(%ebp),%eax
 86b:	01 d0                	add    %edx,%eax
 86d:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 870:	75 20                	jne    892 <free+0xcf>
    p->s.size += bp->s.size;
 872:	8b 45 fc             	mov    -0x4(%ebp),%eax
 875:	8b 50 04             	mov    0x4(%eax),%edx
 878:	8b 45 f8             	mov    -0x8(%ebp),%eax
 87b:	8b 40 04             	mov    0x4(%eax),%eax
 87e:	01 c2                	add    %eax,%edx
 880:	8b 45 fc             	mov    -0x4(%ebp),%eax
 883:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 886:	8b 45 f8             	mov    -0x8(%ebp),%eax
 889:	8b 10                	mov    (%eax),%edx
 88b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 88e:	89 10                	mov    %edx,(%eax)
 890:	eb 08                	jmp    89a <free+0xd7>
  } else
    p->s.ptr = bp;
 892:	8b 45 fc             	mov    -0x4(%ebp),%eax
 895:	8b 55 f8             	mov    -0x8(%ebp),%edx
 898:	89 10                	mov    %edx,(%eax)
  freep = p;
 89a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 89d:	a3 48 8d 00 00       	mov    %eax,0x8d48
}
 8a2:	90                   	nop
 8a3:	c9                   	leave
 8a4:	c3                   	ret

000008a5 <morecore>:

static Header*
morecore(uint nu)
{
 8a5:	55                   	push   %ebp
 8a6:	89 e5                	mov    %esp,%ebp
 8a8:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 8ab:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 8b2:	77 07                	ja     8bb <morecore+0x16>
    nu = 4096;
 8b4:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 8bb:	8b 45 08             	mov    0x8(%ebp),%eax
 8be:	c1 e0 03             	shl    $0x3,%eax
 8c1:	83 ec 0c             	sub    $0xc,%esp
 8c4:	50                   	push   %eax
 8c5:	e8 73 fc ff ff       	call   53d <sbrk>
 8ca:	83 c4 10             	add    $0x10,%esp
 8cd:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 8d0:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 8d4:	75 07                	jne    8dd <morecore+0x38>
    return 0;
 8d6:	b8 00 00 00 00       	mov    $0x0,%eax
 8db:	eb 26                	jmp    903 <morecore+0x5e>
  hp = (Header*)p;
 8dd:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8e0:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 8e3:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8e6:	8b 55 08             	mov    0x8(%ebp),%edx
 8e9:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 8ec:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8ef:	83 c0 08             	add    $0x8,%eax
 8f2:	83 ec 0c             	sub    $0xc,%esp
 8f5:	50                   	push   %eax
 8f6:	e8 c8 fe ff ff       	call   7c3 <free>
 8fb:	83 c4 10             	add    $0x10,%esp
  return freep;
 8fe:	a1 48 8d 00 00       	mov    0x8d48,%eax
}
 903:	c9                   	leave
 904:	c3                   	ret

00000905 <malloc>:

void*
malloc(uint nbytes)
{
 905:	55                   	push   %ebp
 906:	89 e5                	mov    %esp,%ebp
 908:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 90b:	8b 45 08             	mov    0x8(%ebp),%eax
 90e:	83 c0 07             	add    $0x7,%eax
 911:	c1 e8 03             	shr    $0x3,%eax
 914:	83 c0 01             	add    $0x1,%eax
 917:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 91a:	a1 48 8d 00 00       	mov    0x8d48,%eax
 91f:	89 45 f0             	mov    %eax,-0x10(%ebp)
 922:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 926:	75 23                	jne    94b <malloc+0x46>
    base.s.ptr = freep = prevp = &base;
 928:	c7 45 f0 40 8d 00 00 	movl   $0x8d40,-0x10(%ebp)
 92f:	8b 45 f0             	mov    -0x10(%ebp),%eax
 932:	a3 48 8d 00 00       	mov    %eax,0x8d48
 937:	a1 48 8d 00 00       	mov    0x8d48,%eax
 93c:	a3 40 8d 00 00       	mov    %eax,0x8d40
    base.s.size = 0;
 941:	c7 05 44 8d 00 00 00 	movl   $0x0,0x8d44
 948:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 94b:	8b 45 f0             	mov    -0x10(%ebp),%eax
 94e:	8b 00                	mov    (%eax),%eax
 950:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 953:	8b 45 f4             	mov    -0xc(%ebp),%eax
 956:	8b 40 04             	mov    0x4(%eax),%eax
 959:	3b 45 ec             	cmp    -0x14(%ebp),%eax
 95c:	72 4d                	jb     9ab <malloc+0xa6>
      if(p->s.size == nunits)
 95e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 961:	8b 40 04             	mov    0x4(%eax),%eax
 964:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 967:	75 0c                	jne    975 <malloc+0x70>
        prevp->s.ptr = p->s.ptr;
 969:	8b 45 f4             	mov    -0xc(%ebp),%eax
 96c:	8b 10                	mov    (%eax),%edx
 96e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 971:	89 10                	mov    %edx,(%eax)
 973:	eb 26                	jmp    99b <malloc+0x96>
      else {
        p->s.size -= nunits;
 975:	8b 45 f4             	mov    -0xc(%ebp),%eax
 978:	8b 40 04             	mov    0x4(%eax),%eax
 97b:	2b 45 ec             	sub    -0x14(%ebp),%eax
 97e:	89 c2                	mov    %eax,%edx
 980:	8b 45 f4             	mov    -0xc(%ebp),%eax
 983:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 986:	8b 45 f4             	mov    -0xc(%ebp),%eax
 989:	8b 40 04             	mov    0x4(%eax),%eax
 98c:	c1 e0 03             	shl    $0x3,%eax
 98f:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 992:	8b 45 f4             	mov    -0xc(%ebp),%eax
 995:	8b 55 ec             	mov    -0x14(%ebp),%edx
 998:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 99b:	8b 45 f0             	mov    -0x10(%ebp),%eax
 99e:	a3 48 8d 00 00       	mov    %eax,0x8d48
      return (void*)(p + 1);
 9a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9a6:	83 c0 08             	add    $0x8,%eax
 9a9:	eb 3b                	jmp    9e6 <malloc+0xe1>
    }
    if(p == freep)
 9ab:	a1 48 8d 00 00       	mov    0x8d48,%eax
 9b0:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 9b3:	75 1e                	jne    9d3 <malloc+0xce>
      if((p = morecore(nunits)) == 0)
 9b5:	83 ec 0c             	sub    $0xc,%esp
 9b8:	ff 75 ec             	push   -0x14(%ebp)
 9bb:	e8 e5 fe ff ff       	call   8a5 <morecore>
 9c0:	83 c4 10             	add    $0x10,%esp
 9c3:	89 45 f4             	mov    %eax,-0xc(%ebp)
 9c6:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 9ca:	75 07                	jne    9d3 <malloc+0xce>
        return 0;
 9cc:	b8 00 00 00 00       	mov    $0x0,%eax
 9d1:	eb 13                	jmp    9e6 <malloc+0xe1>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9d3:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9d6:	89 45 f0             	mov    %eax,-0x10(%ebp)
 9d9:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9dc:	8b 00                	mov    (%eax),%eax
 9de:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 9e1:	e9 6d ff ff ff       	jmp    953 <malloc+0x4e>
  }
}
 9e6:	c9                   	leave
 9e7:	c3                   	ret
