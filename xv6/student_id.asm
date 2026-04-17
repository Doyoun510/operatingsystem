
_student_id:     file format elf32-i386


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
   e:	83 ec 14             	sub    $0x14,%esp
	int id=202101343; // Your student id.
  11:	c7 45 f4 5f d2 0b 0c 	movl   $0xc0bd25f,-0xc(%ebp)
	printf(1,"My ID is %d\n", id);
  18:	83 ec 04             	sub    $0x4,%esp
  1b:	ff 75 f4             	push   -0xc(%ebp)
  1e:	68 d4 07 00 00       	push   $0x7d4
  23:	6a 01                	push   $0x1
  25:	e8 f3 03 00 00       	call   41d <printf>
  2a:	83 c4 10             	add    $0x10,%esp
	exit();
  2d:	e8 57 02 00 00       	call   289 <exit>

00000032 <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
  32:	55                   	push   %ebp
  33:	89 e5                	mov    %esp,%ebp
  35:	57                   	push   %edi
  36:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
  37:	8b 4d 08             	mov    0x8(%ebp),%ecx
  3a:	8b 55 10             	mov    0x10(%ebp),%edx
  3d:	8b 45 0c             	mov    0xc(%ebp),%eax
  40:	89 cb                	mov    %ecx,%ebx
  42:	89 df                	mov    %ebx,%edi
  44:	89 d1                	mov    %edx,%ecx
  46:	fc                   	cld
  47:	f3 aa                	rep stos %al,%es:(%edi)
  49:	89 ca                	mov    %ecx,%edx
  4b:	89 fb                	mov    %edi,%ebx
  4d:	89 5d 08             	mov    %ebx,0x8(%ebp)
  50:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
  53:	90                   	nop
  54:	5b                   	pop    %ebx
  55:	5f                   	pop    %edi
  56:	5d                   	pop    %ebp
  57:	c3                   	ret

00000058 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
  58:	55                   	push   %ebp
  59:	89 e5                	mov    %esp,%ebp
  5b:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
  5e:	8b 45 08             	mov    0x8(%ebp),%eax
  61:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
  64:	90                   	nop
  65:	8b 55 0c             	mov    0xc(%ebp),%edx
  68:	8d 42 01             	lea    0x1(%edx),%eax
  6b:	89 45 0c             	mov    %eax,0xc(%ebp)
  6e:	8b 45 08             	mov    0x8(%ebp),%eax
  71:	8d 48 01             	lea    0x1(%eax),%ecx
  74:	89 4d 08             	mov    %ecx,0x8(%ebp)
  77:	0f b6 12             	movzbl (%edx),%edx
  7a:	88 10                	mov    %dl,(%eax)
  7c:	0f b6 00             	movzbl (%eax),%eax
  7f:	84 c0                	test   %al,%al
  81:	75 e2                	jne    65 <strcpy+0xd>
    ;
  return os;
  83:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
  86:	c9                   	leave
  87:	c3                   	ret

00000088 <strcmp>:

int
strcmp(const char *p, const char *q)
{
  88:	55                   	push   %ebp
  89:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
  8b:	eb 08                	jmp    95 <strcmp+0xd>
    p++, q++;
  8d:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  91:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
  95:	8b 45 08             	mov    0x8(%ebp),%eax
  98:	0f b6 00             	movzbl (%eax),%eax
  9b:	84 c0                	test   %al,%al
  9d:	74 10                	je     af <strcmp+0x27>
  9f:	8b 45 08             	mov    0x8(%ebp),%eax
  a2:	0f b6 10             	movzbl (%eax),%edx
  a5:	8b 45 0c             	mov    0xc(%ebp),%eax
  a8:	0f b6 00             	movzbl (%eax),%eax
  ab:	38 c2                	cmp    %al,%dl
  ad:	74 de                	je     8d <strcmp+0x5>
  return (uchar)*p - (uchar)*q;
  af:	8b 45 08             	mov    0x8(%ebp),%eax
  b2:	0f b6 00             	movzbl (%eax),%eax
  b5:	0f b6 d0             	movzbl %al,%edx
  b8:	8b 45 0c             	mov    0xc(%ebp),%eax
  bb:	0f b6 00             	movzbl (%eax),%eax
  be:	0f b6 c0             	movzbl %al,%eax
  c1:	29 c2                	sub    %eax,%edx
  c3:	89 d0                	mov    %edx,%eax
}
  c5:	5d                   	pop    %ebp
  c6:	c3                   	ret

000000c7 <strlen>:

