
_test_wait:     file format elf32-i386


Disassembly of section .text:

00000000 <main>:
#include "types.h"
#include "stat.h"
#include "user.h"

int main(int argc, char *argv[])
{
   0:	8d 4c 24 04          	lea    0x4(%esp),%ecx
   4:	83 e4 f0             	and    $0xfffffff0,%esp
   7:	ff 71 fc             	push   -0x4(%ecx)
   a:	55                   	push   %ebp
   b:	89 e5                	mov    %esp,%ebp
   d:	51                   	push   %ecx
   e:	83 ec 24             	sub    $0x24,%esp
    int pid, child_pid;
    char *message;
    int n, status, exit_code;

    pid = fork();
  11:	e8 38 03 00 00       	call   34e <fork>
  16:	89 45 e8             	mov    %eax,-0x18(%ebp)
    switch(pid) {
  19:	83 7d e8 ff          	cmpl   $0xffffffff,-0x18(%ebp)
  1d:	74 08                	je     27 <main+0x27>
  1f:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  23:	74 21                	je     46 <main+0x46>
  25:	eb 36                	jmp    5d <main+0x5d>
        case -1:
            printf(2, "fork failed\n");
  27:	83 ec 08             	sub    $0x8,%esp
  2a:	68 a1 08 00 00       	push   $0x8a1
  2f:	6a 02                	push   $0x2
  31:	e8 b4 04 00 00       	call   4ea <printf>
  36:	83 c4 10             	add    $0x10,%esp
            exit2(0);
  39:	83 ec 0c             	sub    $0xc,%esp
  3c:	6a 00                	push   $0x0
  3e:	e8 b3 03 00 00       	call   3f6 <exit2>
  43:	83 c4 10             	add    $0x10,%esp
        case 0:
            message = "This is the child";
  46:	c7 45 f4 ae 08 00 00 	movl   $0x8ae,-0xc(%ebp)
            n = 5;
  4d:	c7 45 f0 05 00 00 00 	movl   $0x5,-0x10(%ebp)
            exit_code = 37;
  54:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
            break;
  5b:	eb 16                	jmp    73 <main+0x73>
        default:
            message = "This is the parent";
  5d:	c7 45 f4 c0 08 00 00 	movl   $0x8c0,-0xc(%ebp)
            n = 3;
  64:	c7 45 f0 03 00 00 00 	movl   $0x3,-0x10(%ebp)
            exit_code = 0;
  6b:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
            break;
  72:	90                   	nop
    }

    for(; n > 0; n--) {
  73:	eb 26                	jmp    9b <main+0x9b>
        printf(1, "%s\n", message);
  75:	83 ec 04             	sub    $0x4,%esp
  78:	ff 75 f4             	push   -0xc(%ebp)
  7b:	68 d3 08 00 00       	push   $0x8d3
  80:	6a 01                	push   $0x1
  82:	e8 63 04 00 00       	call   4ea <printf>
  87:	83 c4 10             	add    $0x10,%esp
        sleep(1); // xv6에서는 sleep 단위가 tick이라서 1 대신 100을 줍니다.
  8a:	83 ec 0c             	sub    $0xc,%esp
  8d:	6a 01                	push   $0x1
  8f:	e8 52 03 00 00       	call   3e6 <sleep>
  94:	83 c4 10             	add    $0x10,%esp
    for(; n > 0; n--) {
  97:	83 6d f0 01          	subl   $0x1,-0x10(%ebp)
  9b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
  9f:	7f d4                	jg     75 <main+0x75>
    }

    if (pid != 0) {
  a1:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  a5:	74 3d                	je     e4 <main+0xe4>
        child_pid = wait2(&status);
  a7:	83 ec 0c             	sub    $0xc,%esp
  aa:	8d 45 e0             	lea    -0x20(%ebp),%eax
  ad:	50                   	push   %eax
  ae:	e8 4b 03 00 00       	call   3fe <wait2>
  b3:	83 c4 10             	add    $0x10,%esp
  b6:	89 45 e4             	mov    %eax,-0x1c(%ebp)
        printf(1, "Child has finished: PID = %d\n", child_pid);
  b9:	83 ec 04             	sub    $0x4,%esp
  bc:	ff 75 e4             	push   -0x1c(%ebp)
  bf:	68 d7 08 00 00       	push   $0x8d7
  c4:	6a 01                	push   $0x1
  c6:	e8 1f 04 00 00       	call   4ea <printf>
  cb:	83 c4 10             	add    $0x10,%esp
        printf(1, "Child exited with code %d\n", status);
  ce:	8b 45 e0             	mov    -0x20(%ebp),%eax
  d1:	83 ec 04             	sub    $0x4,%esp
  d4:	50                   	push   %eax
  d5:	68 f5 08 00 00       	push   $0x8f5
  da:	6a 01                	push   $0x1
  dc:	e8 09 04 00 00       	call   4ea <printf>
  e1:	83 c4 10             	add    $0x10,%esp
    }
    
    exit2(exit_code);
  e4:	83 ec 0c             	sub    $0xc,%esp
  e7:	ff 75 ec             	push   -0x14(%ebp)
  ea:	e8 07 03 00 00       	call   3f6 <exit2>
  ef:	83 c4 10             	add    $0x10,%esp
  f2:	b8 00 00 00 00       	mov    $0x0,%eax
}
  f7:	8b 4d fc             	mov    -0x4(%ebp),%ecx
  fa:	c9                   	leave
  fb:	8d 61 fc             	lea    -0x4(%ecx),%esp
  fe:	c3                   	ret

000000ff <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
  ff:	55                   	push   %ebp
 100:	89 e5                	mov    %esp,%ebp
 102:	57                   	push   %edi
 103:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 104:	8b 4d 08             	mov    0x8(%ebp),%ecx
 107:	8b 55 10             	mov    0x10(%ebp),%edx
 10a:	8b 45 0c             	mov    0xc(%ebp),%eax
 10d:	89 cb                	mov    %ecx,%ebx
 10f:	89 df                	mov    %ebx,%edi
 111:	89 d1                	mov    %edx,%ecx
 113:	fc                   	cld
 114:	f3 aa                	rep stos %al,%es:(%edi)
 116:	89 ca                	mov    %ecx,%edx
 118:	89 fb                	mov    %edi,%ebx
 11a:	89 5d 08             	mov    %ebx,0x8(%ebp)
 11d:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 120:	90                   	nop
 121:	5b                   	pop    %ebx
 122:	5f                   	pop    %edi
 123:	5d                   	pop    %ebp
 124:	c3                   	ret

00000125 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 125:	55                   	push   %ebp
 126:	89 e5                	mov    %esp,%ebp
 128:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 12b:	8b 45 08             	mov    0x8(%ebp),%eax
 12e:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 131:	90                   	nop
 132:	8b 55 0c             	mov    0xc(%ebp),%edx
 135:	8d 42 01             	lea    0x1(%edx),%eax
 138:	89 45 0c             	mov    %eax,0xc(%ebp)
 13b:	8b 45 08             	mov    0x8(%ebp),%eax
 13e:	8d 48 01             	lea    0x1(%eax),%ecx
 141:	89 4d 08             	mov    %ecx,0x8(%ebp)
 144:	0f b6 12             	movzbl (%edx),%edx
 147:	88 10                	mov    %dl,(%eax)
 149:	0f b6 00             	movzbl (%eax),%eax
 14c:	84 c0                	test   %al,%al
 14e:	75 e2                	jne    132 <strcpy+0xd>
    ;
  return os;
 150:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 153:	c9                   	leave
 154:	c3                   	ret

00000155 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 155:	55                   	push   %ebp
 156:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 158:	eb 08                	jmp    162 <strcmp+0xd>
    p++, q++;
 15a:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 15e:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 162:	8b 45 08             	mov    0x8(%ebp),%eax
 165:	0f b6 00             	movzbl (%eax),%eax
 168:	84 c0                	test   %al,%al
 16a:	74 10                	je     17c <strcmp+0x27>
 16c:	8b 45 08             	mov    0x8(%ebp),%eax
 16f:	0f b6 10             	movzbl (%eax),%edx
 172:	8b 45 0c             	mov    0xc(%ebp),%eax
 175:	0f b6 00             	movzbl (%eax),%eax
 178:	38 c2                	cmp    %al,%dl
 17a:	74 de                	je     15a <strcmp+0x5>
  return (uchar)*p - (uchar)*q;
 17c:	8b 45 08             	mov    0x8(%ebp),%eax
 17f:	0f b6 00             	movzbl (%eax),%eax
 182:	0f b6 d0             	movzbl %al,%edx
 185:	8b 45 0c             	mov    0xc(%ebp),%eax
 188:	0f b6 00             	movzbl (%eax),%eax
 18b:	0f b6 c0             	movzbl %al,%eax
 18e:	29 c2                	sub    %eax,%edx
 190:	89 d0                	mov    %edx,%eax
}
 192:	5d                   	pop    %ebp
 193:	c3                   	ret

