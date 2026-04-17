
_hello:     file format elf32-i386


Disassembly of section .text:

00000000 <main>:
#include "types.h"
#include "user.h"

int main(int argc, char *argv[]) {
   0:	8d 4c 24 04          	lea    0x4(%esp),%ecx
   4:	83 e4 f0             	and    $0xfffffff0,%esp
   7:	ff 71 fc             	push   -0x4(%ecx)
   a:	55                   	push   %ebp
   b:	89 e5                	mov    %esp,%ebp
   d:	51                   	push   %ecx
   e:	83 ec 04             	sub    $0x4,%esp
    printf(1,"Hello world!\n");
  11:	83 ec 08             	sub    $0x8,%esp
  14:	68 ca 07 00 00       	push   $0x7ca
  19:	6a 01                	push   $0x1
  1b:	e8 f3 03 00 00       	call   413 <printf>
  20:	83 c4 10             	add    $0x10,%esp
    exit();
  23:	e8 57 02 00 00       	call   27f <exit>

00000028 <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
  28:	55                   	push   %ebp
  29:	89 e5                	mov    %esp,%ebp
  2b:	57                   	push   %edi
  2c:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
  2d:	8b 4d 08             	mov    0x8(%ebp),%ecx
  30:	8b 55 10             	mov    0x10(%ebp),%edx
  33:	8b 45 0c             	mov    0xc(%ebp),%eax
  36:	89 cb                	mov    %ecx,%ebx
  38:	89 df                	mov    %ebx,%edi
  3a:	89 d1                	mov    %edx,%ecx
  3c:	fc                   	cld
  3d:	f3 aa                	rep stos %al,%es:(%edi)
  3f:	89 ca                	mov    %ecx,%edx
  41:	89 fb                	mov    %edi,%ebx
  43:	89 5d 08             	mov    %ebx,0x8(%ebp)
  46:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
  49:	90                   	nop
  4a:	5b                   	pop    %ebx
  4b:	5f                   	pop    %edi
  4c:	5d                   	pop    %ebp
  4d:	c3                   	ret

0000004e <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
  4e:	55                   	push   %ebp
  4f:	89 e5                	mov    %esp,%ebp
  51:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
  54:	8b 45 08             	mov    0x8(%ebp),%eax
  57:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
  5a:	90                   	nop
  5b:	8b 55 0c             	mov    0xc(%ebp),%edx
  5e:	8d 42 01             	lea    0x1(%edx),%eax
  61:	89 45 0c             	mov    %eax,0xc(%ebp)
  64:	8b 45 08             	mov    0x8(%ebp),%eax
  67:	8d 48 01             	lea    0x1(%eax),%ecx
  6a:	89 4d 08             	mov    %ecx,0x8(%ebp)
  6d:	0f b6 12             	movzbl (%edx),%edx
  70:	88 10                	mov    %dl,(%eax)
  72:	0f b6 00             	movzbl (%eax),%eax
  75:	84 c0                	test   %al,%al
  77:	75 e2                	jne    5b <strcpy+0xd>
    ;
  return os;
  79:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
  7c:	c9                   	leave
  7d:	c3                   	ret

0000007e <strcmp>:

int
strcmp(const char *p, const char *q)
{
  7e:	55                   	push   %ebp
  7f:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
  81:	eb 08                	jmp    8b <strcmp+0xd>
    p++, q++;
  83:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  87:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
  8b:	8b 45 08             	mov    0x8(%ebp),%eax
  8e:	0f b6 00             	movzbl (%eax),%eax
  91:	84 c0                	test   %al,%al
  93:	74 10                	je     a5 <strcmp+0x27>
  95:	8b 45 08             	mov    0x8(%ebp),%eax
  98:	0f b6 10             	movzbl (%eax),%edx
  9b:	8b 45 0c             	mov    0xc(%ebp),%eax
  9e:	0f b6 00             	movzbl (%eax),%eax
  a1:	38 c2                	cmp    %al,%dl
  a3:	74 de                	je     83 <strcmp+0x5>
  return (uchar)*p - (uchar)*q;
  a5:	8b 45 08             	mov    0x8(%ebp),%eax
  a8:	0f b6 00             	movzbl (%eax),%eax
  ab:	0f b6 d0             	movzbl %al,%edx
  ae:	8b 45 0c             	mov    0xc(%ebp),%eax
  b1:	0f b6 00             	movzbl (%eax),%eax
  b4:	0f b6 c0             	movzbl %al,%eax
  b7:	29 c2                	sub    %eax,%edx
  b9:	89 d0                	mov    %edx,%eax
}
  bb:	5d                   	pop    %ebp
  bc:	c3                   	ret

000000bd <strlen>:

uint
strlen(char *s)
{
  bd:	55                   	push   %ebp
  be:	89 e5                	mov    %esp,%ebp
  c0:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
  c3:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  ca:	eb 04                	jmp    d0 <strlen+0x13>
  cc:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  d0:	8b 55 fc             	mov    -0x4(%ebp),%edx
  d3:	8b 45 08             	mov    0x8(%ebp),%eax
  d6:	01 d0                	add    %edx,%eax
  d8:	0f b6 00             	movzbl (%eax),%eax
  db:	84 c0                	test   %al,%al
  dd:	75 ed                	jne    cc <strlen+0xf>
    ;
  return n;
  df:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
  e2:	c9                   	leave
  e3:	c3                   	ret

000000e4 <memset>:

void*
memset(void *dst, int c, uint n)
{
  e4:	55                   	push   %ebp
  e5:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
  e7:	8b 45 10             	mov    0x10(%ebp),%eax
  ea:	50                   	push   %eax
  eb:	ff 75 0c             	push   0xc(%ebp)
  ee:	ff 75 08             	push   0x8(%ebp)
  f1:	e8 32 ff ff ff       	call   28 <stosb>
  f6:	83 c4 0c             	add    $0xc,%esp
  return dst;
  f9:	8b 45 08             	mov    0x8(%ebp),%eax
}
  fc:	c9                   	leave
  fd:	c3                   	ret

000000fe <strchr>:

char*
strchr(const char *s, char c)
{
  fe:	55                   	push   %ebp
  ff:	89 e5                	mov    %esp,%ebp
 101:	83 ec 04             	sub    $0x4,%esp
 104:	8b 45 0c             	mov    0xc(%ebp),%eax
 107:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 10a:	eb 14                	jmp    120 <strchr+0x22>
    if(*s == c)
 10c:	8b 45 08             	mov    0x8(%ebp),%eax
 10f:	0f b6 00             	movzbl (%eax),%eax
 112:	38 45 fc             	cmp    %al,-0x4(%ebp)
 115:	75 05                	jne    11c <strchr+0x1e>
      return (char*)s;
 117:	8b 45 08             	mov    0x8(%ebp),%eax
 11a:	eb 13                	jmp    12f <strchr+0x31>
  for(; *s; s++)
 11c:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 120:	8b 45 08             	mov    0x8(%ebp),%eax
 123:	0f b6 00             	movzbl (%eax),%eax
 126:	84 c0                	test   %al,%al
 128:	75 e2                	jne    10c <strchr+0xe>
  return 0;
 12a:	b8 00 00 00 00       	mov    $0x0,%eax
}
 12f:	c9                   	leave
 130:	c3                   	ret

00000131 <gets>:

char*
gets(char *buf, int max)
{
 131:	55                   	push   %ebp
 132:	89 e5                	mov    %esp,%ebp
 134:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 137:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 13e:	eb 42                	jmp    182 <gets+0x51>
    cc = read(0, &c, 1);
 140:	83 ec 04             	sub    $0x4,%esp
 143:	6a 01                	push   $0x1
 145:	8d 45 ef             	lea    -0x11(%ebp),%eax
 148:	50                   	push   %eax
 149:	6a 00                	push   $0x0
 14b:	e8 47 01 00 00       	call   297 <read>
 150:	83 c4 10             	add    $0x10,%esp
 153:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 156:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 15a:	7e 33                	jle    18f <gets+0x5e>
      break;
    buf[i++] = c;
 15c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 15f:	8d 50 01             	lea    0x1(%eax),%edx
 162:	89 55 f4             	mov    %edx,-0xc(%ebp)
 165:	89 c2                	mov    %eax,%edx
 167:	8b 45 08             	mov    0x8(%ebp),%eax
 16a:	01 c2                	add    %eax,%edx
 16c:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 170:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 172:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 176:	3c 0a                	cmp    $0xa,%al
 178:	74 16                	je     190 <gets+0x5f>
 17a:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 17e:	3c 0d                	cmp    $0xd,%al
 180:	74 0e                	je     190 <gets+0x5f>
  for(i=0; i+1 < max; ){
 182:	8b 45 f4             	mov    -0xc(%ebp),%eax
 185:	83 c0 01             	add    $0x1,%eax
 188:	39 45 0c             	cmp    %eax,0xc(%ebp)
 18b:	7f b3                	jg     140 <gets+0xf>
 18d:	eb 01                	jmp    190 <gets+0x5f>
      break;
 18f:	90                   	nop
      break;
  }
  buf[i] = '\0';
 190:	8b 55 f4             	mov    -0xc(%ebp),%edx
 193:	8b 45 08             	mov    0x8(%ebp),%eax
 196:	01 d0                	add    %edx,%eax
 198:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 19b:	8b 45 08             	mov    0x8(%ebp),%eax
}
 19e:	c9                   	leave
 19f:	c3                   	ret

000001a0 <stat>:

int
stat(char *n, struct stat *st)
{
 1a0:	55                   	push   %ebp
 1a1:	89 e5                	mov    %esp,%ebp
 1a3:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 1a6:	83 ec 08             	sub    $0x8,%esp
 1a9:	6a 00                	push   $0x0
 1ab:	ff 75 08             	push   0x8(%ebp)
 1ae:	e8 0c 01 00 00       	call   2bf <open>
 1b3:	83 c4 10             	add    $0x10,%esp
 1b6:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 1b9:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 1bd:	79 07                	jns    1c6 <stat+0x26>
    return -1;
 1bf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 1c4:	eb 25                	jmp    1eb <stat+0x4b>
  r = fstat(fd, st);
 1c6:	83 ec 08             	sub    $0x8,%esp
 1c9:	ff 75 0c             	push   0xc(%ebp)
 1cc:	ff 75 f4             	push   -0xc(%ebp)
 1cf:	e8 03 01 00 00       	call   2d7 <fstat>
 1d4:	83 c4 10             	add    $0x10,%esp
 1d7:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 1da:	83 ec 0c             	sub    $0xc,%esp
 1dd:	ff 75 f4             	push   -0xc(%ebp)
 1e0:	e8 c2 00 00 00       	call   2a7 <close>
 1e5:	83 c4 10             	add    $0x10,%esp
  return r;
 1e8:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 1eb:	c9                   	leave
 1ec:	c3                   	ret

000001ed <atoi>:

int
atoi(const char *s)
{
 1ed:	55                   	push   %ebp
 1ee:	89 e5                	mov    %esp,%ebp
 1f0:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 1f3:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 1fa:	eb 25                	jmp    221 <atoi+0x34>
    n = n*10 + *s++ - '0';
 1fc:	8b 55 fc             	mov    -0x4(%ebp),%edx
 1ff:	89 d0                	mov    %edx,%eax
 201:	c1 e0 02             	shl    $0x2,%eax
 204:	01 d0                	add    %edx,%eax
 206:	01 c0                	add    %eax,%eax
 208:	89 c1                	mov    %eax,%ecx
 20a:	8b 45 08             	mov    0x8(%ebp),%eax
 20d:	8d 50 01             	lea    0x1(%eax),%edx
 210:	89 55 08             	mov    %edx,0x8(%ebp)
 213:	0f b6 00             	movzbl (%eax),%eax
 216:	0f be c0             	movsbl %al,%eax
 219:	01 c8                	add    %ecx,%eax
 21b:	83 e8 30             	sub    $0x30,%eax
 21e:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 221:	8b 45 08             	mov    0x8(%ebp),%eax
 224:	0f b6 00             	movzbl (%eax),%eax
 227:	3c 2f                	cmp    $0x2f,%al
 229:	7e 0a                	jle    235 <atoi+0x48>
 22b:	8b 45 08             	mov    0x8(%ebp),%eax
 22e:	0f b6 00             	movzbl (%eax),%eax
 231:	3c 39                	cmp    $0x39,%al
 233:	7e c7                	jle    1fc <atoi+0xf>
  return n;
 235:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 238:	c9                   	leave
 239:	c3                   	ret

0000023a <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 23a:	55                   	push   %ebp
 23b:	89 e5                	mov    %esp,%ebp
 23d:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;

  dst = vdst;
 240:	8b 45 08             	mov    0x8(%ebp),%eax
 243:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 246:	8b 45 0c             	mov    0xc(%ebp),%eax
 249:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 24c:	eb 17                	jmp    265 <memmove+0x2b>
    *dst++ = *src++;
 24e:	8b 55 f8             	mov    -0x8(%ebp),%edx
 251:	8d 42 01             	lea    0x1(%edx),%eax
 254:	89 45 f8             	mov    %eax,-0x8(%ebp)
 257:	8b 45 fc             	mov    -0x4(%ebp),%eax
 25a:	8d 48 01             	lea    0x1(%eax),%ecx
 25d:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 260:	0f b6 12             	movzbl (%edx),%edx
 263:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 265:	8b 45 10             	mov    0x10(%ebp),%eax
 268:	8d 50 ff             	lea    -0x1(%eax),%edx
 26b:	89 55 10             	mov    %edx,0x10(%ebp)
 26e:	85 c0                	test   %eax,%eax
 270:	7f dc                	jg     24e <memmove+0x14>
  return vdst;
 272:	8b 45 08             	mov    0x8(%ebp),%eax
}
 275:	c9                   	leave
 276:	c3                   	ret

00000277 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 277:	b8 01 00 00 00       	mov    $0x1,%eax
 27c:	cd 40                	int    $0x40
 27e:	c3                   	ret

0000027f <exit>:
SYSCALL(exit)
 27f:	b8 02 00 00 00       	mov    $0x2,%eax
 284:	cd 40                	int    $0x40
 286:	c3                   	ret

00000287 <wait>:
SYSCALL(wait)
 287:	b8 03 00 00 00       	mov    $0x3,%eax
 28c:	cd 40                	int    $0x40
 28e:	c3                   	ret

0000028f <pipe>:
SYSCALL(pipe)
 28f:	b8 04 00 00 00       	mov    $0x4,%eax
 294:	cd 40                	int    $0x40
 296:	c3                   	ret

00000297 <read>:
SYSCALL(read)
 297:	b8 05 00 00 00       	mov    $0x5,%eax
 29c:	cd 40                	int    $0x40
 29e:	c3                   	ret

0000029f <write>:
SYSCALL(write)
 29f:	b8 10 00 00 00       	mov    $0x10,%eax
 2a4:	cd 40                	int    $0x40
 2a6:	c3                   	ret

000002a7 <close>:
SYSCALL(close)
 2a7:	b8 15 00 00 00       	mov    $0x15,%eax
 2ac:	cd 40                	int    $0x40
 2ae:	c3                   	ret

000002af <kill>:
SYSCALL(kill)
 2af:	b8 06 00 00 00       	mov    $0x6,%eax
 2b4:	cd 40                	int    $0x40
 2b6:	c3                   	ret

000002b7 <exec>:
SYSCALL(exec)
 2b7:	b8 07 00 00 00       	mov    $0x7,%eax
 2bc:	cd 40                	int    $0x40
 2be:	c3                   	ret

000002bf <open>:
SYSCALL(open)
 2bf:	b8 0f 00 00 00       	mov    $0xf,%eax
 2c4:	cd 40                	int    $0x40
 2c6:	c3                   	ret

000002c7 <mknod>:
SYSCALL(mknod)
 2c7:	b8 11 00 00 00       	mov    $0x11,%eax
 2cc:	cd 40                	int    $0x40
 2ce:	c3                   	ret

000002cf <unlink>:
SYSCALL(unlink)
 2cf:	b8 12 00 00 00       	mov    $0x12,%eax
 2d4:	cd 40                	int    $0x40
 2d6:	c3                   	ret

000002d7 <fstat>:
SYSCALL(fstat)
 2d7:	b8 08 00 00 00       	mov    $0x8,%eax
 2dc:	cd 40                	int    $0x40
 2de:	c3                   	ret

000002df <link>:
SYSCALL(link)
 2df:	b8 13 00 00 00       	mov    $0x13,%eax
 2e4:	cd 40                	int    $0x40
 2e6:	c3                   	ret

000002e7 <mkdir>:
SYSCALL(mkdir)
 2e7:	b8 14 00 00 00       	mov    $0x14,%eax
 2ec:	cd 40                	int    $0x40
 2ee:	c3                   	ret

000002ef <chdir>:
SYSCALL(chdir)
 2ef:	b8 09 00 00 00       	mov    $0x9,%eax
 2f4:	cd 40                	int    $0x40
 2f6:	c3                   	ret

000002f7 <dup>:
SYSCALL(dup)
 2f7:	b8 0a 00 00 00       	mov    $0xa,%eax
 2fc:	cd 40                	int    $0x40
 2fe:	c3                   	ret

000002ff <getpid>:
SYSCALL(getpid)
 2ff:	b8 0b 00 00 00       	mov    $0xb,%eax
 304:	cd 40                	int    $0x40
 306:	c3                   	ret

00000307 <sbrk>:
SYSCALL(sbrk)
 307:	b8 0c 00 00 00       	mov    $0xc,%eax
 30c:	cd 40                	int    $0x40
 30e:	c3                   	ret

0000030f <sleep>:
SYSCALL(sleep)
 30f:	b8 0d 00 00 00       	mov    $0xd,%eax
 314:	cd 40                	int    $0x40
 316:	c3                   	ret

00000317 <uptime>:
SYSCALL(uptime)
 317:	b8 0e 00 00 00       	mov    $0xe,%eax
 31c:	cd 40                	int    $0x40
 31e:	c3                   	ret

0000031f <exit2>:
SYSCALL(exit2)
 31f:	b8 16 00 00 00       	mov    $0x16,%eax
 324:	cd 40                	int    $0x40
 326:	c3                   	ret

00000327 <wait2>:
SYSCALL(wait2)
 327:	b8 17 00 00 00       	mov    $0x17,%eax
 32c:	cd 40                	int    $0x40
 32e:	c3                   	ret

0000032f <uthread_init>:
SYSCALL(uthread_init)
 32f:	b8 18 00 00 00       	mov    $0x18,%eax
 334:	cd 40                	int    $0x40
 336:	c3                   	ret

00000337 <uthread_reset>:
 337:	b8 19 00 00 00       	mov    $0x19,%eax
 33c:	cd 40                	int    $0x40
 33e:	c3                   	ret

0000033f <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 33f:	55                   	push   %ebp
 340:	89 e5                	mov    %esp,%ebp
 342:	83 ec 18             	sub    $0x18,%esp
 345:	8b 45 0c             	mov    0xc(%ebp),%eax
 348:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 34b:	83 ec 04             	sub    $0x4,%esp
 34e:	6a 01                	push   $0x1
 350:	8d 45 f4             	lea    -0xc(%ebp),%eax
 353:	50                   	push   %eax
 354:	ff 75 08             	push   0x8(%ebp)
 357:	e8 43 ff ff ff       	call   29f <write>
 35c:	83 c4 10             	add    $0x10,%esp
}
 35f:	90                   	nop
 360:	c9                   	leave
 361:	c3                   	ret

00000362 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 362:	55                   	push   %ebp
 363:	89 e5                	mov    %esp,%ebp
 365:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 368:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 36f:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 373:	74 17                	je     38c <printint+0x2a>
 375:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 379:	79 11                	jns    38c <printint+0x2a>
    neg = 1;
 37b:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 382:	8b 45 0c             	mov    0xc(%ebp),%eax
 385:	f7 d8                	neg    %eax
 387:	89 45 ec             	mov    %eax,-0x14(%ebp)
 38a:	eb 06                	jmp    392 <printint+0x30>
  } else {
    x = xx;
 38c:	8b 45 0c             	mov    0xc(%ebp),%eax
 38f:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 392:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 399:	8b 4d 10             	mov    0x10(%ebp),%ecx
 39c:	8b 45 ec             	mov    -0x14(%ebp),%eax
 39f:	ba 00 00 00 00       	mov    $0x0,%edx
 3a4:	f7 f1                	div    %ecx
 3a6:	89 d1                	mov    %edx,%ecx
 3a8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3ab:	8d 50 01             	lea    0x1(%eax),%edx
 3ae:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3b1:	0f b6 91 24 0a 00 00 	movzbl 0xa24(%ecx),%edx
 3b8:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 3bc:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3bf:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3c2:	ba 00 00 00 00       	mov    $0x0,%edx
 3c7:	f7 f1                	div    %ecx
 3c9:	89 45 ec             	mov    %eax,-0x14(%ebp)
 3cc:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 3d0:	75 c7                	jne    399 <printint+0x37>
  if(neg)
 3d2:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 3d6:	74 2d                	je     405 <printint+0xa3>
    buf[i++] = '-';
 3d8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3db:	8d 50 01             	lea    0x1(%eax),%edx
 3de:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3e1:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 3e6:	eb 1d                	jmp    405 <printint+0xa3>
    putc(fd, buf[i]);
 3e8:	8d 55 dc             	lea    -0x24(%ebp),%edx
 3eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3ee:	01 d0                	add    %edx,%eax
 3f0:	0f b6 00             	movzbl (%eax),%eax
 3f3:	0f be c0             	movsbl %al,%eax
 3f6:	83 ec 08             	sub    $0x8,%esp
 3f9:	50                   	push   %eax
 3fa:	ff 75 08             	push   0x8(%ebp)
 3fd:	e8 3d ff ff ff       	call   33f <putc>
 402:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 405:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 409:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 40d:	79 d9                	jns    3e8 <printint+0x86>
}
 40f:	90                   	nop
 410:	90                   	nop
 411:	c9                   	leave
 412:	c3                   	ret

00000413 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 413:	55                   	push   %ebp
 414:	89 e5                	mov    %esp,%ebp
 416:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 419:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 420:	8d 45 0c             	lea    0xc(%ebp),%eax
 423:	83 c0 04             	add    $0x4,%eax
 426:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 429:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 430:	e9 59 01 00 00       	jmp    58e <printf+0x17b>
    c = fmt[i] & 0xff;
 435:	8b 55 0c             	mov    0xc(%ebp),%edx
 438:	8b 45 f0             	mov    -0x10(%ebp),%eax
 43b:	01 d0                	add    %edx,%eax
 43d:	0f b6 00             	movzbl (%eax),%eax
 440:	0f be c0             	movsbl %al,%eax
 443:	25 ff 00 00 00       	and    $0xff,%eax
 448:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 44b:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 44f:	75 2c                	jne    47d <printf+0x6a>
      if(c == '%'){
 451:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 455:	75 0c                	jne    463 <printf+0x50>
        state = '%';
 457:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 45e:	e9 27 01 00 00       	jmp    58a <printf+0x177>
      } else {
        putc(fd, c);
 463:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 466:	0f be c0             	movsbl %al,%eax
 469:	83 ec 08             	sub    $0x8,%esp
 46c:	50                   	push   %eax
 46d:	ff 75 08             	push   0x8(%ebp)
 470:	e8 ca fe ff ff       	call   33f <putc>
 475:	83 c4 10             	add    $0x10,%esp
 478:	e9 0d 01 00 00       	jmp    58a <printf+0x177>
      }
    } else if(state == '%'){
 47d:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 481:	0f 85 03 01 00 00    	jne    58a <printf+0x177>
      if(c == 'd'){
 487:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 48b:	75 1e                	jne    4ab <printf+0x98>
        printint(fd, *ap, 10, 1);
 48d:	8b 45 e8             	mov    -0x18(%ebp),%eax
 490:	8b 00                	mov    (%eax),%eax
 492:	6a 01                	push   $0x1
 494:	6a 0a                	push   $0xa
 496:	50                   	push   %eax
 497:	ff 75 08             	push   0x8(%ebp)
 49a:	e8 c3 fe ff ff       	call   362 <printint>
 49f:	83 c4 10             	add    $0x10,%esp
        ap++;
 4a2:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4a6:	e9 d8 00 00 00       	jmp    583 <printf+0x170>
      } else if(c == 'x' || c == 'p'){
 4ab:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 4af:	74 06                	je     4b7 <printf+0xa4>
 4b1:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 4b5:	75 1e                	jne    4d5 <printf+0xc2>
        printint(fd, *ap, 16, 0);
 4b7:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4ba:	8b 00                	mov    (%eax),%eax
 4bc:	6a 00                	push   $0x0
 4be:	6a 10                	push   $0x10
 4c0:	50                   	push   %eax
 4c1:	ff 75 08             	push   0x8(%ebp)
 4c4:	e8 99 fe ff ff       	call   362 <printint>
 4c9:	83 c4 10             	add    $0x10,%esp
        ap++;
 4cc:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4d0:	e9 ae 00 00 00       	jmp    583 <printf+0x170>
      } else if(c == 's'){
 4d5:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 4d9:	75 43                	jne    51e <printf+0x10b>
        s = (char*)*ap;
 4db:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4de:	8b 00                	mov    (%eax),%eax
 4e0:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 4e3:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 4e7:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 4eb:	75 25                	jne    512 <printf+0xff>
          s = "(null)";
 4ed:	c7 45 f4 d8 07 00 00 	movl   $0x7d8,-0xc(%ebp)
        while(*s != 0){
 4f4:	eb 1c                	jmp    512 <printf+0xff>
          putc(fd, *s);
 4f6:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4f9:	0f b6 00             	movzbl (%eax),%eax
 4fc:	0f be c0             	movsbl %al,%eax
 4ff:	83 ec 08             	sub    $0x8,%esp
 502:	50                   	push   %eax
 503:	ff 75 08             	push   0x8(%ebp)
 506:	e8 34 fe ff ff       	call   33f <putc>
 50b:	83 c4 10             	add    $0x10,%esp
          s++;
 50e:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 512:	8b 45 f4             	mov    -0xc(%ebp),%eax
 515:	0f b6 00             	movzbl (%eax),%eax
 518:	84 c0                	test   %al,%al
 51a:	75 da                	jne    4f6 <printf+0xe3>
 51c:	eb 65                	jmp    583 <printf+0x170>
        }
      } else if(c == 'c'){
 51e:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 522:	75 1d                	jne    541 <printf+0x12e>
        putc(fd, *ap);
 524:	8b 45 e8             	mov    -0x18(%ebp),%eax
 527:	8b 00                	mov    (%eax),%eax
 529:	0f be c0             	movsbl %al,%eax
 52c:	83 ec 08             	sub    $0x8,%esp
 52f:	50                   	push   %eax
 530:	ff 75 08             	push   0x8(%ebp)
 533:	e8 07 fe ff ff       	call   33f <putc>
 538:	83 c4 10             	add    $0x10,%esp
        ap++;
 53b:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 53f:	eb 42                	jmp    583 <printf+0x170>
      } else if(c == '%'){
 541:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 545:	75 17                	jne    55e <printf+0x14b>
        putc(fd, c);
 547:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 54a:	0f be c0             	movsbl %al,%eax
 54d:	83 ec 08             	sub    $0x8,%esp
 550:	50                   	push   %eax
 551:	ff 75 08             	push   0x8(%ebp)
 554:	e8 e6 fd ff ff       	call   33f <putc>
 559:	83 c4 10             	add    $0x10,%esp
 55c:	eb 25                	jmp    583 <printf+0x170>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 55e:	83 ec 08             	sub    $0x8,%esp
 561:	6a 25                	push   $0x25
 563:	ff 75 08             	push   0x8(%ebp)
 566:	e8 d4 fd ff ff       	call   33f <putc>
 56b:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 56e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 571:	0f be c0             	movsbl %al,%eax
 574:	83 ec 08             	sub    $0x8,%esp
 577:	50                   	push   %eax
 578:	ff 75 08             	push   0x8(%ebp)
 57b:	e8 bf fd ff ff       	call   33f <putc>
 580:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 583:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 58a:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 58e:	8b 55 0c             	mov    0xc(%ebp),%edx
 591:	8b 45 f0             	mov    -0x10(%ebp),%eax
 594:	01 d0                	add    %edx,%eax
 596:	0f b6 00             	movzbl (%eax),%eax
 599:	84 c0                	test   %al,%al
 59b:	0f 85 94 fe ff ff    	jne    435 <printf+0x22>
    }
  }
}
 5a1:	90                   	nop
 5a2:	90                   	nop
 5a3:	c9                   	leave
 5a4:	c3                   	ret