uint
strlen(char *s)
{
  c7:	55                   	push   %ebp
  c8:	89 e5                	mov    %esp,%ebp
  ca:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
  cd:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  d4:	eb 04                	jmp    da <strlen+0x13>
  d6:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  da:	8b 55 fc             	mov    -0x4(%ebp),%edx
  dd:	8b 45 08             	mov    0x8(%ebp),%eax
  e0:	01 d0                	add    %edx,%eax
  e2:	0f b6 00             	movzbl (%eax),%eax
  e5:	84 c0                	test   %al,%al
  e7:	75 ed                	jne    d6 <strlen+0xf>
    ;
  return n;
  e9:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
  ec:	c9                   	leave
  ed:	c3                   	ret

000000ee <memset>:

void*
memset(void *dst, int c, uint n)
{
  ee:	55                   	push   %ebp
  ef:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
  f1:	8b 45 10             	mov    0x10(%ebp),%eax
  f4:	50                   	push   %eax
  f5:	ff 75 0c             	push   0xc(%ebp)
  f8:	ff 75 08             	push   0x8(%ebp)
  fb:	e8 32 ff ff ff       	call   32 <stosb>
 100:	83 c4 0c             	add    $0xc,%esp
  return dst;
 103:	8b 45 08             	mov    0x8(%ebp),%eax
}
 106:	c9                   	leave
 107:	c3                   	ret

00000108 <strchr>:

char*
strchr(const char *s, char c)
{
 108:	55                   	push   %ebp
 109:	89 e5                	mov    %esp,%ebp
 10b:	83 ec 04             	sub    $0x4,%esp
 10e:	8b 45 0c             	mov    0xc(%ebp),%eax
 111:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 114:	eb 14                	jmp    12a <strchr+0x22>
    if(*s == c)
 116:	8b 45 08             	mov    0x8(%ebp),%eax
 119:	0f b6 00             	movzbl (%eax),%eax
 11c:	38 45 fc             	cmp    %al,-0x4(%ebp)
 11f:	75 05                	jne    126 <strchr+0x1e>
      return (char*)s;
 121:	8b 45 08             	mov    0x8(%ebp),%eax
 124:	eb 13                	jmp    139 <strchr+0x31>
  for(; *s; s++)
 126:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 12a:	8b 45 08             	mov    0x8(%ebp),%eax
 12d:	0f b6 00             	movzbl (%eax),%eax
 130:	84 c0                	test   %al,%al
 132:	75 e2                	jne    116 <strchr+0xe>
  return 0;
 134:	b8 00 00 00 00       	mov    $0x0,%eax
}
 139:	c9                   	leave
 13a:	c3                   	ret

0000013b <gets>:

char*
gets(char *buf, int max)
{
 13b:	55                   	push   %ebp
 13c:	89 e5                	mov    %esp,%ebp
 13e:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 141:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 148:	eb 42                	jmp    18c <gets+0x51>
    cc = read(0, &c, 1);
 14a:	83 ec 04             	sub    $0x4,%esp
 14d:	6a 01                	push   $0x1
 14f:	8d 45 ef             	lea    -0x11(%ebp),%eax
 152:	50                   	push   %eax
 153:	6a 00                	push   $0x0
 155:	e8 47 01 00 00       	call   2a1 <read>
 15a:	83 c4 10             	add    $0x10,%esp
 15d:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 160:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 164:	7e 33                	jle    199 <gets+0x5e>
      break;
    buf[i++] = c;
 166:	8b 45 f4             	mov    -0xc(%ebp),%eax
 169:	8d 50 01             	lea    0x1(%eax),%edx
 16c:	89 55 f4             	mov    %edx,-0xc(%ebp)
 16f:	89 c2                	mov    %eax,%edx
 171:	8b 45 08             	mov    0x8(%ebp),%eax
 174:	01 c2                	add    %eax,%edx
 176:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 17a:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 17c:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 180:	3c 0a                	cmp    $0xa,%al
 182:	74 16                	je     19a <gets+0x5f>
 184:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 188:	3c 0d                	cmp    $0xd,%al
 18a:	74 0e                	je     19a <gets+0x5f>
  for(i=0; i+1 < max; ){
 18c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 18f:	83 c0 01             	add    $0x1,%eax
 192:	39 45 0c             	cmp    %eax,0xc(%ebp)
 195:	7f b3                	jg     14a <gets+0xf>
 197:	eb 01                	jmp    19a <gets+0x5f>
      break;
 199:	90                   	nop
      break;
  }
  buf[i] = '\0';
 19a:	8b 55 f4             	mov    -0xc(%ebp),%edx
 19d:	8b 45 08             	mov    0x8(%ebp),%eax
 1a0:	01 d0                	add    %edx,%eax
 1a2:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 1a5:	8b 45 08             	mov    0x8(%ebp),%eax
}
 1a8:	c9                   	leave
 1a9:	c3                   	ret

000001aa <stat>:

int
stat(char *n, struct stat *st)
{
 1aa:	55                   	push   %ebp
 1ab:	89 e5                	mov    %esp,%ebp
 1ad:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 1b0:	83 ec 08             	sub    $0x8,%esp
 1b3:	6a 00                	push   $0x0
 1b5:	ff 75 08             	push   0x8(%ebp)
 1b8:	e8 0c 01 00 00       	call   2c9 <open>
 1bd:	83 c4 10             	add    $0x10,%esp
 1c0:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 1c3:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 1c7:	79 07                	jns    1d0 <stat+0x26>
    return -1;
 1c9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 1ce:	eb 25                	jmp    1f5 <stat+0x4b>
  r = fstat(fd, st);
 1d0:	83 ec 08             	sub    $0x8,%esp
 1d3:	ff 75 0c             	push   0xc(%ebp)
 1d6:	ff 75 f4             	push   -0xc(%ebp)
 1d9:	e8 03 01 00 00       	call   2e1 <fstat>
 1de:	83 c4 10             	add    $0x10,%esp
 1e1:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 1e4:	83 ec 0c             	sub    $0xc,%esp
 1e7:	ff 75 f4             	push   -0xc(%ebp)
 1ea:	e8 c2 00 00 00       	call   2b1 <close>
 1ef:	83 c4 10             	add    $0x10,%esp
  return r;
 1f2:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 1f5:	c9                   	leave
 1f6:	c3                   	ret

000001f7 <atoi>:

int
atoi(const char *s)
{
 1f7:	55                   	push   %ebp
 1f8:	89 e5                	mov    %esp,%ebp
 1fa:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 1fd:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 204:	eb 25                	jmp    22b <atoi+0x34>
    n = n*10 + *s++ - '0';
 206:	8b 55 fc             	mov    -0x4(%ebp),%edx
 209:	89 d0                	mov    %edx,%eax
 20b:	c1 e0 02             	shl    $0x2,%eax
 20e:	01 d0                	add    %edx,%eax
 210:	01 c0                	add    %eax,%eax
 212:	89 c1                	mov    %eax,%ecx
 214:	8b 45 08             	mov    0x8(%ebp),%eax
 217:	8d 50 01             	lea    0x1(%eax),%edx
 21a:	89 55 08             	mov    %edx,0x8(%ebp)
 21d:	0f b6 00             	movzbl (%eax),%eax
 220:	0f be c0             	movsbl %al,%eax
 223:	01 c8                	add    %ecx,%eax
 225:	83 e8 30             	sub    $0x30,%eax
 228:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 22b:	8b 45 08             	mov    0x8(%ebp),%eax
 22e:	0f b6 00             	movzbl (%eax),%eax
 231:	3c 2f                	cmp    $0x2f,%al
 233:	7e 0a                	jle    23f <atoi+0x48>
 235:	8b 45 08             	mov    0x8(%ebp),%eax
 238:	0f b6 00             	movzbl (%eax),%eax
 23b:	3c 39                	cmp    $0x39,%al
 23d:	7e c7                	jle    206 <atoi+0xf>
  return n;
 23f:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 242:	c9                   	leave
 243:	c3                   	ret

00000244 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 244:	55                   	push   %ebp
 245:	89 e5                	mov    %esp,%ebp
 247:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;

  dst = vdst;
 24a:	8b 45 08             	mov    0x8(%ebp),%eax
 24d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 250:	8b 45 0c             	mov    0xc(%ebp),%eax
 253:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 256:	eb 17                	jmp    26f <memmove+0x2b>
    *dst++ = *src++;
 258:	8b 55 f8             	mov    -0x8(%ebp),%edx
 25b:	8d 42 01             	lea    0x1(%edx),%eax
 25e:	89 45 f8             	mov    %eax,-0x8(%ebp)
 261:	8b 45 fc             	mov    -0x4(%ebp),%eax
 264:	8d 48 01             	lea    0x1(%eax),%ecx
 267:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 26a:	0f b6 12             	movzbl (%edx),%edx
 26d:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 26f:	8b 45 10             	mov    0x10(%ebp),%eax
 272:	8d 50 ff             	lea    -0x1(%eax),%edx
 275:	89 55 10             	mov    %edx,0x10(%ebp)
 278:	85 c0                	test   %eax,%eax
 27a:	7f dc                	jg     258 <memmove+0x14>
  return vdst;
 27c:	8b 45 08             	mov    0x8(%ebp),%eax
}
 27f:	c9                   	leave
 280:	c3                   	ret

00000281 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 281:	b8 01 00 00 00       	mov    $0x1,%eax
 286:	cd 40                	int    $0x40
 288:	c3                   	ret

00000289 <exit>:
SYSCALL(exit)
 289:	b8 02 00 00 00       	mov    $0x2,%eax
 28e:	cd 40                	int    $0x40
 290:	c3                   	ret

00000291 <wait>:
SYSCALL(wait)
 291:	b8 03 00 00 00       	mov    $0x3,%eax
 296:	cd 40                	int    $0x40
 298:	c3                   	ret

00000299 <pipe>:
SYSCALL(pipe)
 299:	b8 04 00 00 00       	mov    $0x4,%eax
 29e:	cd 40                	int    $0x40
 2a0:	c3                   	ret

000002a1 <read>:
SYSCALL(read)
 2a1:	b8 05 00 00 00       	mov    $0x5,%eax
 2a6:	cd 40                	int    $0x40
 2a8:	c3                   	ret

000002a9 <write>:
SYSCALL(write)
 2a9:	b8 10 00 00 00       	mov    $0x10,%eax
 2ae:	cd 40                	int    $0x40
 2b0:	c3                   	ret

000002b1 <close>:
SYSCALL(close)
 2b1:	b8 15 00 00 00       	mov    $0x15,%eax
 2b6:	cd 40                	int    $0x40
 2b8:	c3                   	ret

000002b9 <kill>:
SYSCALL(kill)
 2b9:	b8 06 00 00 00       	mov    $0x6,%eax
 2be:	cd 40                	int    $0x40
 2c0:	c3                   	ret

000002c1 <exec>:
SYSCALL(exec)
 2c1:	b8 07 00 00 00       	mov    $0x7,%eax
 2c6:	cd 40                	int    $0x40
 2c8:	c3                   	ret

000002c9 <open>:
SYSCALL(open)
 2c9:	b8 0f 00 00 00       	mov    $0xf,%eax
 2ce:	cd 40                	int    $0x40
 2d0:	c3                   	ret

000002d1 <mknod>:
SYSCALL(mknod)
 2d1:	b8 11 00 00 00       	mov    $0x11,%eax
 2d6:	cd 40                	int    $0x40
 2d8:	c3                   	ret

000002d9 <unlink>:
SYSCALL(unlink)
 2d9:	b8 12 00 00 00       	mov    $0x12,%eax
 2de:	cd 40                	int    $0x40
 2e0:	c3                   	ret

000002e1 <fstat>:
SYSCALL(fstat)
 2e1:	b8 08 00 00 00       	mov    $0x8,%eax
 2e6:	cd 40                	int    $0x40
 2e8:	c3                   	ret

000002e9 <link>:
SYSCALL(link)
 2e9:	b8 13 00 00 00       	mov    $0x13,%eax
 2ee:	cd 40                	int    $0x40
 2f0:	c3                   	ret

000002f1 <mkdir>:
SYSCALL(mkdir)
 2f1:	b8 14 00 00 00       	mov    $0x14,%eax
 2f6:	cd 40                	int    $0x40
 2f8:	c3                   	ret

000002f9 <chdir>:
SYSCALL(chdir)
 2f9:	b8 09 00 00 00       	mov    $0x9,%eax
 2fe:	cd 40                	int    $0x40
 300:	c3                   	ret

00000301 <dup>:
SYSCALL(dup)
 301:	b8 0a 00 00 00       	mov    $0xa,%eax
 306:	cd 40                	int    $0x40
 308:	c3                   	ret

00000309 <getpid>:
SYSCALL(getpid)
 309:	b8 0b 00 00 00       	mov    $0xb,%eax
 30e:	cd 40                	int    $0x40
 310:	c3                   	ret

00000311 <sbrk>:
SYSCALL(sbrk)
 311:	b8 0c 00 00 00       	mov    $0xc,%eax
 316:	cd 40                	int    $0x40
 318:	c3                   	ret

00000319 <sleep>:
SYSCALL(sleep)
 319:	b8 0d 00 00 00       	mov    $0xd,%eax
 31e:	cd 40                	int    $0x40
 320:	c3                   	ret

00000321 <uptime>:
SYSCALL(uptime)
 321:	b8 0e 00 00 00       	mov    $0xe,%eax
 326:	cd 40                	int    $0x40
 328:	c3                   	ret

00000329 <exit2>:
SYSCALL(exit2)
 329:	b8 16 00 00 00       	mov    $0x16,%eax
 32e:	cd 40                	int    $0x40
 330:	c3                   	ret

00000331 <wait2>:
SYSCALL(wait2)
 331:	b8 17 00 00 00       	mov    $0x17,%eax
 336:	cd 40                	int    $0x40
 338:	c3                   	ret

00000339 <uthread_init>:
SYSCALL(uthread_init)
 339:	b8 18 00 00 00       	mov    $0x18,%eax
 33e:	cd 40                	int    $0x40
 340:	c3                   	ret

00000341 <uthread_reset>:
 341:	b8 19 00 00 00       	mov    $0x19,%eax
 346:	cd 40                	int    $0x40
 348:	c3                   	ret

00000349 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 349:	55                   	push   %ebp
 34a:	89 e5                	mov    %esp,%ebp
 34c:	83 ec 18             	sub    $0x18,%esp
 34f:	8b 45 0c             	mov    0xc(%ebp),%eax
 352:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 355:	83 ec 04             	sub    $0x4,%esp
 358:	6a 01                	push   $0x1
 35a:	8d 45 f4             	lea    -0xc(%ebp),%eax
 35d:	50                   	push   %eax
 35e:	ff 75 08             	push   0x8(%ebp)
 361:	e8 43 ff ff ff       	call   2a9 <write>
 366:	83 c4 10             	add    $0x10,%esp
}
 369:	90                   	nop
 36a:	c9                   	leave
 36b:	c3                   	ret

0000036c <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 36c:	55                   	push   %ebp
 36d:	89 e5                	mov    %esp,%ebp
 36f:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 372:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 379:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 37d:	74 17                	je     396 <printint+0x2a>
 37f:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 383:	79 11                	jns    396 <printint+0x2a>
    neg = 1;
 385:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 38c:	8b 45 0c             	mov    0xc(%ebp),%eax
 38f:	f7 d8                	neg    %eax
 391:	89 45 ec             	mov    %eax,-0x14(%ebp)
 394:	eb 06                	jmp    39c <printint+0x30>
  } else {
    x = xx;
 396:	8b 45 0c             	mov    0xc(%ebp),%eax
 399:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 39c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 3a3:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3a6:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3a9:	ba 00 00 00 00       	mov    $0x0,%edx
 3ae:	f7 f1                	div    %ecx
 3b0:	89 d1                	mov    %edx,%ecx
 3b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3b5:	8d 50 01             	lea    0x1(%eax),%edx
 3b8:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3bb:	0f b6 91 2c 0a 00 00 	movzbl 0xa2c(%ecx),%edx
 3c2:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 3c6:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3c9:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3cc:	ba 00 00 00 00       	mov    $0x0,%edx
 3d1:	f7 f1                	div    %ecx
 3d3:	89 45 ec             	mov    %eax,-0x14(%ebp)
 3d6:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 3da:	75 c7                	jne    3a3 <printint+0x37>
  if(neg)
 3dc:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 3e0:	74 2d                	je     40f <printint+0xa3>
    buf[i++] = '-';
 3e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3e5:	8d 50 01             	lea    0x1(%eax),%edx
 3e8:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3eb:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 3f0:	eb 1d                	jmp    40f <printint+0xa3>
    putc(fd, buf[i]);
 3f2:	8d 55 dc             	lea    -0x24(%ebp),%edx
 3f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3f8:	01 d0                	add    %edx,%eax
 3fa:	0f b6 00             	movzbl (%eax),%eax
 3fd:	0f be c0             	movsbl %al,%eax
 400:	83 ec 08             	sub    $0x8,%esp
 403:	50                   	push   %eax
 404:	ff 75 08             	push   0x8(%ebp)
 407:	e8 3d ff ff ff       	call   349 <putc>
 40c:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 40f:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 413:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 417:	79 d9                	jns    3f2 <printint+0x86>
}
 419:	90                   	nop
 41a:	90                   	nop
 41b:	c9                   	leave
 41c:	c3                   	ret