00000194 <strlen>:

uint
strlen(char *s)
{
 194:	55                   	push   %ebp
 195:	89 e5                	mov    %esp,%ebp
 197:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 19a:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 1a1:	eb 04                	jmp    1a7 <strlen+0x13>
 1a3:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 1a7:	8b 55 fc             	mov    -0x4(%ebp),%edx
 1aa:	8b 45 08             	mov    0x8(%ebp),%eax
 1ad:	01 d0                	add    %edx,%eax
 1af:	0f b6 00             	movzbl (%eax),%eax
 1b2:	84 c0                	test   %al,%al
 1b4:	75 ed                	jne    1a3 <strlen+0xf>
    ;
  return n;
 1b6:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 1b9:	c9                   	leave
 1ba:	c3                   	ret

000001bb <memset>:

void*
memset(void *dst, int c, uint n)
{
 1bb:	55                   	push   %ebp
 1bc:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 1be:	8b 45 10             	mov    0x10(%ebp),%eax
 1c1:	50                   	push   %eax
 1c2:	ff 75 0c             	push   0xc(%ebp)
 1c5:	ff 75 08             	push   0x8(%ebp)
 1c8:	e8 32 ff ff ff       	call   ff <stosb>
 1cd:	83 c4 0c             	add    $0xc,%esp
  return dst;
 1d0:	8b 45 08             	mov    0x8(%ebp),%eax
}
 1d3:	c9                   	leave
 1d4:	c3                   	ret

000001d5 <strchr>:

char*
strchr(const char *s, char c)
{
 1d5:	55                   	push   %ebp
 1d6:	89 e5                	mov    %esp,%ebp
 1d8:	83 ec 04             	sub    $0x4,%esp
 1db:	8b 45 0c             	mov    0xc(%ebp),%eax
 1de:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 1e1:	eb 14                	jmp    1f7 <strchr+0x22>
    if(*s == c)
 1e3:	8b 45 08             	mov    0x8(%ebp),%eax
 1e6:	0f b6 00             	movzbl (%eax),%eax
 1e9:	38 45 fc             	cmp    %al,-0x4(%ebp)
 1ec:	75 05                	jne    1f3 <strchr+0x1e>
      return (char*)s;
 1ee:	8b 45 08             	mov    0x8(%ebp),%eax
 1f1:	eb 13                	jmp    206 <strchr+0x31>
  for(; *s; s++)
 1f3:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 1f7:	8b 45 08             	mov    0x8(%ebp),%eax
 1fa:	0f b6 00             	movzbl (%eax),%eax
 1fd:	84 c0                	test   %al,%al
 1ff:	75 e2                	jne    1e3 <strchr+0xe>
  return 0;
 201:	b8 00 00 00 00       	mov    $0x0,%eax
}
 206:	c9                   	leave
 207:	c3                   	ret

00000208 <gets>:

char*
gets(char *buf, int max)
{
 208:	55                   	push   %ebp
 209:	89 e5                	mov    %esp,%ebp
 20b:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 20e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 215:	eb 42                	jmp    259 <gets+0x51>
    cc = read(0, &c, 1);
 217:	83 ec 04             	sub    $0x4,%esp
 21a:	6a 01                	push   $0x1
 21c:	8d 45 ef             	lea    -0x11(%ebp),%eax
 21f:	50                   	push   %eax
 220:	6a 00                	push   $0x0
 222:	e8 47 01 00 00       	call   36e <read>
 227:	83 c4 10             	add    $0x10,%esp
 22a:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 22d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 231:	7e 33                	jle    266 <gets+0x5e>
      break;
    buf[i++] = c;
 233:	8b 45 f4             	mov    -0xc(%ebp),%eax
 236:	8d 50 01             	lea    0x1(%eax),%edx
 239:	89 55 f4             	mov    %edx,-0xc(%ebp)
 23c:	89 c2                	mov    %eax,%edx
 23e:	8b 45 08             	mov    0x8(%ebp),%eax
 241:	01 c2                	add    %eax,%edx
 243:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 247:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 249:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 24d:	3c 0a                	cmp    $0xa,%al
 24f:	74 16                	je     267 <gets+0x5f>
 251:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 255:	3c 0d                	cmp    $0xd,%al
 257:	74 0e                	je     267 <gets+0x5f>
  for(i=0; i+1 < max; ){
 259:	8b 45 f4             	mov    -0xc(%ebp),%eax
 25c:	83 c0 01             	add    $0x1,%eax
 25f:	39 45 0c             	cmp    %eax,0xc(%ebp)
 262:	7f b3                	jg     217 <gets+0xf>
 264:	eb 01                	jmp    267 <gets+0x5f>
      break;
 266:	90                   	nop
      break;
  }
  buf[i] = '\0';
 267:	8b 55 f4             	mov    -0xc(%ebp),%edx
 26a:	8b 45 08             	mov    0x8(%ebp),%eax
 26d:	01 d0                	add    %edx,%eax
 26f:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 272:	8b 45 08             	mov    0x8(%ebp),%eax
}
 275:	c9                   	leave
 276:	c3                   	ret

00000277 <stat>:

int
stat(char *n, struct stat *st)
{
 277:	55                   	push   %ebp
 278:	89 e5                	mov    %esp,%ebp
 27a:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 27d:	83 ec 08             	sub    $0x8,%esp
 280:	6a 00                	push   $0x0
 282:	ff 75 08             	push   0x8(%ebp)
 285:	e8 0c 01 00 00       	call   396 <open>
 28a:	83 c4 10             	add    $0x10,%esp
 28d:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 290:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 294:	79 07                	jns    29d <stat+0x26>
    return -1;
 296:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 29b:	eb 25                	jmp    2c2 <stat+0x4b>
  r = fstat(fd, st);
 29d:	83 ec 08             	sub    $0x8,%esp
 2a0:	ff 75 0c             	push   0xc(%ebp)
 2a3:	ff 75 f4             	push   -0xc(%ebp)
 2a6:	e8 03 01 00 00       	call   3ae <fstat>
 2ab:	83 c4 10             	add    $0x10,%esp
 2ae:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 2b1:	83 ec 0c             	sub    $0xc,%esp
 2b4:	ff 75 f4             	push   -0xc(%ebp)
 2b7:	e8 c2 00 00 00       	call   37e <close>
 2bc:	83 c4 10             	add    $0x10,%esp
  return r;
 2bf:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 2c2:	c9                   	leave
 2c3:	c3                   	ret

000002c4 <atoi>:

int
atoi(const char *s)
{
 2c4:	55                   	push   %ebp
 2c5:	89 e5                	mov    %esp,%ebp
 2c7:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 2ca:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 2d1:	eb 25                	jmp    2f8 <atoi+0x34>
    n = n*10 + *s++ - '0';
 2d3:	8b 55 fc             	mov    -0x4(%ebp),%edx
 2d6:	89 d0                	mov    %edx,%eax
 2d8:	c1 e0 02             	shl    $0x2,%eax
 2db:	01 d0                	add    %edx,%eax
 2dd:	01 c0                	add    %eax,%eax
 2df:	89 c1                	mov    %eax,%ecx
 2e1:	8b 45 08             	mov    0x8(%ebp),%eax
 2e4:	8d 50 01             	lea    0x1(%eax),%edx
 2e7:	89 55 08             	mov    %edx,0x8(%ebp)
 2ea:	0f b6 00             	movzbl (%eax),%eax
 2ed:	0f be c0             	movsbl %al,%eax
 2f0:	01 c8                	add    %ecx,%eax
 2f2:	83 e8 30             	sub    $0x30,%eax
 2f5:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 2f8:	8b 45 08             	mov    0x8(%ebp),%eax
 2fb:	0f b6 00             	movzbl (%eax),%eax
 2fe:	3c 2f                	cmp    $0x2f,%al
 300:	7e 0a                	jle    30c <atoi+0x48>
 302:	8b 45 08             	mov    0x8(%ebp),%eax
 305:	0f b6 00             	movzbl (%eax),%eax
 308:	3c 39                	cmp    $0x39,%al
 30a:	7e c7                	jle    2d3 <atoi+0xf>
  return n;
 30c:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 30f:	c9                   	leave
 310:	c3                   	ret

00000311 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 311:	55                   	push   %ebp
 312:	89 e5                	mov    %esp,%ebp
 314:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;

  dst = vdst;
 317:	8b 45 08             	mov    0x8(%ebp),%eax
 31a:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 31d:	8b 45 0c             	mov    0xc(%ebp),%eax
 320:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 323:	eb 17                	jmp    33c <memmove+0x2b>
    *dst++ = *src++;
 325:	8b 55 f8             	mov    -0x8(%ebp),%edx
 328:	8d 42 01             	lea    0x1(%edx),%eax
 32b:	89 45 f8             	mov    %eax,-0x8(%ebp)
 32e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 331:	8d 48 01             	lea    0x1(%eax),%ecx
 334:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 337:	0f b6 12             	movzbl (%edx),%edx
 33a:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 33c:	8b 45 10             	mov    0x10(%ebp),%eax
 33f:	8d 50 ff             	lea    -0x1(%eax),%edx
 342:	89 55 10             	mov    %edx,0x10(%ebp)
 345:	85 c0                	test   %eax,%eax
 347:	7f dc                	jg     325 <memmove+0x14>
  return vdst;
 349:	8b 45 08             	mov    0x8(%ebp),%eax
}
 34c:	c9                   	leave
 34d:	c3                   	ret

0000034e <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 34e:	b8 01 00 00 00       	mov    $0x1,%eax
 353:	cd 40                	int    $0x40
 355:	c3                   	ret

00000356 <exit>:
SYSCALL(exit)
 356:	b8 02 00 00 00       	mov    $0x2,%eax
 35b:	cd 40                	int    $0x40
 35d:	c3                   	ret

0000035e <wait>:
SYSCALL(wait)
 35e:	b8 03 00 00 00       	mov    $0x3,%eax
 363:	cd 40                	int    $0x40
 365:	c3                   	ret

00000366 <pipe>:
SYSCALL(pipe)
 366:	b8 04 00 00 00       	mov    $0x4,%eax
 36b:	cd 40                	int    $0x40
 36d:	c3                   	ret

0000036e <read>:
SYSCALL(read)
 36e:	b8 05 00 00 00       	mov    $0x5,%eax
 373:	cd 40                	int    $0x40
 375:	c3                   	ret

00000376 <write>:
SYSCALL(write)
 376:	b8 10 00 00 00       	mov    $0x10,%eax
 37b:	cd 40                	int    $0x40
 37d:	c3                   	ret

0000037e <close>:
SYSCALL(close)
 37e:	b8 15 00 00 00       	mov    $0x15,%eax
 383:	cd 40                	int    $0x40
 385:	c3                   	ret

00000386 <kill>:
SYSCALL(kill)
 386:	b8 06 00 00 00       	mov    $0x6,%eax
 38b:	cd 40                	int    $0x40
 38d:	c3                   	ret

0000038e <exec>:
SYSCALL(exec)
 38e:	b8 07 00 00 00       	mov    $0x7,%eax
 393:	cd 40                	int    $0x40
 395:	c3                   	ret

00000396 <open>:
SYSCALL(open)
 396:	b8 0f 00 00 00       	mov    $0xf,%eax
 39b:	cd 40                	int    $0x40
 39d:	c3                   	ret

0000039e <mknod>:
SYSCALL(mknod)
 39e:	b8 11 00 00 00       	mov    $0x11,%eax
 3a3:	cd 40                	int    $0x40
 3a5:	c3                   	ret

000003a6 <unlink>:
SYSCALL(unlink)
 3a6:	b8 12 00 00 00       	mov    $0x12,%eax
 3ab:	cd 40                	int    $0x40
 3ad:	c3                   	ret

000003ae <fstat>:
SYSCALL(fstat)
 3ae:	b8 08 00 00 00       	mov    $0x8,%eax
 3b3:	cd 40                	int    $0x40
 3b5:	c3                   	ret

000003b6 <link>:
SYSCALL(link)
 3b6:	b8 13 00 00 00       	mov    $0x13,%eax
 3bb:	cd 40                	int    $0x40
 3bd:	c3                   	ret

000003be <mkdir>:
SYSCALL(mkdir)
 3be:	b8 14 00 00 00       	mov    $0x14,%eax
 3c3:	cd 40                	int    $0x40
 3c5:	c3                   	ret

000003c6 <chdir>:
SYSCALL(chdir)
 3c6:	b8 09 00 00 00       	mov    $0x9,%eax
 3cb:	cd 40                	int    $0x40
 3cd:	c3                   	ret

000003ce <dup>:
SYSCALL(dup)
 3ce:	b8 0a 00 00 00       	mov    $0xa,%eax
 3d3:	cd 40                	int    $0x40
 3d5:	c3                   	ret

000003d6 <getpid>:
SYSCALL(getpid)
 3d6:	b8 0b 00 00 00       	mov    $0xb,%eax
 3db:	cd 40                	int    $0x40
 3dd:	c3                   	ret

000003de <sbrk>:
SYSCALL(sbrk)
 3de:	b8 0c 00 00 00       	mov    $0xc,%eax
 3e3:	cd 40                	int    $0x40
 3e5:	c3                   	ret

000003e6 <sleep>:
SYSCALL(sleep)
 3e6:	b8 0d 00 00 00       	mov    $0xd,%eax
 3eb:	cd 40                	int    $0x40
 3ed:	c3                   	ret

000003ee <uptime>:
SYSCALL(uptime)
 3ee:	b8 0e 00 00 00       	mov    $0xe,%eax
 3f3:	cd 40                	int    $0x40
 3f5:	c3                   	ret

000003f6 <exit2>:
SYSCALL(exit2)
 3f6:	b8 16 00 00 00       	mov    $0x16,%eax
 3fb:	cd 40                	int    $0x40
 3fd:	c3                   	ret

000003fe <wait2>:
SYSCALL(wait2)
 3fe:	b8 17 00 00 00       	mov    $0x17,%eax
 403:	cd 40                	int    $0x40
 405:	c3                   	ret

00000406 <uthread_init>:
SYSCALL(uthread_init)
 406:	b8 18 00 00 00       	mov    $0x18,%eax
 40b:	cd 40                	int    $0x40
 40d:	c3                   	ret

0000040e <uthread_reset>:
 40e:	b8 19 00 00 00       	mov    $0x19,%eax
 413:	cd 40                	int    $0x40
 415:	c3                   	ret

00000416 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 416:	55                   	push   %ebp
 417:	89 e5                	mov    %esp,%ebp
 419:	83 ec 18             	sub    $0x18,%esp
 41c:	8b 45 0c             	mov    0xc(%ebp),%eax
 41f:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 422:	83 ec 04             	sub    $0x4,%esp
 425:	6a 01                	push   $0x1
 427:	8d 45 f4             	lea    -0xc(%ebp),%eax
 42a:	50                   	push   %eax
 42b:	ff 75 08             	push   0x8(%ebp)
 42e:	e8 43 ff ff ff       	call   376 <write>
 433:	83 c4 10             	add    $0x10,%esp
}
 436:	90                   	nop
 437:	c9                   	leave
 438:	c3                   	ret

00000439 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 439:	55                   	push   %ebp
 43a:	89 e5                	mov    %esp,%ebp
 43c:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 43f:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 446:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 44a:	74 17                	je     463 <printint+0x2a>
 44c:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 450:	79 11                	jns    463 <printint+0x2a>
    neg = 1;
 452:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 459:	8b 45 0c             	mov    0xc(%ebp),%eax
 45c:	f7 d8                	neg    %eax
 45e:	89 45 ec             	mov    %eax,-0x14(%ebp)
 461:	eb 06                	jmp    469 <printint+0x30>
  } else {
    x = xx;
 463:	8b 45 0c             	mov    0xc(%ebp),%eax
 466:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 469:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 470:	8b 4d 10             	mov    0x10(%ebp),%ecx
 473:	8b 45 ec             	mov    -0x14(%ebp),%eax
 476:	ba 00 00 00 00       	mov    $0x0,%edx
 47b:	f7 f1                	div    %ecx
 47d:	89 d1                	mov    %edx,%ecx
 47f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 482:	8d 50 01             	lea    0x1(%eax),%edx
 485:	89 55 f4             	mov    %edx,-0xc(%ebp)
 488:	0f b6 91 64 0b 00 00 	movzbl 0xb64(%ecx),%edx
 48f:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 493:	8b 4d 10             	mov    0x10(%ebp),%ecx
 496:	8b 45 ec             	mov    -0x14(%ebp),%eax
 499:	ba 00 00 00 00       	mov    $0x0,%edx
 49e:	f7 f1                	div    %ecx
 4a0:	89 45 ec             	mov    %eax,-0x14(%ebp)
 4a3:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 4a7:	75 c7                	jne    470 <printint+0x37>
  if(neg)
 4a9:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 4ad:	74 2d                	je     4dc <printint+0xa3>
    buf[i++] = '-';
 4af:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4b2:	8d 50 01             	lea    0x1(%eax),%edx
 4b5:	89 55 f4             	mov    %edx,-0xc(%ebp)
 4b8:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 4bd:	eb 1d                	jmp    4dc <printint+0xa3>
    putc(fd, buf[i]);
 4bf:	8d 55 dc             	lea    -0x24(%ebp),%edx
 4c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4c5:	01 d0                	add    %edx,%eax
 4c7:	0f b6 00             	movzbl (%eax),%eax
 4ca:	0f be c0             	movsbl %al,%eax
 4cd:	83 ec 08             	sub    $0x8,%esp
 4d0:	50                   	push   %eax
 4d1:	ff 75 08             	push   0x8(%ebp)
 4d4:	e8 3d ff ff ff       	call   416 <putc>
 4d9:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 4dc:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 4e0:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 4e4:	79 d9                	jns    4bf <printint+0x86>
}
 4e6:	90                   	nop
 4e7:	90                   	nop
 4e8:	c9                   	leave
 4e9:	c3                   	ret