000005a5 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 5a5:	55                   	push   %ebp
 5a6:	89 e5                	mov    %esp,%ebp
 5a8:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 5ab:	8b 45 08             	mov    0x8(%ebp),%eax
 5ae:	83 e8 08             	sub    $0x8,%eax
 5b1:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5b4:	a1 40 0a 00 00       	mov    0xa40,%eax
 5b9:	89 45 fc             	mov    %eax,-0x4(%ebp)
 5bc:	eb 24                	jmp    5e2 <free+0x3d>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 5be:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5c1:	8b 00                	mov    (%eax),%eax
 5c3:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5c6:	72 12                	jb     5da <free+0x35>
 5c8:	8b 45 f8             	mov    -0x8(%ebp),%eax
 5cb:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5ce:	72 24                	jb     5f4 <free+0x4f>
 5d0:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5d3:	8b 00                	mov    (%eax),%eax
 5d5:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 5d8:	72 1a                	jb     5f4 <free+0x4f>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5da:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5dd:	8b 00                	mov    (%eax),%eax
 5df:	89 45 fc             	mov    %eax,-0x4(%ebp)
 5e2:	8b 45 f8             	mov    -0x8(%ebp),%eax
 5e5:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5e8:	73 d4                	jae    5be <free+0x19>
 5ea:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5ed:	8b 00                	mov    (%eax),%eax
 5ef:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 5f2:	73 ca                	jae    5be <free+0x19>
      break;
  if(bp + bp->s.size == p->s.ptr){
 5f4:	8b 45 f8             	mov    -0x8(%ebp),%eax
 5f7:	8b 40 04             	mov    0x4(%eax),%eax
 5fa:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 601:	8b 45 f8             	mov    -0x8(%ebp),%eax
 604:	01 c2                	add    %eax,%edx
 606:	8b 45 fc             	mov    -0x4(%ebp),%eax
 609:	8b 00                	mov    (%eax),%eax
 60b:	39 c2                	cmp    %eax,%edx
 60d:	75 24                	jne    633 <free+0x8e>
    bp->s.size += p->s.ptr->s.size;
 60f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 612:	8b 50 04             	mov    0x4(%eax),%edx
 615:	8b 45 fc             	mov    -0x4(%ebp),%eax
 618:	8b 00                	mov    (%eax),%eax
 61a:	8b 40 04             	mov    0x4(%eax),%eax
 61d:	01 c2                	add    %eax,%edx
 61f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 622:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 625:	8b 45 fc             	mov    -0x4(%ebp),%eax
 628:	8b 00                	mov    (%eax),%eax
 62a:	8b 10                	mov    (%eax),%edx
 62c:	8b 45 f8             	mov    -0x8(%ebp),%eax
 62f:	89 10                	mov    %edx,(%eax)
 631:	eb 0a                	jmp    63d <free+0x98>
  } else
    bp->s.ptr = p->s.ptr;
 633:	8b 45 fc             	mov    -0x4(%ebp),%eax
 636:	8b 10                	mov    (%eax),%edx
 638:	8b 45 f8             	mov    -0x8(%ebp),%eax
 63b:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 63d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 640:	8b 40 04             	mov    0x4(%eax),%eax
 643:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 64a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 64d:	01 d0                	add    %edx,%eax
 64f:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 652:	75 20                	jne    674 <free+0xcf>
    p->s.size += bp->s.size;
 654:	8b 45 fc             	mov    -0x4(%ebp),%eax
 657:	8b 50 04             	mov    0x4(%eax),%edx
 65a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 65d:	8b 40 04             	mov    0x4(%eax),%eax
 660:	01 c2                	add    %eax,%edx
 662:	8b 45 fc             	mov    -0x4(%ebp),%eax
 665:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 668:	8b 45 f8             	mov    -0x8(%ebp),%eax
 66b:	8b 10                	mov    (%eax),%edx
 66d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 670:	89 10                	mov    %edx,(%eax)
 672:	eb 08                	jmp    67c <free+0xd7>
  } else
    p->s.ptr = bp;
 674:	8b 45 fc             	mov    -0x4(%ebp),%eax
 677:	8b 55 f8             	mov    -0x8(%ebp),%edx
 67a:	89 10                	mov    %edx,(%eax)
  freep = p;
 67c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 67f:	a3 40 0a 00 00       	mov    %eax,0xa40
}
 684:	90                   	nop
 685:	c9                   	leave
 686:	c3                   	ret