0000041d <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 41d:	55                   	push   %ebp
 41e:	89 e5                	mov    %esp,%ebp
 420:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 423:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 42a:	8d 45 0c             	lea    0xc(%ebp),%eax
 42d:	83 c0 04             	add    $0x4,%eax
 430:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 433:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 43a:	e9 59 01 00 00       	jmp    598 <printf+0x17b>
    c = fmt[i] & 0xff;
 43f:	8b 55 0c             	mov    0xc(%ebp),%edx
 442:	8b 45 f0             	mov    -0x10(%ebp),%eax
 445:	01 d0                	add    %edx,%eax
 447:	0f b6 00             	movzbl (%eax),%eax
 44a:	0f be c0             	movsbl %al,%eax
 44d:	25 ff 00 00 00       	and    $0xff,%eax
 452:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 455:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 459:	75 2c                	jne    487 <printf+0x6a>
      if(c == '%'){
 45b:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 45f:	75 0c                	jne    46d <printf+0x50>
        state = '%';
 461:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 468:	e9 27 01 00 00       	jmp    594 <printf+0x177>
      } else {
        putc(fd, c);
 46d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 470:	0f be c0             	movsbl %al,%eax
 473:	83 ec 08             	sub    $0x8,%esp
 476:	50                   	push   %eax
 477:	ff 75 08             	push   0x8(%ebp)
 47a:	e8 ca fe ff ff       	call   349 <putc>
 47f:	83 c4 10             	add    $0x10,%esp
 482:	e9 0d 01 00 00       	jmp    594 <printf+0x177>
      }
    } else if(state == '%'){
 487:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 48b:	0f 85 03 01 00 00    	jne    594 <printf+0x177>
      if(c == 'd'){
 491:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 495:	75 1e                	jne    4b5 <printf+0x98>
        printint(fd, *ap, 10, 1);
 497:	8b 45 e8             	mov    -0x18(%ebp),%eax
 49a:	8b 00                	mov    (%eax),%eax
 49c:	6a 01                	push   $0x1
 49e:	6a 0a                	push   $0xa
 4a0:	50                   	push   %eax
 4a1:	ff 75 08             	push   0x8(%ebp)
 4a4:	e8 c3 fe ff ff       	call   36c <printint>
 4a9:	83 c4 10             	add    $0x10,%esp
        ap++;
 4ac:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4b0:	e9 d8 00 00 00       	jmp    58d <printf+0x170>
      } else if(c == 'x' || c == 'p'){
 4b5:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 4b9:	74 06                	je     4c1 <printf+0xa4>
 4bb:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 4bf:	75 1e                	jne    4df <printf+0xc2>
        printint(fd, *ap, 16, 0);
 4c1:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4c4:	8b 00                	mov    (%eax),%eax
 4c6:	6a 00                	push   $0x0
 4c8:	6a 10                	push   $0x10
 4ca:	50                   	push   %eax
 4cb:	ff 75 08             	push   0x8(%ebp)
 4ce:	e8 99 fe ff ff       	call   36c <printint>
 4d3:	83 c4 10             	add    $0x10,%esp
        ap++;
 4d6:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4da:	e9 ae 00 00 00       	jmp    58d <printf+0x170>
      } else if(c == 's'){
 4df:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 4e3:	75 43                	jne    528 <printf+0x10b>
        s = (char*)*ap;
 4e5:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4e8:	8b 00                	mov    (%eax),%eax
 4ea:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 4ed:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 4f1:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 4f5:	75 25                	jne    51c <printf+0xff>
          s = "(null)";
 4f7:	c7 45 f4 e1 07 00 00 	movl   $0x7e1,-0xc(%ebp)
        while(*s != 0){
 4fe:	eb 1c                	jmp    51c <printf+0xff>
          putc(fd, *s);
 500:	8b 45 f4             	mov    -0xc(%ebp),%eax
 503:	0f b6 00             	movzbl (%eax),%eax
 506:	0f be c0             	movsbl %al,%eax
 509:	83 ec 08             	sub    $0x8,%esp
 50c:	50                   	push   %eax
 50d:	ff 75 08             	push   0x8(%ebp)
 510:	e8 34 fe ff ff       	call   349 <putc>
 515:	83 c4 10             	add    $0x10,%esp
          s++;
 518:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 51c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 51f:	0f b6 00             	movzbl (%eax),%eax
 522:	84 c0                	test   %al,%al
 524:	75 da                	jne    500 <printf+0xe3>
 526:	eb 65                	jmp    58d <printf+0x170>
        }
      } else if(c == 'c'){
 528:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 52c:	75 1d                	jne    54b <printf+0x12e>
        putc(fd, *ap);
 52e:	8b 45 e8             	mov    -0x18(%ebp),%eax
 531:	8b 00                	mov    (%eax),%eax
 533:	0f be c0             	movsbl %al,%eax
 536:	83 ec 08             	sub    $0x8,%esp
 539:	50                   	push   %eax
 53a:	ff 75 08             	push   0x8(%ebp)
 53d:	e8 07 fe ff ff       	call   349 <putc>
 542:	83 c4 10             	add    $0x10,%esp
        ap++;
 545:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 549:	eb 42                	jmp    58d <printf+0x170>
      } else if(c == '%'){
 54b:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 54f:	75 17                	jne    568 <printf+0x14b>
        putc(fd, c);
 551:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 554:	0f be c0             	movsbl %al,%eax
 557:	83 ec 08             	sub    $0x8,%esp
 55a:	50                   	push   %eax
 55b:	ff 75 08             	push   0x8(%ebp)
 55e:	e8 e6 fd ff ff       	call   349 <putc>
 563:	83 c4 10             	add    $0x10,%esp
 566:	eb 25                	jmp    58d <printf+0x170>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 568:	83 ec 08             	sub    $0x8,%esp
 56b:	6a 25                	push   $0x25
 56d:	ff 75 08             	push   0x8(%ebp)
 570:	e8 d4 fd ff ff       	call   349 <putc>
 575:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 578:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 57b:	0f be c0             	movsbl %al,%eax
 57e:	83 ec 08             	sub    $0x8,%esp
 581:	50                   	push   %eax
 582:	ff 75 08             	push   0x8(%ebp)
 585:	e8 bf fd ff ff       	call   349 <putc>
 58a:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 58d:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 594:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 598:	8b 55 0c             	mov    0xc(%ebp),%edx
 59b:	8b 45 f0             	mov    -0x10(%ebp),%eax
 59e:	01 d0                	add    %edx,%eax
 5a0:	0f b6 00             	movzbl (%eax),%eax
 5a3:	84 c0                	test   %al,%al
 5a5:	0f 85 94 fe ff ff    	jne    43f <printf+0x22>
    }
  }
}
 5ab:	90                   	nop
 5ac:	90                   	nop
 5ad:	c9                   	leave
 5ae:	c3                   	ret