000004ea <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 4ea:	55                   	push   %ebp
 4eb:	89 e5                	mov    %esp,%ebp
 4ed:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 4f0:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 4f7:	8d 45 0c             	lea    0xc(%ebp),%eax
 4fa:	83 c0 04             	add    $0x4,%eax
 4fd:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 500:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 507:	e9 59 01 00 00       	jmp    665 <printf+0x17b>
    c = fmt[i] & 0xff;
 50c:	8b 55 0c             	mov    0xc(%ebp),%edx
 50f:	8b 45 f0             	mov    -0x10(%ebp),%eax
 512:	01 d0                	add    %edx,%eax
 514:	0f b6 00             	movzbl (%eax),%eax
 517:	0f be c0             	movsbl %al,%eax
 51a:	25 ff 00 00 00       	and    $0xff,%eax
 51f:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 522:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 526:	75 2c                	jne    554 <printf+0x6a>
      if(c == '%'){
 528:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 52c:	75 0c                	jne    53a <printf+0x50>
        state = '%';
 52e:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 535:	e9 27 01 00 00       	jmp    661 <printf+0x177>
      } else {
        putc(fd, c);
 53a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 53d:	0f be c0             	movsbl %al,%eax
 540:	83 ec 08             	sub    $0x8,%esp
 543:	50                   	push   %eax
 544:	ff 75 08             	push   0x8(%ebp)
 547:	e8 ca fe ff ff       	call   416 <putc>
 54c:	83 c4 10             	add    $0x10,%esp
 54f:	e9 0d 01 00 00       	jmp    661 <printf+0x177>
      }
    } else if(state == '%'){
 554:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 558:	0f 85 03 01 00 00    	jne    661 <printf+0x177>
      if(c == 'd'){
 55e:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 562:	75 1e                	jne    582 <printf+0x98>
        printint(fd, *ap, 10, 1);
 564:	8b 45 e8             	mov    -0x18(%ebp),%eax
 567:	8b 00                	mov    (%eax),%eax
 569:	6a 01                	push   $0x1
 56b:	6a 0a                	push   $0xa
 56d:	50                   	push   %eax
 56e:	ff 75 08             	push   0x8(%ebp)
 571:	e8 c3 fe ff ff       	call   439 <printint>
 576:	83 c4 10             	add    $0x10,%esp
        ap++;
 579:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 57d:	e9 d8 00 00 00       	jmp    65a <printf+0x170>
      } else if(c == 'x' || c == 'p'){
 582:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 586:	74 06                	je     58e <printf+0xa4>
 588:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 58c:	75 1e                	jne    5ac <printf+0xc2>
        printint(fd, *ap, 16, 0);
 58e:	8b 45 e8             	mov    -0x18(%ebp),%eax
 591:	8b 00                	mov    (%eax),%eax
 593:	6a 00                	push   $0x0
 595:	6a 10                	push   $0x10
 597:	50                   	push   %eax
 598:	ff 75 08             	push   0x8(%ebp)
 59b:	e8 99 fe ff ff       	call   439 <printint>
 5a0:	83 c4 10             	add    $0x10,%esp
        ap++;
 5a3:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 5a7:	e9 ae 00 00 00       	jmp    65a <printf+0x170>
      } else if(c == 's'){
 5ac:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 5b0:	75 43                	jne    5f5 <printf+0x10b>
        s = (char*)*ap;
 5b2:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5b5:	8b 00                	mov    (%eax),%eax
 5b7:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 5ba:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 5be:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 5c2:	75 25                	jne    5e9 <printf+0xff>
          s = "(null)";
 5c4:	c7 45 f4 10 09 00 00 	movl   $0x910,-0xc(%ebp)
        while(*s != 0){
 5cb:	eb 1c                	jmp    5e9 <printf+0xff>
          putc(fd, *s);
 5cd:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5d0:	0f b6 00             	movzbl (%eax),%eax
 5d3:	0f be c0             	movsbl %al,%eax
 5d6:	83 ec 08             	sub    $0x8,%esp
 5d9:	50                   	push   %eax
 5da:	ff 75 08             	push   0x8(%ebp)
 5dd:	e8 34 fe ff ff       	call   416 <putc>
 5e2:	83 c4 10             	add    $0x10,%esp
          s++;
 5e5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 5e9:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5ec:	0f b6 00             	movzbl (%eax),%eax
 5ef:	84 c0                	test   %al,%al
 5f1:	75 da                	jne    5cd <printf+0xe3>
 5f3:	eb 65                	jmp    65a <printf+0x170>
        }
      } else if(c == 'c'){
 5f5:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 5f9:	75 1d                	jne    618 <printf+0x12e>
        putc(fd, *ap);
 5fb:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5fe:	8b 00                	mov    (%eax),%eax
 600:	0f be c0             	movsbl %al,%eax
 603:	83 ec 08             	sub    $0x8,%esp
 606:	50                   	push   %eax
 607:	ff 75 08             	push   0x8(%ebp)
 60a:	e8 07 fe ff ff       	call   416 <putc>
 60f:	83 c4 10             	add    $0x10,%esp
        ap++;
 612:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 616:	eb 42                	jmp    65a <printf+0x170>
      } else if(c == '%'){
 618:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 61c:	75 17                	jne    635 <printf+0x14b>
        putc(fd, c);
 61e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 621:	0f be c0             	movsbl %al,%eax
 624:	83 ec 08             	sub    $0x8,%esp
 627:	50                   	push   %eax
 628:	ff 75 08             	push   0x8(%ebp)
 62b:	e8 e6 fd ff ff       	call   416 <putc>
 630:	83 c4 10             	add    $0x10,%esp
 633:	eb 25                	jmp    65a <printf+0x170>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 635:	83 ec 08             	sub    $0x8,%esp
 638:	6a 25                	push   $0x25
 63a:	ff 75 08             	push   0x8(%ebp)
 63d:	e8 d4 fd ff ff       	call   416 <putc>
 642:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 645:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 648:	0f be c0             	movsbl %al,%eax
 64b:	83 ec 08             	sub    $0x8,%esp
 64e:	50                   	push   %eax
 64f:	ff 75 08             	push   0x8(%ebp)
 652:	e8 bf fd ff ff       	call   416 <putc>
 657:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 65a:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 661:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 665:	8b 55 0c             	mov    0xc(%ebp),%edx
 668:	8b 45 f0             	mov    -0x10(%ebp),%eax
 66b:	01 d0                	add    %edx,%eax
 66d:	0f b6 00             	movzbl (%eax),%eax
 670:	84 c0                	test   %al,%al
 672:	0f 85 94 fe ff ff    	jne    50c <printf+0x22>
    }
  }
}
 678:	90                   	nop
 679:	90                   	nop
 67a:	c9                   	leave
 67b:	c3                   	ret