00000687 <morecore>:

static Header*
morecore(uint nu)
{
 687:	55                   	push   %ebp
 688:	89 e5                	mov    %esp,%ebp
 68a:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 68d:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 694:	77 07                	ja     69d <morecore+0x16>
    nu = 4096;
 696:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 69d:	8b 45 08             	mov    0x8(%ebp),%eax
 6a0:	c1 e0 03             	shl    $0x3,%eax
 6a3:	83 ec 0c             	sub    $0xc,%esp
 6a6:	50                   	push   %eax
 6a7:	e8 5b fc ff ff       	call   307 <sbrk>
 6ac:	83 c4 10             	add    $0x10,%esp
 6af:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 6b2:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 6b6:	75 07                	jne    6bf <morecore+0x38>
    return 0;
 6b8:	b8 00 00 00 00       	mov    $0x0,%eax
 6bd:	eb 26                	jmp    6e5 <morecore+0x5e>
  hp = (Header*)p;
 6bf:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6c2:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 6c5:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6c8:	8b 55 08             	mov    0x8(%ebp),%edx
 6cb:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 6ce:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6d1:	83 c0 08             	add    $0x8,%eax
 6d4:	83 ec 0c             	sub    $0xc,%esp
 6d7:	50                   	push   %eax
 6d8:	e8 c8 fe ff ff       	call   5a5 <free>
 6dd:	83 c4 10             	add    $0x10,%esp
  return freep;
 6e0:	a1 40 0a 00 00       	mov    0xa40,%eax
}
 6e5:	c9                   	leave
 6e6:	c3                   	ret