000005af <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 5af:	55                   	push   %ebp
 5b0:	89 e5                	mov    %esp,%ebp
 5b2:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 5b5:	8b 45 08             	mov    0x8(%ebp),%eax
 5b8:	83 e8 08             	sub    $0x8,%eax
 5bb:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5be:	a1 48 0a 00 00       	mov    0xa48,%eax
 5c3:	89 45 fc             	mov    %eax,-0x4(%ebp)
 5c6:	eb 24                	jmp    5ec <free+0x3d>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 5c8:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5cb:	8b 00                	mov    (%eax),%eax
 5cd:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5d0:	72 12                	jb     5e4 <free+0x35>
 5d2:	8b 45 f8             	mov    -0x8(%ebp),%eax
 5d5:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5d8:	72 24                	jb     5fe <free+0x4f>
 5da:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5dd:	8b 00                	mov    (%eax),%eax
 5df:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 5e2:	72 1a                	jb     5fe <free+0x4f>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5e4:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5e7:	8b 00                	mov    (%eax),%eax
 5e9:	89 45 fc             	mov    %eax,-0x4(%ebp)
 5ec:	8b 45 f8             	mov    -0x8(%ebp),%eax
 5ef:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5f2:	73 d4                	jae    5c8 <free+0x19>
 5f4:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5f7:	8b 00                	mov    (%eax),%eax
 5f9:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 5fc:	73 ca                	jae    5c8 <free+0x19>
      break;
  if(bp + bp->s.size == p->s.ptr){
 5fe:	8b 45 f8             	mov    -0x8(%ebp),%eax
 601:	8b 40 04             	mov    0x4(%eax),%eax
 604:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 60b:	8b 45 f8             	mov    -0x8(%ebp),%eax
 60e:	01 c2                	add    %eax,%edx
 610:	8b 45 fc             	mov    -0x4(%ebp),%eax
 613:	8b 00                	mov    (%eax),%eax
 615:	39 c2                	cmp    %eax,%edx
 617:	75 24                	jne    63d <free+0x8e>
    bp->s.size += p->s.ptr->s.size;
 619:	8b 45 f8             	mov    -0x8(%ebp),%eax
 61c:	8b 50 04             	mov    0x4(%eax),%edx
 61f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 622:	8b 00                	mov    (%eax),%eax
 624:	8b 40 04             	mov    0x4(%eax),%eax
 627:	01 c2                	add    %eax,%edx
 629:	8b 45 f8             	mov    -0x8(%ebp),%eax
 62c:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 62f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 632:	8b 00                	mov    (%eax),%eax
 634:	8b 10                	mov    (%eax),%edx
 636:	8b 45 f8             	mov    -0x8(%ebp),%eax
 639:	89 10                	mov    %edx,(%eax)
 63b:	eb 0a                	jmp    647 <free+0x98>
  } else
    bp->s.ptr = p->s.ptr;
 63d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 640:	8b 10                	mov    (%eax),%edx
 642:	8b 45 f8             	mov    -0x8(%ebp),%eax
 645:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 647:	8b 45 fc             	mov    -0x4(%ebp),%eax
 64a:	8b 40 04             	mov    0x4(%eax),%eax
 64d:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 654:	8b 45 fc             	mov    -0x4(%ebp),%eax
 657:	01 d0                	add    %edx,%eax
 659:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 65c:	75 20                	jne    67e <free+0xcf>
    p->s.size += bp->s.size;
 65e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 661:	8b 50 04             	mov    0x4(%eax),%edx
 664:	8b 45 f8             	mov    -0x8(%ebp),%eax
 667:	8b 40 04             	mov    0x4(%eax),%eax
 66a:	01 c2                	add    %eax,%edx
 66c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 66f:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 672:	8b 45 f8             	mov    -0x8(%ebp),%eax
 675:	8b 10                	mov    (%eax),%edx
 677:	8b 45 fc             	mov    -0x4(%ebp),%eax
 67a:	89 10                	mov    %edx,(%eax)
 67c:	eb 08                	jmp    686 <free+0xd7>
  } else
    p->s.ptr = bp;
 67e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 681:	8b 55 f8             	mov    -0x8(%ebp),%edx
 684:	89 10                	mov    %edx,(%eax)
  freep = p;
 686:	8b 45 fc             	mov    -0x4(%ebp),%eax
 689:	a3 48 0a 00 00       	mov    %eax,0xa48
}
 68e:	90                   	nop
 68f:	c9                   	leave
 690:	c3                   	ret