0000067c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 67c:	55                   	push   %ebp
 67d:	89 e5                	mov    %esp,%ebp
 67f:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 682:	8b 45 08             	mov    0x8(%ebp),%eax
 685:	83 e8 08             	sub    $0x8,%eax
 688:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 68b:	a1 80 0b 00 00       	mov    0xb80,%eax
 690:	89 45 fc             	mov    %eax,-0x4(%ebp)
 693:	eb 24                	jmp    6b9 <free+0x3d>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 695:	8b 45 fc             	mov    -0x4(%ebp),%eax
 698:	8b 00                	mov    (%eax),%eax
 69a:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 69d:	72 12                	jb     6b1 <free+0x35>
 69f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6a2:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 6a5:	72 24                	jb     6cb <free+0x4f>
 6a7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6aa:	8b 00                	mov    (%eax),%eax
 6ac:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 6af:	72 1a                	jb     6cb <free+0x4f>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 6b1:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6b4:	8b 00                	mov    (%eax),%eax
 6b6:	89 45 fc             	mov    %eax,-0x4(%ebp)
 6b9:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6bc:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 6bf:	73 d4                	jae    695 <free+0x19>
 6c1:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6c4:	8b 00                	mov    (%eax),%eax
 6c6:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 6c9:	73 ca                	jae    695 <free+0x19>
      break;
  if(bp + bp->s.size == p->s.ptr){
 6cb:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6ce:	8b 40 04             	mov    0x4(%eax),%eax
 6d1:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 6d8:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6db:	01 c2                	add    %eax,%edx
 6dd:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6e0:	8b 00                	mov    (%eax),%eax
 6e2:	39 c2                	cmp    %eax,%edx
 6e4:	75 24                	jne    70a <free+0x8e>
    bp->s.size += p->s.ptr->s.size;
 6e6:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6e9:	8b 50 04             	mov    0x4(%eax),%edx
 6ec:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6ef:	8b 00                	mov    (%eax),%eax
 6f1:	8b 40 04             	mov    0x4(%eax),%eax
 6f4:	01 c2                	add    %eax,%edx
 6f6:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6f9:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 6fc:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6ff:	8b 00                	mov    (%eax),%eax
 701:	8b 10                	mov    (%eax),%edx
 703:	8b 45 f8             	mov    -0x8(%ebp),%eax
 706:	89 10                	mov    %edx,(%eax)
 708:	eb 0a                	jmp    714 <free+0x98>
  } else
    bp->s.ptr = p->s.ptr;
 70a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 70d:	8b 10                	mov    (%eax),%edx
 70f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 712:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 714:	8b 45 fc             	mov    -0x4(%ebp),%eax
 717:	8b 40 04             	mov    0x4(%eax),%eax
 71a:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 721:	8b 45 fc             	mov    -0x4(%ebp),%eax
 724:	01 d0                	add    %edx,%eax
 726:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 729:	75 20                	jne    74b <free+0xcf>
    p->s.size += bp->s.size;
 72b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 72e:	8b 50 04             	mov    0x4(%eax),%edx
 731:	8b 45 f8             	mov    -0x8(%ebp),%eax
 734:	8b 40 04             	mov    0x4(%eax),%eax
 737:	01 c2                	add    %eax,%edx
 739:	8b 45 fc             	mov    -0x4(%ebp),%eax
 73c:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 73f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 742:	8b 10                	mov    (%eax),%edx
 744:	8b 45 fc             	mov    -0x4(%ebp),%eax
 747:	89 10                	mov    %edx,(%eax)
 749:	eb 08                	jmp    753 <free+0xd7>
  } else
    p->s.ptr = bp;
 74b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 74e:	8b 55 f8             	mov    -0x8(%ebp),%edx
 751:	89 10                	mov    %edx,(%eax)
  freep = p;
 753:	8b 45 fc             	mov    -0x4(%ebp),%eax
 756:	a3 80 0b 00 00       	mov    %eax,0xb80
}
 75b:	90                   	nop
 75c:	c9                   	leave
 75d:	c3                   	ret