000006e7 <malloc>:

void*
malloc(uint nbytes)
{
 6e7:	55                   	push   %ebp
 6e8:	89 e5                	mov    %esp,%ebp
 6ea:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 6ed:	8b 45 08             	mov    0x8(%ebp),%eax
 6f0:	83 c0 07             	add    $0x7,%eax
 6f3:	c1 e8 03             	shr    $0x3,%eax
 6f6:	83 c0 01             	add    $0x1,%eax
 6f9:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 6fc:	a1 40 0a 00 00       	mov    0xa40,%eax
 701:	89 45 f0             	mov    %eax,-0x10(%ebp)
 704:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 708:	75 23                	jne    72d <malloc+0x46>
    base.s.ptr = freep = prevp = &base;
 70a:	c7 45 f0 38 0a 00 00 	movl   $0xa38,-0x10(%ebp)
 711:	8b 45 f0             	mov    -0x10(%ebp),%eax
 714:	a3 40 0a 00 00       	mov    %eax,0xa40
 719:	a1 40 0a 00 00       	mov    0xa40,%eax
 71e:	a3 38 0a 00 00       	mov    %eax,0xa38
    base.s.size = 0;
 723:	c7 05 3c 0a 00 00 00 	movl   $0x0,0xa3c
 72a:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 72d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 730:	8b 00                	mov    (%eax),%eax
 732:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 735:	8b 45 f4             	mov    -0xc(%ebp),%eax
 738:	8b 40 04             	mov    0x4(%eax),%eax
 73b:	3b 45 ec             	cmp    -0x14(%ebp),%eax
 73e:	72 4d                	jb     78d <malloc+0xa6>
      if(p->s.size == nunits)
 740:	8b 45 f4             	mov    -0xc(%ebp),%eax
 743:	8b 40 04             	mov    0x4(%eax),%eax
 746:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 749:	75 0c                	jne    757 <malloc+0x70>
        prevp->s.ptr = p->s.ptr;
 74b:	8b 45 f4             	mov    -0xc(%ebp),%eax
 74e:	8b 10                	mov    (%eax),%edx
 750:	8b 45 f0             	mov    -0x10(%ebp),%eax
 753:	89 10                	mov    %edx,(%eax)
 755:	eb 26                	jmp    77d <malloc+0x96>
      else {
        p->s.size -= nunits;
 757:	8b 45 f4             	mov    -0xc(%ebp),%eax
 75a:	8b 40 04             	mov    0x4(%eax),%eax
 75d:	2b 45 ec             	sub    -0x14(%ebp),%eax
 760:	89 c2                	mov    %eax,%edx
 762:	8b 45 f4             	mov    -0xc(%ebp),%eax
 765:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 768:	8b 45 f4             	mov    -0xc(%ebp),%eax
 76b:	8b 40 04             	mov    0x4(%eax),%eax
 76e:	c1 e0 03             	shl    $0x3,%eax
 771:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 774:	8b 45 f4             	mov    -0xc(%ebp),%eax
 777:	8b 55 ec             	mov    -0x14(%ebp),%edx
 77a:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 77d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 780:	a3 40 0a 00 00       	mov    %eax,0xa40
      return (void*)(p + 1);
 785:	8b 45 f4             	mov    -0xc(%ebp),%eax
 788:	83 c0 08             	add    $0x8,%eax
 78b:	eb 3b                	jmp    7c8 <malloc+0xe1>
    }
    if(p == freep)
 78d:	a1 40 0a 00 00       	mov    0xa40,%eax
 792:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 795:	75 1e                	jne    7b5 <malloc+0xce>
      if((p = morecore(nunits)) == 0)
 797:	83 ec 0c             	sub    $0xc,%esp
 79a:	ff 75 ec             	push   -0x14(%ebp)
 79d:	e8 e5 fe ff ff       	call   687 <morecore>
 7a2:	83 c4 10             	add    $0x10,%esp
 7a5:	89 45 f4             	mov    %eax,-0xc(%ebp)
 7a8:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 7ac:	75 07                	jne    7b5 <malloc+0xce>
        return 0;
 7ae:	b8 00 00 00 00       	mov    $0x0,%eax
 7b3:	eb 13                	jmp    7c8 <malloc+0xe1>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 7b5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7b8:	89 45 f0             	mov    %eax,-0x10(%ebp)
 7bb:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7be:	8b 00                	mov    (%eax),%eax
 7c0:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 7c3:	e9 6d ff ff ff       	jmp    735 <malloc+0x4e>
  }
}
 7c8:	c9                   	leave
 7c9:	c3                   	ret