00000691 <morecore>:

static Header*
morecore(uint nu)
{
 691:	55                   	push   %ebp
 692:	89 e5                	mov    %esp,%ebp
 694:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 697:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 69e:	77 07                	ja     6a7 <morecore+0x16>
    nu = 4096;
 6a0:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 6a7:	8b 45 08             	mov    0x8(%ebp),%eax
 6aa:	c1 e0 03             	shl    $0x3,%eax
 6ad:	83 ec 0c             	sub    $0xc,%esp
 6b0:	50                   	push   %eax
 6b1:	e8 5b fc ff ff       	call   311 <sbrk>
 6b6:	83 c4 10             	add    $0x10,%esp
 6b9:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 6bc:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 6c0:	75 07                	jne    6c9 <morecore+0x38>
    return 0;
 6c2:	b8 00 00 00 00       	mov    $0x0,%eax
 6c7:	eb 26                	jmp    6ef <morecore+0x5e>
  hp = (Header*)p;
 6c9:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6cc:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 6cf:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6d2:	8b 55 08             	mov    0x8(%ebp),%edx
 6d5:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 6d8:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6db:	83 c0 08             	add    $0x8,%eax
 6de:	83 ec 0c             	sub    $0xc,%esp
 6e1:	50                   	push   %eax
 6e2:	e8 c8 fe ff ff       	call   5af <free>
 6e7:	83 c4 10             	add    $0x10,%esp
  return freep;
 6ea:	a1 48 0a 00 00       	mov    0xa48,%eax
}
 6ef:	c9                   	leave
 6f0:	c3                   	ret