0000075e <morecore>:

static Header*
morecore(uint nu)
{
 75e:	55                   	push   %ebp
 75f:	89 e5                	mov    %esp,%ebp
 761:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 764:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 76b:	77 07                	ja     774 <morecore+0x16>
    nu = 4096;
 76d:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 774:	8b 45 08             	mov    0x8(%ebp),%eax
 777:	c1 e0 03             	shl    $0x3,%eax
 77a:	83 ec 0c             	sub    $0xc,%esp
 77d:	50                   	push   %eax
 77e:	e8 5b fc ff ff       	call   3de <sbrk>
 783:	83 c4 10             	add    $0x10,%esp
 786:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 789:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 78d:	75 07                	jne    796 <morecore+0x38>
    return 0;
 78f:	b8 00 00 00 00       	mov    $0x0,%eax
 794:	eb 26                	jmp    7bc <morecore+0x5e>
  hp = (Header*)p;
 796:	8b 45 f4             	mov    -0xc(%ebp),%eax
 799:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 79c:	8b 45 f0             	mov    -0x10(%ebp),%eax
 79f:	8b 55 08             	mov    0x8(%ebp),%edx
 7a2:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 7a5:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7a8:	83 c0 08             	add    $0x8,%eax
 7ab:	83 ec 0c             	sub    $0xc,%esp
 7ae:	50                   	push   %eax
 7af:	e8 c8 fe ff ff       	call   67c <free>
 7b4:	83 c4 10             	add    $0x10,%esp
  return freep;
 7b7:	a1 80 0b 00 00       	mov    0xb80,%eax
}
 7bc:	c9                   	leave
 7bd:	c3                   	ret