000006f1 <malloc>:

void*
malloc(uint nbytes)
{
 6f1:	55                   	push   %ebp
 6f2:	89 e5                	mov    %esp,%ebp
 6f4:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 6f7:	8b 45 08             	mov    0x8(%ebp),%eax
 6fa:	83 c0 07             	add    $0x7,%eax
 6fd:	c1 e8 03             	shr    $0x3,%eax
 700:	83 c0 01             	add    $0x1,%eax
 703:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 706:	a1 48 0a 00 00       	mov    0xa48,%eax
 70b:	89 45 f0             	mov    %eax,-0x10(%ebp)
 70e:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 712:	75 23                	jne    737 <malloc+0x46>
    base.s.ptr = freep = prevp = &base;
 714:	c7 45 f0 40 0a 00 00 	movl   $0xa40,-0x10(%ebp)
 71b:	8b 45 f0             	mov    -0x10(%ebp),%eax
 71e:	a3 48 0a 00 00       	mov    %eax,0xa48
 723:	a1 48 0a 00 00       	mov    0xa48,%eax
 728:	a3 40 0a 00 00       	mov    %eax,0xa40
    base.s.size = 0;
 72d:	c7 05 44 0a 00 00 00 	movl   $0x0,0xa44
 734:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 737:	8b 45 f0             	mov    -0x10(%ebp),%eax
 73a:	8b 00                	mov    (%eax),%eax
 73c:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 73f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 742:	8b 40 04             	mov    0x4(%eax),%eax
 745:	3b 45 ec             	cmp    -0x14(%ebp),%eax
 748:	72 4d                	jb     797 <malloc+0xa6>
      if(p->s.size == nunits)
 74a:	8b 45 f4             	mov    -0xc(%ebp),%eax
 74d:	8b 40 04             	mov    0x4(%eax),%eax
 750:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 753:	75 0c                	jne    761 <malloc+0x70>
        prevp->s.ptr = p->s.ptr;
 755:	8b 45 f4             	mov    -0xc(%ebp),%eax
 758:	8b 10                	mov    (%eax),%edx
 75a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 75d:	89 10                	mov    %edx,(%eax)
 75f:	eb 26                	jmp    787 <malloc+0x96>
      else {
        p->s.size -= nunits;
 761:	8b 45 f4             	mov    -0xc(%ebp),%eax
 764:	8b 40 04             	mov    0x4(%eax),%eax
 767:	2b 45 ec             	sub    -0x14(%ebp),%eax
 76a:	89 c2                	mov    %eax,%edx
 76c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 76f:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 772:	8b 45 f4             	mov    -0xc(%ebp),%eax
 775:	8b 40 04             	mov    0x4(%eax),%eax
 778:	c1 e0 03             	shl    $0x3,%eax
 77b:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 77e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 781:	8b 55 ec             	mov    -0x14(%ebp),%edx
 784:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 787:	8b 45 f0             	mov    -0x10(%ebp),%eax
 78a:	a3 48 0a 00 00       	mov    %eax,0xa48
      return (void*)(p + 1);
 78f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 792:	83 c0 08             	add    $0x8,%eax
 795:	eb 3b                	jmp    7d2 <malloc+0xe1>
    }
    if(p == freep)
 797:	a1 48 0a 00 00       	mov    0xa48,%eax
 79c:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 79f:	75 1e                	jne    7bf <malloc+0xce>
      if((p = morecore(nunits)) == 0)
 7a1:	83 ec 0c             	sub    $0xc,%esp
 7a4:	ff 75 ec             	push   -0x14(%ebp)
 7a7:	e8 e5 fe ff ff       	call   691 <morecore>
 7ac:	83 c4 10             	add    $0x10,%esp
 7af:	89 45 f4             	mov    %eax,-0xc(%ebp)
 7b2:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 7b6:	75 07                	jne    7bf <malloc+0xce>
        return 0;
 7b8:	b8 00 00 00 00       	mov    $0x0,%eax
 7bd:	eb 13                	jmp    7d2 <malloc+0xe1>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 7bf:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7c2:	89 45 f0             	mov    %eax,-0x10(%ebp)
 7c5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7c8:	8b 00                	mov    (%eax),%eax
 7ca:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 7cd:	e9 6d ff ff ff       	jmp    73f <malloc+0x4e>
  }
}
 7d2:	c9                   	leave
 7d3:	c3                   	ret