000007be <malloc>:

void*
malloc(uint nbytes)
{
 7be:	55                   	push   %ebp
 7bf:	89 e5                	mov    %esp,%ebp
 7c1:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 7c4:	8b 45 08             	mov    0x8(%ebp),%eax
 7c7:	83 c0 07             	add    $0x7,%eax
 7ca:	c1 e8 03             	shr    $0x3,%eax
 7cd:	83 c0 01             	add    $0x1,%eax
 7d0:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 7d3:	a1 80 0b 00 00       	mov    0xb80,%eax
 7d8:	89 45 f0             	mov    %eax,-0x10(%ebp)
 7db:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 7df:	75 23                	jne    804 <malloc+0x46>
    base.s.ptr = freep = prevp = &base;
 7e1:	c7 45 f0 78 0b 00 00 	movl   $0xb78,-0x10(%ebp)
 7e8:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7eb:	a3 80 0b 00 00       	mov    %eax,0xb80
 7f0:	a1 80 0b 00 00       	mov    0xb80,%eax
 7f5:	a3 78 0b 00 00       	mov    %eax,0xb78
    base.s.size = 0;
 7fa:	c7 05 7c 0b 00 00 00 	movl   $0x0,0xb7c
 801:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 804:	8b 45 f0             	mov    -0x10(%ebp),%eax
 807:	8b 00                	mov    (%eax),%eax
 809:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 80c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 80f:	8b 40 04             	mov    0x4(%eax),%eax
 812:	3b 45 ec             	cmp    -0x14(%ebp),%eax
 815:	72 4d                	jb     864 <malloc+0xa6>
      if(p->s.size == nunits)
 817:	8b 45 f4             	mov    -0xc(%ebp),%eax
 81a:	8b 40 04             	mov    0x4(%eax),%eax
 81d:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 820:	75 0c                	jne    82e <malloc+0x70>
        prevp->s.ptr = p->s.ptr;
 822:	8b 45 f4             	mov    -0xc(%ebp),%eax
 825:	8b 10                	mov    (%eax),%edx
 827:	8b 45 f0             	mov    -0x10(%ebp),%eax
 82a:	89 10                	mov    %edx,(%eax)
 82c:	eb 26                	jmp    854 <malloc+0x96>
      else {
        p->s.size -= nunits;
 82e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 831:	8b 40 04             	mov    0x4(%eax),%eax
 834:	2b 45 ec             	sub    -0x14(%ebp),%eax
 837:	89 c2                	mov    %eax,%edx
 839:	8b 45 f4             	mov    -0xc(%ebp),%eax
 83c:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 83f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 842:	8b 40 04             	mov    0x4(%eax),%eax
 845:	c1 e0 03             	shl    $0x3,%eax
 848:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 84b:	8b 45 f4             	mov    -0xc(%ebp),%eax
 84e:	8b 55 ec             	mov    -0x14(%ebp),%edx
 851:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 854:	8b 45 f0             	mov    -0x10(%ebp),%eax
 857:	a3 80 0b 00 00       	mov    %eax,0xb80
      return (void*)(p + 1);
 85c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 85f:	83 c0 08             	add    $0x8,%eax
 862:	eb 3b                	jmp    89f <malloc+0xe1>
    }
    if(p == freep)
 864:	a1 80 0b 00 00       	mov    0xb80,%eax
 869:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 86c:	75 1e                	jne    88c <malloc+0xce>
      if((p = morecore(nunits)) == 0)
 86e:	83 ec 0c             	sub    $0xc,%esp
 871:	ff 75 ec             	push   -0x14(%ebp)
 874:	e8 e5 fe ff ff       	call   75e <morecore>
 879:	83 c4 10             	add    $0x10,%esp
 87c:	89 45 f4             	mov    %eax,-0xc(%ebp)
 87f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 883:	75 07                	jne    88c <malloc+0xce>
        return 0;
 885:	b8 00 00 00 00       	mov    $0x0,%eax
 88a:	eb 13                	jmp    89f <malloc+0xe1>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 88c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 88f:	89 45 f0             	mov    %eax,-0x10(%ebp)
 892:	8b 45 f4             	mov    -0xc(%ebp),%eax
 895:	8b 00                	mov    (%eax),%eax
 897:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 89a:	e9 6d ff ff ff       	jmp    80c <malloc+0x4e>
  }
}
 89f:	c9                   	leave
 8a0:	c3                   	ret
