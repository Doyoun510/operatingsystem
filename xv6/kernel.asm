
kernel:     file format elf32-i386


Disassembly of section .text:

80100000 <multiboot_header>:
80100000:	02 b0 ad 1b 00 00    	add    0x1bad(%eax),%dh
80100006:	00 00                	add    %al,(%eax)
80100008:	fe 4f 52             	decb   0x52(%edi)
8010000b:	e4                   	.byte 0xe4

8010000c <wait_main>:
8010000c:	00 00                	add    %al,(%eax)
	...

80100010 <entry>:
  .long 0
# Entering xv6 on boot processor, with paging off.
.globl entry
entry:
  #Set Data Segment
  mov $0x10,%ax
80100010:	66 b8 10 00          	mov    $0x10,%ax
  mov %ax,%ds
80100014:	8e d8                	mov    %eax,%ds
  mov %ax,%es
80100016:	8e c0                	mov    %eax,%es
  mov %ax,%ss
80100018:	8e d0                	mov    %eax,%ss
  mov $0,%ax
8010001a:	66 b8 00 00          	mov    $0x0,%ax
  mov %ax,%fs
8010001e:	8e e0                	mov    %eax,%fs
  mov %ax,%gs
80100020:	8e e8                	mov    %eax,%gs

  #Turn off paing
  movl %cr0,%eax
80100022:	0f 20 c0             	mov    %cr0,%eax
  andl $0x7fffffff,%eax
80100025:	25 ff ff ff 7f       	and    $0x7fffffff,%eax
  movl %eax,%cr0 
8010002a:	0f 22 c0             	mov    %eax,%cr0

  #Set Page Table Base Address
  movl    $(V2P_WO(entrypgdir)), %eax
8010002d:	b8 00 e0 10 00       	mov    $0x10e000,%eax
  movl    %eax, %cr3
80100032:	0f 22 d8             	mov    %eax,%cr3
  
  #Disable IA32e mode
  movl $0x0c0000080,%ecx
80100035:	b9 80 00 00 c0       	mov    $0xc0000080,%ecx
  rdmsr
8010003a:	0f 32                	rdmsr
  andl $0xFFFFFEFF,%eax
8010003c:	25 ff fe ff ff       	and    $0xfffffeff,%eax
  wrmsr
80100041:	0f 30                	wrmsr

  # Turn on page size extension for 4Mbyte pages
  movl    %cr4, %eax
80100043:	0f 20 e0             	mov    %cr4,%eax
  orl     $(CR4_PSE), %eax
80100046:	83 c8 10             	or     $0x10,%eax
  andl    $0xFFFFFFDF, %eax
80100049:	83 e0 df             	and    $0xffffffdf,%eax
  movl    %eax, %cr4
8010004c:	0f 22 e0             	mov    %eax,%cr4

  #Turn on Paging
  movl    %cr0, %eax
8010004f:	0f 20 c0             	mov    %cr0,%eax
  orl     $0x80010001, %eax
80100052:	0d 01 00 01 80       	or     $0x80010001,%eax
  movl    %eax, %cr0
80100057:	0f 22 c0             	mov    %eax,%cr0




  # Set up the stack pointer.
  movl $(stack + KSTACKSIZE), %esp
8010005a:	bc b0 b2 11 80       	mov    $0x8011b2b0,%esp
  # Jump to main(), and switch to executing at
  # high addresses. The indirect call is needed because
  # the assembler produces a PC-relative instruction
  # for a direct jump.
#  jz .waiting_main
  movl $main, %edx
8010005f:	ba 49 38 10 80       	mov    $0x80103849,%edx
  jmp %edx
80100064:	ff e2                	jmp    *%edx

80100066 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
80100066:	55                   	push   %ebp
80100067:	89 e5                	mov    %esp,%ebp
80100069:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  initlock(&bcache.lock, "bcache");
8010006c:	83 ec 08             	sub    $0x8,%esp
8010006f:	68 c0 a6 10 80       	push   $0x8010a6c0
80100074:	68 00 00 11 80       	push   $0x80110000
80100079:	e8 af 4d 00 00       	call   80104e2d <initlock>
8010007e:	83 c4 10             	add    $0x10,%esp

//PAGEBREAK!
  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
80100081:	c7 05 4c 47 11 80 fc 	movl   $0x801146fc,0x8011474c
80100088:	46 11 80 
  bcache.head.next = &bcache.head;
8010008b:	c7 05 50 47 11 80 fc 	movl   $0x801146fc,0x80114750
80100092:	46 11 80 
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
80100095:	c7 45 f4 34 00 11 80 	movl   $0x80110034,-0xc(%ebp)
8010009c:	eb 47                	jmp    801000e5 <binit+0x7f>
    b->next = bcache.head.next;
8010009e:	8b 15 50 47 11 80    	mov    0x80114750,%edx
801000a4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000a7:	89 50 54             	mov    %edx,0x54(%eax)
    b->prev = &bcache.head;
801000aa:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000ad:	c7 40 50 fc 46 11 80 	movl   $0x801146fc,0x50(%eax)
    initsleeplock(&b->lock, "buffer");
801000b4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000b7:	83 c0 0c             	add    $0xc,%eax
801000ba:	83 ec 08             	sub    $0x8,%esp
801000bd:	68 c7 a6 10 80       	push   $0x8010a6c7
801000c2:	50                   	push   %eax
801000c3:	e8 08 4c 00 00       	call   80104cd0 <initsleeplock>
801000c8:	83 c4 10             	add    $0x10,%esp
    bcache.head.next->prev = b;
801000cb:	a1 50 47 11 80       	mov    0x80114750,%eax
801000d0:	8b 55 f4             	mov    -0xc(%ebp),%edx
801000d3:	89 50 50             	mov    %edx,0x50(%eax)
    bcache.head.next = b;
801000d6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000d9:	a3 50 47 11 80       	mov    %eax,0x80114750
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
801000de:	81 45 f4 5c 02 00 00 	addl   $0x25c,-0xc(%ebp)
801000e5:	b8 fc 46 11 80       	mov    $0x801146fc,%eax
801000ea:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801000ed:	72 af                	jb     8010009e <binit+0x38>
  }
}
801000ef:	90                   	nop
801000f0:	90                   	nop
801000f1:	c9                   	leave
801000f2:	c3                   	ret

801000f3 <bget>:
// Look through buffer cache for block on device dev.
// If not found, allocate a buffer.
// In either case, return locked buffer.
static struct buf*
bget(uint dev, uint blockno)
{
801000f3:	55                   	push   %ebp
801000f4:	89 e5                	mov    %esp,%ebp
801000f6:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  acquire(&bcache.lock);
801000f9:	83 ec 0c             	sub    $0xc,%esp
801000fc:	68 00 00 11 80       	push   $0x80110000
80100101:	e8 49 4d 00 00       	call   80104e4f <acquire>
80100106:	83 c4 10             	add    $0x10,%esp

  // Is the block already cached?
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
80100109:	a1 50 47 11 80       	mov    0x80114750,%eax
8010010e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80100111:	eb 58                	jmp    8010016b <bget+0x78>
    if(b->dev == dev && b->blockno == blockno){
80100113:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100116:	8b 40 04             	mov    0x4(%eax),%eax
80100119:	39 45 08             	cmp    %eax,0x8(%ebp)
8010011c:	75 44                	jne    80100162 <bget+0x6f>
8010011e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100121:	8b 40 08             	mov    0x8(%eax),%eax
80100124:	39 45 0c             	cmp    %eax,0xc(%ebp)
80100127:	75 39                	jne    80100162 <bget+0x6f>
      b->refcnt++;
80100129:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010012c:	8b 40 4c             	mov    0x4c(%eax),%eax
8010012f:	8d 50 01             	lea    0x1(%eax),%edx
80100132:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100135:	89 50 4c             	mov    %edx,0x4c(%eax)
      release(&bcache.lock);
80100138:	83 ec 0c             	sub    $0xc,%esp
8010013b:	68 00 00 11 80       	push   $0x80110000
80100140:	e8 78 4d 00 00       	call   80104ebd <release>
80100145:	83 c4 10             	add    $0x10,%esp
      acquiresleep(&b->lock);
80100148:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010014b:	83 c0 0c             	add    $0xc,%eax
8010014e:	83 ec 0c             	sub    $0xc,%esp
80100151:	50                   	push   %eax
80100152:	e8 b5 4b 00 00       	call   80104d0c <acquiresleep>
80100157:	83 c4 10             	add    $0x10,%esp
      return b;
8010015a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010015d:	e9 9d 00 00 00       	jmp    801001ff <bget+0x10c>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
80100162:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100165:	8b 40 54             	mov    0x54(%eax),%eax
80100168:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010016b:	81 7d f4 fc 46 11 80 	cmpl   $0x801146fc,-0xc(%ebp)
80100172:	75 9f                	jne    80100113 <bget+0x20>
  }

  // Not cached; recycle an unused buffer.
  // Even if refcnt==0, B_DIRTY indicates a buffer is in use
  // because log.c has modified it but not yet committed it.
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
80100174:	a1 4c 47 11 80       	mov    0x8011474c,%eax
80100179:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010017c:	eb 6b                	jmp    801001e9 <bget+0xf6>
    if(b->refcnt == 0 && (b->flags & B_DIRTY) == 0) {
8010017e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100181:	8b 40 4c             	mov    0x4c(%eax),%eax
80100184:	85 c0                	test   %eax,%eax
80100186:	75 58                	jne    801001e0 <bget+0xed>
80100188:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010018b:	8b 00                	mov    (%eax),%eax
8010018d:	83 e0 04             	and    $0x4,%eax
80100190:	85 c0                	test   %eax,%eax
80100192:	75 4c                	jne    801001e0 <bget+0xed>
      b->dev = dev;
80100194:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100197:	8b 55 08             	mov    0x8(%ebp),%edx
8010019a:	89 50 04             	mov    %edx,0x4(%eax)
      b->blockno = blockno;
8010019d:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001a0:	8b 55 0c             	mov    0xc(%ebp),%edx
801001a3:	89 50 08             	mov    %edx,0x8(%eax)
      b->flags = 0;
801001a6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001a9:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
      b->refcnt = 1;
801001af:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001b2:	c7 40 4c 01 00 00 00 	movl   $0x1,0x4c(%eax)
      release(&bcache.lock);
801001b9:	83 ec 0c             	sub    $0xc,%esp
801001bc:	68 00 00 11 80       	push   $0x80110000
801001c1:	e8 f7 4c 00 00       	call   80104ebd <release>
801001c6:	83 c4 10             	add    $0x10,%esp
      acquiresleep(&b->lock);
801001c9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001cc:	83 c0 0c             	add    $0xc,%eax
801001cf:	83 ec 0c             	sub    $0xc,%esp
801001d2:	50                   	push   %eax
801001d3:	e8 34 4b 00 00       	call   80104d0c <acquiresleep>
801001d8:	83 c4 10             	add    $0x10,%esp
      return b;
801001db:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001de:	eb 1f                	jmp    801001ff <bget+0x10c>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
801001e0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001e3:	8b 40 50             	mov    0x50(%eax),%eax
801001e6:	89 45 f4             	mov    %eax,-0xc(%ebp)
801001e9:	81 7d f4 fc 46 11 80 	cmpl   $0x801146fc,-0xc(%ebp)
801001f0:	75 8c                	jne    8010017e <bget+0x8b>
    }
  }
  panic("bget: no buffers");
801001f2:	83 ec 0c             	sub    $0xc,%esp
801001f5:	68 ce a6 10 80       	push   $0x8010a6ce
801001fa:	e8 aa 03 00 00       	call   801005a9 <panic>
}
801001ff:	c9                   	leave
80100200:	c3                   	ret

80100201 <bread>:

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
80100201:	55                   	push   %ebp
80100202:	89 e5                	mov    %esp,%ebp
80100204:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  b = bget(dev, blockno);
80100207:	83 ec 08             	sub    $0x8,%esp
8010020a:	ff 75 0c             	push   0xc(%ebp)
8010020d:	ff 75 08             	push   0x8(%ebp)
80100210:	e8 de fe ff ff       	call   801000f3 <bget>
80100215:	83 c4 10             	add    $0x10,%esp
80100218:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((b->flags & B_VALID) == 0) {
8010021b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010021e:	8b 00                	mov    (%eax),%eax
80100220:	83 e0 02             	and    $0x2,%eax
80100223:	85 c0                	test   %eax,%eax
80100225:	75 0e                	jne    80100235 <bread+0x34>
    iderw(b);
80100227:	83 ec 0c             	sub    $0xc,%esp
8010022a:	ff 75 f4             	push   -0xc(%ebp)
8010022d:	e8 ff 26 00 00       	call   80102931 <iderw>
80100232:	83 c4 10             	add    $0x10,%esp
  }
  return b;
80100235:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80100238:	c9                   	leave
80100239:	c3                   	ret

8010023a <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
8010023a:	55                   	push   %ebp
8010023b:	89 e5                	mov    %esp,%ebp
8010023d:	83 ec 08             	sub    $0x8,%esp
  if(!holdingsleep(&b->lock))
80100240:	8b 45 08             	mov    0x8(%ebp),%eax
80100243:	83 c0 0c             	add    $0xc,%eax
80100246:	83 ec 0c             	sub    $0xc,%esp
80100249:	50                   	push   %eax
8010024a:	e8 6f 4b 00 00       	call   80104dbe <holdingsleep>
8010024f:	83 c4 10             	add    $0x10,%esp
80100252:	85 c0                	test   %eax,%eax
80100254:	75 0d                	jne    80100263 <bwrite+0x29>
    panic("bwrite");
80100256:	83 ec 0c             	sub    $0xc,%esp
80100259:	68 df a6 10 80       	push   $0x8010a6df
8010025e:	e8 46 03 00 00       	call   801005a9 <panic>
  b->flags |= B_DIRTY;
80100263:	8b 45 08             	mov    0x8(%ebp),%eax
80100266:	8b 00                	mov    (%eax),%eax
80100268:	83 c8 04             	or     $0x4,%eax
8010026b:	89 c2                	mov    %eax,%edx
8010026d:	8b 45 08             	mov    0x8(%ebp),%eax
80100270:	89 10                	mov    %edx,(%eax)
  iderw(b);
80100272:	83 ec 0c             	sub    $0xc,%esp
80100275:	ff 75 08             	push   0x8(%ebp)
80100278:	e8 b4 26 00 00       	call   80102931 <iderw>
8010027d:	83 c4 10             	add    $0x10,%esp
}
80100280:	90                   	nop
80100281:	c9                   	leave
80100282:	c3                   	ret

80100283 <brelse>:

// Release a locked buffer.
// Move to the head of the MRU list.
void
brelse(struct buf *b)
{
80100283:	55                   	push   %ebp
80100284:	89 e5                	mov    %esp,%ebp
80100286:	83 ec 08             	sub    $0x8,%esp
  if(!holdingsleep(&b->lock))
80100289:	8b 45 08             	mov    0x8(%ebp),%eax
8010028c:	83 c0 0c             	add    $0xc,%eax
8010028f:	83 ec 0c             	sub    $0xc,%esp
80100292:	50                   	push   %eax
80100293:	e8 26 4b 00 00       	call   80104dbe <holdingsleep>
80100298:	83 c4 10             	add    $0x10,%esp
8010029b:	85 c0                	test   %eax,%eax
8010029d:	75 0d                	jne    801002ac <brelse+0x29>
    panic("brelse");
8010029f:	83 ec 0c             	sub    $0xc,%esp
801002a2:	68 e6 a6 10 80       	push   $0x8010a6e6
801002a7:	e8 fd 02 00 00       	call   801005a9 <panic>

  releasesleep(&b->lock);
801002ac:	8b 45 08             	mov    0x8(%ebp),%eax
801002af:	83 c0 0c             	add    $0xc,%eax
801002b2:	83 ec 0c             	sub    $0xc,%esp
801002b5:	50                   	push   %eax
801002b6:	e8 b5 4a 00 00       	call   80104d70 <releasesleep>
801002bb:	83 c4 10             	add    $0x10,%esp

  acquire(&bcache.lock);
801002be:	83 ec 0c             	sub    $0xc,%esp
801002c1:	68 00 00 11 80       	push   $0x80110000
801002c6:	e8 84 4b 00 00       	call   80104e4f <acquire>
801002cb:	83 c4 10             	add    $0x10,%esp
  b->refcnt--;
801002ce:	8b 45 08             	mov    0x8(%ebp),%eax
801002d1:	8b 40 4c             	mov    0x4c(%eax),%eax
801002d4:	8d 50 ff             	lea    -0x1(%eax),%edx
801002d7:	8b 45 08             	mov    0x8(%ebp),%eax
801002da:	89 50 4c             	mov    %edx,0x4c(%eax)
  if (b->refcnt == 0) {
801002dd:	8b 45 08             	mov    0x8(%ebp),%eax
801002e0:	8b 40 4c             	mov    0x4c(%eax),%eax
801002e3:	85 c0                	test   %eax,%eax
801002e5:	75 47                	jne    8010032e <brelse+0xab>
    // no one is waiting for it.
    b->next->prev = b->prev;
801002e7:	8b 45 08             	mov    0x8(%ebp),%eax
801002ea:	8b 40 54             	mov    0x54(%eax),%eax
801002ed:	8b 55 08             	mov    0x8(%ebp),%edx
801002f0:	8b 52 50             	mov    0x50(%edx),%edx
801002f3:	89 50 50             	mov    %edx,0x50(%eax)
    b->prev->next = b->next;
801002f6:	8b 45 08             	mov    0x8(%ebp),%eax
801002f9:	8b 40 50             	mov    0x50(%eax),%eax
801002fc:	8b 55 08             	mov    0x8(%ebp),%edx
801002ff:	8b 52 54             	mov    0x54(%edx),%edx
80100302:	89 50 54             	mov    %edx,0x54(%eax)
    b->next = bcache.head.next;
80100305:	8b 15 50 47 11 80    	mov    0x80114750,%edx
8010030b:	8b 45 08             	mov    0x8(%ebp),%eax
8010030e:	89 50 54             	mov    %edx,0x54(%eax)
    b->prev = &bcache.head;
80100311:	8b 45 08             	mov    0x8(%ebp),%eax
80100314:	c7 40 50 fc 46 11 80 	movl   $0x801146fc,0x50(%eax)
    bcache.head.next->prev = b;
8010031b:	a1 50 47 11 80       	mov    0x80114750,%eax
80100320:	8b 55 08             	mov    0x8(%ebp),%edx
80100323:	89 50 50             	mov    %edx,0x50(%eax)
    bcache.head.next = b;
80100326:	8b 45 08             	mov    0x8(%ebp),%eax
80100329:	a3 50 47 11 80       	mov    %eax,0x80114750
  }
  
  release(&bcache.lock);
8010032e:	83 ec 0c             	sub    $0xc,%esp
80100331:	68 00 00 11 80       	push   $0x80110000
80100336:	e8 82 4b 00 00       	call   80104ebd <release>
8010033b:	83 c4 10             	add    $0x10,%esp
}
8010033e:	90                   	nop
8010033f:	c9                   	leave
80100340:	c3                   	ret

80100341 <cli>:
  asm volatile("movw %0, %%gs" : : "r" (v));
}

static inline void
cli(void)
{
80100341:	55                   	push   %ebp
80100342:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
80100344:	fa                   	cli
}
80100345:	90                   	nop
80100346:	5d                   	pop    %ebp
80100347:	c3                   	ret

80100348 <printint>:
  int locking;
} cons;

static void
printint(int xx, int base, int sign)
{
80100348:	55                   	push   %ebp
80100349:	89 e5                	mov    %esp,%ebp
8010034b:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789abcdef";
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
8010034e:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80100352:	74 1c                	je     80100370 <printint+0x28>
80100354:	8b 45 08             	mov    0x8(%ebp),%eax
80100357:	c1 e8 1f             	shr    $0x1f,%eax
8010035a:	0f b6 c0             	movzbl %al,%eax
8010035d:	89 45 10             	mov    %eax,0x10(%ebp)
80100360:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80100364:	74 0a                	je     80100370 <printint+0x28>
    x = -xx;
80100366:	8b 45 08             	mov    0x8(%ebp),%eax
80100369:	f7 d8                	neg    %eax
8010036b:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010036e:	eb 06                	jmp    80100376 <printint+0x2e>
  else
    x = xx;
80100370:	8b 45 08             	mov    0x8(%ebp),%eax
80100373:	89 45 f0             	mov    %eax,-0x10(%ebp)

  i = 0;
80100376:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
8010037d:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80100380:	8b 45 f0             	mov    -0x10(%ebp),%eax
80100383:	ba 00 00 00 00       	mov    $0x0,%edx
80100388:	f7 f1                	div    %ecx
8010038a:	89 d1                	mov    %edx,%ecx
8010038c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010038f:	8d 50 01             	lea    0x1(%eax),%edx
80100392:	89 55 f4             	mov    %edx,-0xc(%ebp)
80100395:	0f b6 91 04 d0 10 80 	movzbl -0x7fef2ffc(%ecx),%edx
8010039c:	88 54 05 e0          	mov    %dl,-0x20(%ebp,%eax,1)
  }while((x /= base) != 0);
801003a0:	8b 4d 0c             	mov    0xc(%ebp),%ecx
801003a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801003a6:	ba 00 00 00 00       	mov    $0x0,%edx
801003ab:	f7 f1                	div    %ecx
801003ad:	89 45 f0             	mov    %eax,-0x10(%ebp)
801003b0:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801003b4:	75 c7                	jne    8010037d <printint+0x35>

  if(sign)
801003b6:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801003ba:	74 2a                	je     801003e6 <printint+0x9e>
    buf[i++] = '-';
801003bc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801003bf:	8d 50 01             	lea    0x1(%eax),%edx
801003c2:	89 55 f4             	mov    %edx,-0xc(%ebp)
801003c5:	c6 44 05 e0 2d       	movb   $0x2d,-0x20(%ebp,%eax,1)

  while(--i >= 0)
801003ca:	eb 1a                	jmp    801003e6 <printint+0x9e>
    consputc(buf[i]);
801003cc:	8d 55 e0             	lea    -0x20(%ebp),%edx
801003cf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801003d2:	01 d0                	add    %edx,%eax
801003d4:	0f b6 00             	movzbl (%eax),%eax
801003d7:	0f be c0             	movsbl %al,%eax
801003da:	83 ec 0c             	sub    $0xc,%esp
801003dd:	50                   	push   %eax
801003de:	e8 8b 03 00 00       	call   8010076e <consputc>
801003e3:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
801003e6:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
801003ea:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801003ee:	79 dc                	jns    801003cc <printint+0x84>
}
801003f0:	90                   	nop
801003f1:	90                   	nop
801003f2:	c9                   	leave
801003f3:	c3                   	ret

801003f4 <cprintf>:
//PAGEBREAK: 50

// Print to the console. only understands %d, %x, %p, %s.
void
cprintf(char *fmt, ...)
{
801003f4:	55                   	push   %ebp
801003f5:	89 e5                	mov    %esp,%ebp
801003f7:	83 ec 28             	sub    $0x28,%esp
  int i, c, locking;
  uint *argp;
  char *s;

  locking = cons.locking;
801003fa:	a1 34 4a 11 80       	mov    0x80114a34,%eax
801003ff:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if(locking)
80100402:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80100406:	74 10                	je     80100418 <cprintf+0x24>
    acquire(&cons.lock);
80100408:	83 ec 0c             	sub    $0xc,%esp
8010040b:	68 00 4a 11 80       	push   $0x80114a00
80100410:	e8 3a 4a 00 00       	call   80104e4f <acquire>
80100415:	83 c4 10             	add    $0x10,%esp

  if (fmt == 0)
80100418:	8b 45 08             	mov    0x8(%ebp),%eax
8010041b:	85 c0                	test   %eax,%eax
8010041d:	75 0d                	jne    8010042c <cprintf+0x38>
    panic("null fmt");
8010041f:	83 ec 0c             	sub    $0xc,%esp
80100422:	68 ed a6 10 80       	push   $0x8010a6ed
80100427:	e8 7d 01 00 00       	call   801005a9 <panic>


  argp = (uint*)(void*)(&fmt + 1);
8010042c:	8d 45 0c             	lea    0xc(%ebp),%eax
8010042f:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
80100432:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80100439:	e9 2f 01 00 00       	jmp    8010056d <cprintf+0x179>
    if(c != '%'){
8010043e:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
80100442:	74 13                	je     80100457 <cprintf+0x63>
      consputc(c);
80100444:	83 ec 0c             	sub    $0xc,%esp
80100447:	ff 75 e4             	push   -0x1c(%ebp)
8010044a:	e8 1f 03 00 00       	call   8010076e <consputc>
8010044f:	83 c4 10             	add    $0x10,%esp
      continue;
80100452:	e9 12 01 00 00       	jmp    80100569 <cprintf+0x175>
    }
    c = fmt[++i] & 0xff;
80100457:	8b 55 08             	mov    0x8(%ebp),%edx
8010045a:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010045e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100461:	01 d0                	add    %edx,%eax
80100463:	0f b6 00             	movzbl (%eax),%eax
80100466:	0f be c0             	movsbl %al,%eax
80100469:	25 ff 00 00 00       	and    $0xff,%eax
8010046e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(c == 0)
80100471:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80100475:	0f 84 14 01 00 00    	je     8010058f <cprintf+0x19b>
      break;
    switch(c){
8010047b:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
8010047f:	74 5e                	je     801004df <cprintf+0xeb>
80100481:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
80100485:	0f 8f c2 00 00 00    	jg     8010054d <cprintf+0x159>
8010048b:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
8010048f:	74 6b                	je     801004fc <cprintf+0x108>
80100491:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
80100495:	0f 8f b2 00 00 00    	jg     8010054d <cprintf+0x159>
8010049b:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
8010049f:	74 3e                	je     801004df <cprintf+0xeb>
801004a1:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
801004a5:	0f 8f a2 00 00 00    	jg     8010054d <cprintf+0x159>
801004ab:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
801004af:	0f 84 89 00 00 00    	je     8010053e <cprintf+0x14a>
801004b5:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
801004b9:	0f 85 8e 00 00 00    	jne    8010054d <cprintf+0x159>
    case 'd':
      printint(*argp++, 10, 1);
801004bf:	8b 45 f0             	mov    -0x10(%ebp),%eax
801004c2:	8d 50 04             	lea    0x4(%eax),%edx
801004c5:	89 55 f0             	mov    %edx,-0x10(%ebp)
801004c8:	8b 00                	mov    (%eax),%eax
801004ca:	83 ec 04             	sub    $0x4,%esp
801004cd:	6a 01                	push   $0x1
801004cf:	6a 0a                	push   $0xa
801004d1:	50                   	push   %eax
801004d2:	e8 71 fe ff ff       	call   80100348 <printint>
801004d7:	83 c4 10             	add    $0x10,%esp
      break;
801004da:	e9 8a 00 00 00       	jmp    80100569 <cprintf+0x175>
    case 'x':
    case 'p':
      printint(*argp++, 16, 0);
801004df:	8b 45 f0             	mov    -0x10(%ebp),%eax
801004e2:	8d 50 04             	lea    0x4(%eax),%edx
801004e5:	89 55 f0             	mov    %edx,-0x10(%ebp)
801004e8:	8b 00                	mov    (%eax),%eax
801004ea:	83 ec 04             	sub    $0x4,%esp
801004ed:	6a 00                	push   $0x0
801004ef:	6a 10                	push   $0x10
801004f1:	50                   	push   %eax
801004f2:	e8 51 fe ff ff       	call   80100348 <printint>
801004f7:	83 c4 10             	add    $0x10,%esp
      break;
801004fa:	eb 6d                	jmp    80100569 <cprintf+0x175>
    case 's':
      if((s = (char*)*argp++) == 0)
801004fc:	8b 45 f0             	mov    -0x10(%ebp),%eax
801004ff:	8d 50 04             	lea    0x4(%eax),%edx
80100502:	89 55 f0             	mov    %edx,-0x10(%ebp)
80100505:	8b 00                	mov    (%eax),%eax
80100507:	89 45 ec             	mov    %eax,-0x14(%ebp)
8010050a:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
8010050e:	75 22                	jne    80100532 <cprintf+0x13e>
        s = "(null)";
80100510:	c7 45 ec f6 a6 10 80 	movl   $0x8010a6f6,-0x14(%ebp)
      for(; *s; s++)
80100517:	eb 19                	jmp    80100532 <cprintf+0x13e>
        consputc(*s);
80100519:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010051c:	0f b6 00             	movzbl (%eax),%eax
8010051f:	0f be c0             	movsbl %al,%eax
80100522:	83 ec 0c             	sub    $0xc,%esp
80100525:	50                   	push   %eax
80100526:	e8 43 02 00 00       	call   8010076e <consputc>
8010052b:	83 c4 10             	add    $0x10,%esp
      for(; *s; s++)
8010052e:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
80100532:	8b 45 ec             	mov    -0x14(%ebp),%eax
80100535:	0f b6 00             	movzbl (%eax),%eax
80100538:	84 c0                	test   %al,%al
8010053a:	75 dd                	jne    80100519 <cprintf+0x125>
      break;
8010053c:	eb 2b                	jmp    80100569 <cprintf+0x175>
    case '%':
      consputc('%');
8010053e:	83 ec 0c             	sub    $0xc,%esp
80100541:	6a 25                	push   $0x25
80100543:	e8 26 02 00 00       	call   8010076e <consputc>
80100548:	83 c4 10             	add    $0x10,%esp
      break;
8010054b:	eb 1c                	jmp    80100569 <cprintf+0x175>
    default:
      // Print unknown % sequence to draw attention.
      consputc('%');
8010054d:	83 ec 0c             	sub    $0xc,%esp
80100550:	6a 25                	push   $0x25
80100552:	e8 17 02 00 00       	call   8010076e <consputc>
80100557:	83 c4 10             	add    $0x10,%esp
      consputc(c);
8010055a:	83 ec 0c             	sub    $0xc,%esp
8010055d:	ff 75 e4             	push   -0x1c(%ebp)
80100560:	e8 09 02 00 00       	call   8010076e <consputc>
80100565:	83 c4 10             	add    $0x10,%esp
      break;
80100568:	90                   	nop
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
80100569:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010056d:	8b 55 08             	mov    0x8(%ebp),%edx
80100570:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100573:	01 d0                	add    %edx,%eax
80100575:	0f b6 00             	movzbl (%eax),%eax
80100578:	0f be c0             	movsbl %al,%eax
8010057b:	25 ff 00 00 00       	and    $0xff,%eax
80100580:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80100583:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80100587:	0f 85 b1 fe ff ff    	jne    8010043e <cprintf+0x4a>
8010058d:	eb 01                	jmp    80100590 <cprintf+0x19c>
      break;
8010058f:	90                   	nop
    }
  }

  if(locking)
80100590:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80100594:	74 10                	je     801005a6 <cprintf+0x1b2>
    release(&cons.lock);
80100596:	83 ec 0c             	sub    $0xc,%esp
80100599:	68 00 4a 11 80       	push   $0x80114a00
8010059e:	e8 1a 49 00 00       	call   80104ebd <release>
801005a3:	83 c4 10             	add    $0x10,%esp
}
801005a6:	90                   	nop
801005a7:	c9                   	leave
801005a8:	c3                   	ret

801005a9 <panic>:

void
panic(char *s)
{
801005a9:	55                   	push   %ebp
801005aa:	89 e5                	mov    %esp,%ebp
801005ac:	83 ec 38             	sub    $0x38,%esp
  int i;
  uint pcs[10];

  cli();
801005af:	e8 8d fd ff ff       	call   80100341 <cli>
  cons.locking = 0;
801005b4:	c7 05 34 4a 11 80 00 	movl   $0x0,0x80114a34
801005bb:	00 00 00 
  // use lapiccpunum so that we can call panic from mycpu()
  cprintf("lapicid %d: panic: ", lapicid());
801005be:	e8 1b 2a 00 00       	call   80102fde <lapicid>
801005c3:	83 ec 08             	sub    $0x8,%esp
801005c6:	50                   	push   %eax
801005c7:	68 fd a6 10 80       	push   $0x8010a6fd
801005cc:	e8 23 fe ff ff       	call   801003f4 <cprintf>
801005d1:	83 c4 10             	add    $0x10,%esp
  cprintf(s);
801005d4:	8b 45 08             	mov    0x8(%ebp),%eax
801005d7:	83 ec 0c             	sub    $0xc,%esp
801005da:	50                   	push   %eax
801005db:	e8 14 fe ff ff       	call   801003f4 <cprintf>
801005e0:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
801005e3:	83 ec 0c             	sub    $0xc,%esp
801005e6:	68 11 a7 10 80       	push   $0x8010a711
801005eb:	e8 04 fe ff ff       	call   801003f4 <cprintf>
801005f0:	83 c4 10             	add    $0x10,%esp
  getcallerpcs(&s, pcs);
801005f3:	83 ec 08             	sub    $0x8,%esp
801005f6:	8d 45 cc             	lea    -0x34(%ebp),%eax
801005f9:	50                   	push   %eax
801005fa:	8d 45 08             	lea    0x8(%ebp),%eax
801005fd:	50                   	push   %eax
801005fe:	e8 0c 49 00 00       	call   80104f0f <getcallerpcs>
80100603:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
80100606:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010060d:	eb 1c                	jmp    8010062b <panic+0x82>
    cprintf(" %p", pcs[i]);
8010060f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100612:	8b 44 85 cc          	mov    -0x34(%ebp,%eax,4),%eax
80100616:	83 ec 08             	sub    $0x8,%esp
80100619:	50                   	push   %eax
8010061a:	68 13 a7 10 80       	push   $0x8010a713
8010061f:	e8 d0 fd ff ff       	call   801003f4 <cprintf>
80100624:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
80100627:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010062b:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
8010062f:	7e de                	jle    8010060f <panic+0x66>
  panicked = 1; // freeze other CPU
80100631:	c7 05 ec 49 11 80 01 	movl   $0x1,0x801149ec
80100638:	00 00 00 
  for(;;)
8010063b:	90                   	nop
8010063c:	eb fd                	jmp    8010063b <panic+0x92>

8010063e <graphic_putc>:

#define CONSOLE_HORIZONTAL_MAX 53
#define CONSOLE_VERTICAL_MAX 20
int console_pos = CONSOLE_HORIZONTAL_MAX*(CONSOLE_VERTICAL_MAX);
//int console_pos = 0;
void graphic_putc(int c){
8010063e:	55                   	push   %ebp
8010063f:	89 e5                	mov    %esp,%ebp
80100641:	83 ec 18             	sub    $0x18,%esp
  if(c == '\n'){
80100644:	83 7d 08 0a          	cmpl   $0xa,0x8(%ebp)
80100648:	75 64                	jne    801006ae <graphic_putc+0x70>
    console_pos += CONSOLE_HORIZONTAL_MAX - console_pos%CONSOLE_HORIZONTAL_MAX;
8010064a:	8b 0d 00 d0 10 80    	mov    0x8010d000,%ecx
80100650:	ba ed 73 48 4d       	mov    $0x4d4873ed,%edx
80100655:	89 c8                	mov    %ecx,%eax
80100657:	f7 ea                	imul   %edx
80100659:	89 d0                	mov    %edx,%eax
8010065b:	c1 f8 04             	sar    $0x4,%eax
8010065e:	89 ca                	mov    %ecx,%edx
80100660:	c1 fa 1f             	sar    $0x1f,%edx
80100663:	29 d0                	sub    %edx,%eax
80100665:	6b d0 35             	imul   $0x35,%eax,%edx
80100668:	89 c8                	mov    %ecx,%eax
8010066a:	29 d0                	sub    %edx,%eax
8010066c:	ba 35 00 00 00       	mov    $0x35,%edx
80100671:	29 c2                	sub    %eax,%edx
80100673:	a1 00 d0 10 80       	mov    0x8010d000,%eax
80100678:	01 d0                	add    %edx,%eax
8010067a:	a3 00 d0 10 80       	mov    %eax,0x8010d000
    if(console_pos >= CONSOLE_VERTICAL_MAX * CONSOLE_HORIZONTAL_MAX){
8010067f:	a1 00 d0 10 80       	mov    0x8010d000,%eax
80100684:	3d 23 04 00 00       	cmp    $0x423,%eax
80100689:	0f 8e dc 00 00 00    	jle    8010076b <graphic_putc+0x12d>
      console_pos -= CONSOLE_HORIZONTAL_MAX;
8010068f:	a1 00 d0 10 80       	mov    0x8010d000,%eax
80100694:	83 e8 35             	sub    $0x35,%eax
80100697:	a3 00 d0 10 80       	mov    %eax,0x8010d000
      graphic_scroll_up(30);
8010069c:	83 ec 0c             	sub    $0xc,%esp
8010069f:	6a 1e                	push   $0x1e
801006a1:	e8 8c 7f 00 00       	call   80108632 <graphic_scroll_up>
801006a6:	83 c4 10             	add    $0x10,%esp
    int x = (console_pos%CONSOLE_HORIZONTAL_MAX)*FONT_WIDTH + 2;
    int y = (console_pos/CONSOLE_HORIZONTAL_MAX)*FONT_HEIGHT;
    font_render(x,y,c);
    console_pos++;
  }
}
801006a9:	e9 bd 00 00 00       	jmp    8010076b <graphic_putc+0x12d>
  }else if(c == BACKSPACE){
801006ae:	81 7d 08 00 01 00 00 	cmpl   $0x100,0x8(%ebp)
801006b5:	75 1f                	jne    801006d6 <graphic_putc+0x98>
    if(console_pos>0) --console_pos;
801006b7:	a1 00 d0 10 80       	mov    0x8010d000,%eax
801006bc:	85 c0                	test   %eax,%eax
801006be:	0f 8e a7 00 00 00    	jle    8010076b <graphic_putc+0x12d>
801006c4:	a1 00 d0 10 80       	mov    0x8010d000,%eax
801006c9:	83 e8 01             	sub    $0x1,%eax
801006cc:	a3 00 d0 10 80       	mov    %eax,0x8010d000
}
801006d1:	e9 95 00 00 00       	jmp    8010076b <graphic_putc+0x12d>
    if(console_pos >= CONSOLE_VERTICAL_MAX * CONSOLE_HORIZONTAL_MAX){
801006d6:	a1 00 d0 10 80       	mov    0x8010d000,%eax
801006db:	3d 23 04 00 00       	cmp    $0x423,%eax
801006e0:	7e 1a                	jle    801006fc <graphic_putc+0xbe>
      console_pos -= CONSOLE_HORIZONTAL_MAX;
801006e2:	a1 00 d0 10 80       	mov    0x8010d000,%eax
801006e7:	83 e8 35             	sub    $0x35,%eax
801006ea:	a3 00 d0 10 80       	mov    %eax,0x8010d000
      graphic_scroll_up(30);
801006ef:	83 ec 0c             	sub    $0xc,%esp
801006f2:	6a 1e                	push   $0x1e
801006f4:	e8 39 7f 00 00       	call   80108632 <graphic_scroll_up>
801006f9:	83 c4 10             	add    $0x10,%esp
    int x = (console_pos%CONSOLE_HORIZONTAL_MAX)*FONT_WIDTH + 2;
801006fc:	8b 0d 00 d0 10 80    	mov    0x8010d000,%ecx
80100702:	ba ed 73 48 4d       	mov    $0x4d4873ed,%edx
80100707:	89 c8                	mov    %ecx,%eax
80100709:	f7 ea                	imul   %edx
8010070b:	89 d0                	mov    %edx,%eax
8010070d:	c1 f8 04             	sar    $0x4,%eax
80100710:	89 ca                	mov    %ecx,%edx
80100712:	c1 fa 1f             	sar    $0x1f,%edx
80100715:	29 d0                	sub    %edx,%eax
80100717:	6b d0 35             	imul   $0x35,%eax,%edx
8010071a:	89 c8                	mov    %ecx,%eax
8010071c:	29 d0                	sub    %edx,%eax
8010071e:	89 c2                	mov    %eax,%edx
80100720:	c1 e2 04             	shl    $0x4,%edx
80100723:	29 c2                	sub    %eax,%edx
80100725:	8d 42 02             	lea    0x2(%edx),%eax
80100728:	89 45 f4             	mov    %eax,-0xc(%ebp)
    int y = (console_pos/CONSOLE_HORIZONTAL_MAX)*FONT_HEIGHT;
8010072b:	8b 0d 00 d0 10 80    	mov    0x8010d000,%ecx
80100731:	ba ed 73 48 4d       	mov    $0x4d4873ed,%edx
80100736:	89 c8                	mov    %ecx,%eax
80100738:	f7 ea                	imul   %edx
8010073a:	c1 fa 04             	sar    $0x4,%edx
8010073d:	89 c8                	mov    %ecx,%eax
8010073f:	c1 f8 1f             	sar    $0x1f,%eax
80100742:	29 c2                	sub    %eax,%edx
80100744:	6b c2 1e             	imul   $0x1e,%edx,%eax
80100747:	89 45 f0             	mov    %eax,-0x10(%ebp)
    font_render(x,y,c);
8010074a:	83 ec 04             	sub    $0x4,%esp
8010074d:	ff 75 08             	push   0x8(%ebp)
80100750:	ff 75 f0             	push   -0x10(%ebp)
80100753:	ff 75 f4             	push   -0xc(%ebp)
80100756:	e8 44 7f 00 00       	call   8010869f <font_render>
8010075b:	83 c4 10             	add    $0x10,%esp
    console_pos++;
8010075e:	a1 00 d0 10 80       	mov    0x8010d000,%eax
80100763:	83 c0 01             	add    $0x1,%eax
80100766:	a3 00 d0 10 80       	mov    %eax,0x8010d000
}
8010076b:	90                   	nop
8010076c:	c9                   	leave
8010076d:	c3                   	ret

8010076e <consputc>:


void
consputc(int c)
{
8010076e:	55                   	push   %ebp
8010076f:	89 e5                	mov    %esp,%ebp
80100771:	83 ec 08             	sub    $0x8,%esp
  if(panicked){
80100774:	a1 ec 49 11 80       	mov    0x801149ec,%eax
80100779:	85 c0                	test   %eax,%eax
8010077b:	74 08                	je     80100785 <consputc+0x17>
    cli();
8010077d:	e8 bf fb ff ff       	call   80100341 <cli>
    for(;;)
80100782:	90                   	nop
80100783:	eb fd                	jmp    80100782 <consputc+0x14>
      ;
  }

  if(c == BACKSPACE){
80100785:	81 7d 08 00 01 00 00 	cmpl   $0x100,0x8(%ebp)
8010078c:	75 29                	jne    801007b7 <consputc+0x49>
    uartputc('\b'); uartputc(' '); uartputc('\b');
8010078e:	83 ec 0c             	sub    $0xc,%esp
80100791:	6a 08                	push   $0x8
80100793:	e8 13 63 00 00       	call   80106aab <uartputc>
80100798:	83 c4 10             	add    $0x10,%esp
8010079b:	83 ec 0c             	sub    $0xc,%esp
8010079e:	6a 20                	push   $0x20
801007a0:	e8 06 63 00 00       	call   80106aab <uartputc>
801007a5:	83 c4 10             	add    $0x10,%esp
801007a8:	83 ec 0c             	sub    $0xc,%esp
801007ab:	6a 08                	push   $0x8
801007ad:	e8 f9 62 00 00       	call   80106aab <uartputc>
801007b2:	83 c4 10             	add    $0x10,%esp
801007b5:	eb 0e                	jmp    801007c5 <consputc+0x57>
  } else {
    uartputc(c);
801007b7:	83 ec 0c             	sub    $0xc,%esp
801007ba:	ff 75 08             	push   0x8(%ebp)
801007bd:	e8 e9 62 00 00       	call   80106aab <uartputc>
801007c2:	83 c4 10             	add    $0x10,%esp
  }
  graphic_putc(c);
801007c5:	83 ec 0c             	sub    $0xc,%esp
801007c8:	ff 75 08             	push   0x8(%ebp)
801007cb:	e8 6e fe ff ff       	call   8010063e <graphic_putc>
801007d0:	83 c4 10             	add    $0x10,%esp
}
801007d3:	90                   	nop
801007d4:	c9                   	leave
801007d5:	c3                   	ret

801007d6 <consoleintr>:

#define C(x)  ((x)-'@')  // Control-x

void
consoleintr(int (*getc)(void))
{
801007d6:	55                   	push   %ebp
801007d7:	89 e5                	mov    %esp,%ebp
801007d9:	83 ec 18             	sub    $0x18,%esp
  int c, doprocdump = 0;
801007dc:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)

  acquire(&cons.lock);
801007e3:	83 ec 0c             	sub    $0xc,%esp
801007e6:	68 00 4a 11 80       	push   $0x80114a00
801007eb:	e8 5f 46 00 00       	call   80104e4f <acquire>
801007f0:	83 c4 10             	add    $0x10,%esp
  while((c = getc()) >= 0){
801007f3:	e9 58 01 00 00       	jmp    80100950 <consoleintr+0x17a>
    switch(c){
801007f8:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
801007fc:	0f 84 81 00 00 00    	je     80100883 <consoleintr+0xad>
80100802:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
80100806:	0f 8f ac 00 00 00    	jg     801008b8 <consoleintr+0xe2>
8010080c:	83 7d f0 15          	cmpl   $0x15,-0x10(%ebp)
80100810:	74 43                	je     80100855 <consoleintr+0x7f>
80100812:	83 7d f0 15          	cmpl   $0x15,-0x10(%ebp)
80100816:	0f 8f 9c 00 00 00    	jg     801008b8 <consoleintr+0xe2>
8010081c:	83 7d f0 08          	cmpl   $0x8,-0x10(%ebp)
80100820:	74 61                	je     80100883 <consoleintr+0xad>
80100822:	83 7d f0 10          	cmpl   $0x10,-0x10(%ebp)
80100826:	0f 85 8c 00 00 00    	jne    801008b8 <consoleintr+0xe2>
    case C('P'):  // Process listing.
      // procdump() locks cons.lock indirectly; invoke later
      doprocdump = 1;
8010082c:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
      break;
80100833:	e9 18 01 00 00       	jmp    80100950 <consoleintr+0x17a>
    case C('U'):  // Kill line.
      while(input.e != input.w &&
            input.buf[(input.e-1) % INPUT_BUF] != '\n'){
        input.e--;
80100838:	a1 e8 49 11 80       	mov    0x801149e8,%eax
8010083d:	83 e8 01             	sub    $0x1,%eax
80100840:	a3 e8 49 11 80       	mov    %eax,0x801149e8
        consputc(BACKSPACE);
80100845:	83 ec 0c             	sub    $0xc,%esp
80100848:	68 00 01 00 00       	push   $0x100
8010084d:	e8 1c ff ff ff       	call   8010076e <consputc>
80100852:	83 c4 10             	add    $0x10,%esp
      while(input.e != input.w &&
80100855:	8b 15 e8 49 11 80    	mov    0x801149e8,%edx
8010085b:	a1 e4 49 11 80       	mov    0x801149e4,%eax
80100860:	39 c2                	cmp    %eax,%edx
80100862:	0f 84 e1 00 00 00    	je     80100949 <consoleintr+0x173>
            input.buf[(input.e-1) % INPUT_BUF] != '\n'){
80100868:	a1 e8 49 11 80       	mov    0x801149e8,%eax
8010086d:	83 e8 01             	sub    $0x1,%eax
80100870:	83 e0 7f             	and    $0x7f,%eax
80100873:	0f b6 80 60 49 11 80 	movzbl -0x7feeb6a0(%eax),%eax
      while(input.e != input.w &&
8010087a:	3c 0a                	cmp    $0xa,%al
8010087c:	75 ba                	jne    80100838 <consoleintr+0x62>
      }
      break;
8010087e:	e9 c6 00 00 00       	jmp    80100949 <consoleintr+0x173>
    case C('H'): case '\x7f':  // Backspace
      if(input.e != input.w){
80100883:	8b 15 e8 49 11 80    	mov    0x801149e8,%edx
80100889:	a1 e4 49 11 80       	mov    0x801149e4,%eax
8010088e:	39 c2                	cmp    %eax,%edx
80100890:	0f 84 b6 00 00 00    	je     8010094c <consoleintr+0x176>
        input.e--;
80100896:	a1 e8 49 11 80       	mov    0x801149e8,%eax
8010089b:	83 e8 01             	sub    $0x1,%eax
8010089e:	a3 e8 49 11 80       	mov    %eax,0x801149e8
        consputc(BACKSPACE);
801008a3:	83 ec 0c             	sub    $0xc,%esp
801008a6:	68 00 01 00 00       	push   $0x100
801008ab:	e8 be fe ff ff       	call   8010076e <consputc>
801008b0:	83 c4 10             	add    $0x10,%esp
      }
      break;
801008b3:	e9 94 00 00 00       	jmp    8010094c <consoleintr+0x176>
    default:
      if(c != 0 && input.e-input.r < INPUT_BUF){
801008b8:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801008bc:	0f 84 8d 00 00 00    	je     8010094f <consoleintr+0x179>
801008c2:	8b 15 e8 49 11 80    	mov    0x801149e8,%edx
801008c8:	a1 e0 49 11 80       	mov    0x801149e0,%eax
801008cd:	29 c2                	sub    %eax,%edx
801008cf:	83 fa 7f             	cmp    $0x7f,%edx
801008d2:	77 7b                	ja     8010094f <consoleintr+0x179>
        c = (c == '\r') ? '\n' : c;
801008d4:	83 7d f0 0d          	cmpl   $0xd,-0x10(%ebp)
801008d8:	74 05                	je     801008df <consoleintr+0x109>
801008da:	8b 45 f0             	mov    -0x10(%ebp),%eax
801008dd:	eb 05                	jmp    801008e4 <consoleintr+0x10e>
801008df:	b8 0a 00 00 00       	mov    $0xa,%eax
801008e4:	89 45 f0             	mov    %eax,-0x10(%ebp)
        input.buf[input.e++ % INPUT_BUF] = c;
801008e7:	a1 e8 49 11 80       	mov    0x801149e8,%eax
801008ec:	8d 50 01             	lea    0x1(%eax),%edx
801008ef:	89 15 e8 49 11 80    	mov    %edx,0x801149e8
801008f5:	83 e0 7f             	and    $0x7f,%eax
801008f8:	8b 55 f0             	mov    -0x10(%ebp),%edx
801008fb:	88 90 60 49 11 80    	mov    %dl,-0x7feeb6a0(%eax)
        consputc(c);
80100901:	83 ec 0c             	sub    $0xc,%esp
80100904:	ff 75 f0             	push   -0x10(%ebp)
80100907:	e8 62 fe ff ff       	call   8010076e <consputc>
8010090c:	83 c4 10             	add    $0x10,%esp
        if(c == '\n' || c == C('D') || input.e == input.r+INPUT_BUF){
8010090f:	83 7d f0 0a          	cmpl   $0xa,-0x10(%ebp)
80100913:	74 18                	je     8010092d <consoleintr+0x157>
80100915:	83 7d f0 04          	cmpl   $0x4,-0x10(%ebp)
80100919:	74 12                	je     8010092d <consoleintr+0x157>
8010091b:	8b 15 e8 49 11 80    	mov    0x801149e8,%edx
80100921:	a1 e0 49 11 80       	mov    0x801149e0,%eax
80100926:	83 e8 80             	sub    $0xffffff80,%eax
80100929:	39 c2                	cmp    %eax,%edx
8010092b:	75 22                	jne    8010094f <consoleintr+0x179>
          input.w = input.e;
8010092d:	a1 e8 49 11 80       	mov    0x801149e8,%eax
80100932:	a3 e4 49 11 80       	mov    %eax,0x801149e4
          wakeup(&input.r);
80100937:	83 ec 0c             	sub    $0xc,%esp
8010093a:	68 e0 49 11 80       	push   $0x801149e0
8010093f:	e8 d1 41 00 00       	call   80104b15 <wakeup>
80100944:	83 c4 10             	add    $0x10,%esp
        }
      }
      break;
80100947:	eb 06                	jmp    8010094f <consoleintr+0x179>
      break;
80100949:	90                   	nop
8010094a:	eb 04                	jmp    80100950 <consoleintr+0x17a>
      break;
8010094c:	90                   	nop
8010094d:	eb 01                	jmp    80100950 <consoleintr+0x17a>
      break;
8010094f:	90                   	nop
  while((c = getc()) >= 0){
80100950:	8b 45 08             	mov    0x8(%ebp),%eax
80100953:	ff d0                	call   *%eax
80100955:	89 45 f0             	mov    %eax,-0x10(%ebp)
80100958:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010095c:	0f 89 96 fe ff ff    	jns    801007f8 <consoleintr+0x22>
    }
  }
  release(&cons.lock);
80100962:	83 ec 0c             	sub    $0xc,%esp
80100965:	68 00 4a 11 80       	push   $0x80114a00
8010096a:	e8 4e 45 00 00       	call   80104ebd <release>
8010096f:	83 c4 10             	add    $0x10,%esp
  if(doprocdump) {
80100972:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80100976:	74 05                	je     8010097d <consoleintr+0x1a7>
    procdump();  // now call procdump() wo. cons.lock held
80100978:	e8 56 42 00 00       	call   80104bd3 <procdump>
  }
}
8010097d:	90                   	nop
8010097e:	c9                   	leave
8010097f:	c3                   	ret

80100980 <consoleread>:

int
consoleread(struct inode *ip, char *dst, int n)
{
80100980:	55                   	push   %ebp
80100981:	89 e5                	mov    %esp,%ebp
80100983:	83 ec 18             	sub    $0x18,%esp
  uint target;
  int c;

  iunlock(ip);
80100986:	83 ec 0c             	sub    $0xc,%esp
80100989:	ff 75 08             	push   0x8(%ebp)
8010098c:	e8 74 11 00 00       	call   80101b05 <iunlock>
80100991:	83 c4 10             	add    $0x10,%esp
  target = n;
80100994:	8b 45 10             	mov    0x10(%ebp),%eax
80100997:	89 45 f4             	mov    %eax,-0xc(%ebp)
  acquire(&cons.lock);
8010099a:	83 ec 0c             	sub    $0xc,%esp
8010099d:	68 00 4a 11 80       	push   $0x80114a00
801009a2:	e8 a8 44 00 00       	call   80104e4f <acquire>
801009a7:	83 c4 10             	add    $0x10,%esp
  while(n > 0){
801009aa:	e9 ab 00 00 00       	jmp    80100a5a <consoleread+0xda>
    while(input.r == input.w){
      if(myproc()->killed){
801009af:	e8 5e 35 00 00       	call   80103f12 <myproc>
801009b4:	8b 40 24             	mov    0x24(%eax),%eax
801009b7:	85 c0                	test   %eax,%eax
801009b9:	74 28                	je     801009e3 <consoleread+0x63>
        release(&cons.lock);
801009bb:	83 ec 0c             	sub    $0xc,%esp
801009be:	68 00 4a 11 80       	push   $0x80114a00
801009c3:	e8 f5 44 00 00       	call   80104ebd <release>
801009c8:	83 c4 10             	add    $0x10,%esp
        ilock(ip);
801009cb:	83 ec 0c             	sub    $0xc,%esp
801009ce:	ff 75 08             	push   0x8(%ebp)
801009d1:	e8 1c 10 00 00       	call   801019f2 <ilock>
801009d6:	83 c4 10             	add    $0x10,%esp
        return -1;
801009d9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801009de:	e9 ab 00 00 00       	jmp    80100a8e <consoleread+0x10e>
      }
      sleep(&input.r, &cons.lock);
801009e3:	83 ec 08             	sub    $0x8,%esp
801009e6:	68 00 4a 11 80       	push   $0x80114a00
801009eb:	68 e0 49 11 80       	push   $0x801149e0
801009f0:	e8 36 40 00 00       	call   80104a2b <sleep>
801009f5:	83 c4 10             	add    $0x10,%esp
    while(input.r == input.w){
801009f8:	8b 15 e0 49 11 80    	mov    0x801149e0,%edx
801009fe:	a1 e4 49 11 80       	mov    0x801149e4,%eax
80100a03:	39 c2                	cmp    %eax,%edx
80100a05:	74 a8                	je     801009af <consoleread+0x2f>
    }
    c = input.buf[input.r++ % INPUT_BUF];
80100a07:	a1 e0 49 11 80       	mov    0x801149e0,%eax
80100a0c:	8d 50 01             	lea    0x1(%eax),%edx
80100a0f:	89 15 e0 49 11 80    	mov    %edx,0x801149e0
80100a15:	83 e0 7f             	and    $0x7f,%eax
80100a18:	0f b6 80 60 49 11 80 	movzbl -0x7feeb6a0(%eax),%eax
80100a1f:	0f be c0             	movsbl %al,%eax
80100a22:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(c == C('D')){  // EOF
80100a25:	83 7d f0 04          	cmpl   $0x4,-0x10(%ebp)
80100a29:	75 17                	jne    80100a42 <consoleread+0xc2>
      if(n < target){
80100a2b:	8b 45 10             	mov    0x10(%ebp),%eax
80100a2e:	3b 45 f4             	cmp    -0xc(%ebp),%eax
80100a31:	73 2f                	jae    80100a62 <consoleread+0xe2>
        // Save ^D for next time, to make sure
        // caller gets a 0-byte result.
        input.r--;
80100a33:	a1 e0 49 11 80       	mov    0x801149e0,%eax
80100a38:	83 e8 01             	sub    $0x1,%eax
80100a3b:	a3 e0 49 11 80       	mov    %eax,0x801149e0
      }
      break;
80100a40:	eb 20                	jmp    80100a62 <consoleread+0xe2>
    }
    *dst++ = c;
80100a42:	8b 45 0c             	mov    0xc(%ebp),%eax
80100a45:	8d 50 01             	lea    0x1(%eax),%edx
80100a48:	89 55 0c             	mov    %edx,0xc(%ebp)
80100a4b:	8b 55 f0             	mov    -0x10(%ebp),%edx
80100a4e:	88 10                	mov    %dl,(%eax)
    --n;
80100a50:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
    if(c == '\n')
80100a54:	83 7d f0 0a          	cmpl   $0xa,-0x10(%ebp)
80100a58:	74 0b                	je     80100a65 <consoleread+0xe5>
  while(n > 0){
80100a5a:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80100a5e:	7f 98                	jg     801009f8 <consoleread+0x78>
80100a60:	eb 04                	jmp    80100a66 <consoleread+0xe6>
      break;
80100a62:	90                   	nop
80100a63:	eb 01                	jmp    80100a66 <consoleread+0xe6>
      break;
80100a65:	90                   	nop
  }
  release(&cons.lock);
80100a66:	83 ec 0c             	sub    $0xc,%esp
80100a69:	68 00 4a 11 80       	push   $0x80114a00
80100a6e:	e8 4a 44 00 00       	call   80104ebd <release>
80100a73:	83 c4 10             	add    $0x10,%esp
  ilock(ip);
80100a76:	83 ec 0c             	sub    $0xc,%esp
80100a79:	ff 75 08             	push   0x8(%ebp)
80100a7c:	e8 71 0f 00 00       	call   801019f2 <ilock>
80100a81:	83 c4 10             	add    $0x10,%esp

  return target - n;
80100a84:	8b 45 10             	mov    0x10(%ebp),%eax
80100a87:	8b 55 f4             	mov    -0xc(%ebp),%edx
80100a8a:	29 c2                	sub    %eax,%edx
80100a8c:	89 d0                	mov    %edx,%eax
}
80100a8e:	c9                   	leave
80100a8f:	c3                   	ret

80100a90 <consolewrite>:

int
consolewrite(struct inode *ip, char *buf, int n)
{
80100a90:	55                   	push   %ebp
80100a91:	89 e5                	mov    %esp,%ebp
80100a93:	83 ec 18             	sub    $0x18,%esp
  int i;

  iunlock(ip);
80100a96:	83 ec 0c             	sub    $0xc,%esp
80100a99:	ff 75 08             	push   0x8(%ebp)
80100a9c:	e8 64 10 00 00       	call   80101b05 <iunlock>
80100aa1:	83 c4 10             	add    $0x10,%esp
  acquire(&cons.lock);
80100aa4:	83 ec 0c             	sub    $0xc,%esp
80100aa7:	68 00 4a 11 80       	push   $0x80114a00
80100aac:	e8 9e 43 00 00       	call   80104e4f <acquire>
80100ab1:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++)
80100ab4:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80100abb:	eb 21                	jmp    80100ade <consolewrite+0x4e>
    consputc(buf[i] & 0xff);
80100abd:	8b 55 f4             	mov    -0xc(%ebp),%edx
80100ac0:	8b 45 0c             	mov    0xc(%ebp),%eax
80100ac3:	01 d0                	add    %edx,%eax
80100ac5:	0f b6 00             	movzbl (%eax),%eax
80100ac8:	0f be c0             	movsbl %al,%eax
80100acb:	0f b6 c0             	movzbl %al,%eax
80100ace:	83 ec 0c             	sub    $0xc,%esp
80100ad1:	50                   	push   %eax
80100ad2:	e8 97 fc ff ff       	call   8010076e <consputc>
80100ad7:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++)
80100ada:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100ade:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100ae1:	3b 45 10             	cmp    0x10(%ebp),%eax
80100ae4:	7c d7                	jl     80100abd <consolewrite+0x2d>
  release(&cons.lock);
80100ae6:	83 ec 0c             	sub    $0xc,%esp
80100ae9:	68 00 4a 11 80       	push   $0x80114a00
80100aee:	e8 ca 43 00 00       	call   80104ebd <release>
80100af3:	83 c4 10             	add    $0x10,%esp
  ilock(ip);
80100af6:	83 ec 0c             	sub    $0xc,%esp
80100af9:	ff 75 08             	push   0x8(%ebp)
80100afc:	e8 f1 0e 00 00       	call   801019f2 <ilock>
80100b01:	83 c4 10             	add    $0x10,%esp

  return n;
80100b04:	8b 45 10             	mov    0x10(%ebp),%eax
}
80100b07:	c9                   	leave
80100b08:	c3                   	ret

80100b09 <consoleinit>:

void
consoleinit(void)
{
80100b09:	55                   	push   %ebp
80100b0a:	89 e5                	mov    %esp,%ebp
80100b0c:	83 ec 18             	sub    $0x18,%esp
  panicked = 0;
80100b0f:	c7 05 ec 49 11 80 00 	movl   $0x0,0x801149ec
80100b16:	00 00 00 
  initlock(&cons.lock, "console");
80100b19:	83 ec 08             	sub    $0x8,%esp
80100b1c:	68 17 a7 10 80       	push   $0x8010a717
80100b21:	68 00 4a 11 80       	push   $0x80114a00
80100b26:	e8 02 43 00 00       	call   80104e2d <initlock>
80100b2b:	83 c4 10             	add    $0x10,%esp

  devsw[CONSOLE].write = consolewrite;
80100b2e:	c7 05 4c 4a 11 80 90 	movl   $0x80100a90,0x80114a4c
80100b35:	0a 10 80 
  devsw[CONSOLE].read = consoleread;
80100b38:	c7 05 48 4a 11 80 80 	movl   $0x80100980,0x80114a48
80100b3f:	09 10 80 
  
  char *p;
  for(p="Starting XV6_UEFI...\n"; *p; p++)
80100b42:	c7 45 f4 1f a7 10 80 	movl   $0x8010a71f,-0xc(%ebp)
80100b49:	eb 19                	jmp    80100b64 <consoleinit+0x5b>
    graphic_putc(*p);
80100b4b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100b4e:	0f b6 00             	movzbl (%eax),%eax
80100b51:	0f be c0             	movsbl %al,%eax
80100b54:	83 ec 0c             	sub    $0xc,%esp
80100b57:	50                   	push   %eax
80100b58:	e8 e1 fa ff ff       	call   8010063e <graphic_putc>
80100b5d:	83 c4 10             	add    $0x10,%esp
  for(p="Starting XV6_UEFI...\n"; *p; p++)
80100b60:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100b64:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100b67:	0f b6 00             	movzbl (%eax),%eax
80100b6a:	84 c0                	test   %al,%al
80100b6c:	75 dd                	jne    80100b4b <consoleinit+0x42>
  
  cons.locking = 1;
80100b6e:	c7 05 34 4a 11 80 01 	movl   $0x1,0x80114a34
80100b75:	00 00 00 

  ioapicenable(IRQ_KBD, 0);
80100b78:	83 ec 08             	sub    $0x8,%esp
80100b7b:	6a 00                	push   $0x0
80100b7d:	6a 01                	push   $0x1
80100b7f:	e8 94 1f 00 00       	call   80102b18 <ioapicenable>
80100b84:	83 c4 10             	add    $0x10,%esp
}
80100b87:	90                   	nop
80100b88:	c9                   	leave
80100b89:	c3                   	ret

80100b8a <exec>:
#include "x86.h"
#include "elf.h"

int
exec(char *path, char **argv)
{
80100b8a:	55                   	push   %ebp
80100b8b:	89 e5                	mov    %esp,%ebp
80100b8d:	81 ec 18 01 00 00    	sub    $0x118,%esp
  uint argc, sz, sp, ustack[3+MAXARG+1];
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pde_t *pgdir, *oldpgdir;
  struct proc *curproc = myproc();
80100b93:	e8 7a 33 00 00       	call   80103f12 <myproc>
80100b98:	89 45 d0             	mov    %eax,-0x30(%ebp)

  begin_op();
80100b9b:	e8 80 29 00 00       	call   80103520 <begin_op>

  if((ip = namei(path)) == 0){
80100ba0:	83 ec 0c             	sub    $0xc,%esp
80100ba3:	ff 75 08             	push   0x8(%ebp)
80100ba6:	e8 7a 19 00 00       	call   80102525 <namei>
80100bab:	83 c4 10             	add    $0x10,%esp
80100bae:	89 45 d8             	mov    %eax,-0x28(%ebp)
80100bb1:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
80100bb5:	75 1f                	jne    80100bd6 <exec+0x4c>
    end_op();
80100bb7:	e8 f0 29 00 00       	call   801035ac <end_op>
    cprintf("exec: fail\n");
80100bbc:	83 ec 0c             	sub    $0xc,%esp
80100bbf:	68 35 a7 10 80       	push   $0x8010a735
80100bc4:	e8 2b f8 ff ff       	call   801003f4 <cprintf>
80100bc9:	83 c4 10             	add    $0x10,%esp
    return -1;
80100bcc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80100bd1:	e9 f1 03 00 00       	jmp    80100fc7 <exec+0x43d>
  }
  ilock(ip);
80100bd6:	83 ec 0c             	sub    $0xc,%esp
80100bd9:	ff 75 d8             	push   -0x28(%ebp)
80100bdc:	e8 11 0e 00 00       	call   801019f2 <ilock>
80100be1:	83 c4 10             	add    $0x10,%esp
  pgdir = 0;
80100be4:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%ebp)

  // Check ELF header
  if(readi(ip, (char*)&elf, 0, sizeof(elf)) != sizeof(elf))
80100beb:	6a 34                	push   $0x34
80100bed:	6a 00                	push   $0x0
80100bef:	8d 85 08 ff ff ff    	lea    -0xf8(%ebp),%eax
80100bf5:	50                   	push   %eax
80100bf6:	ff 75 d8             	push   -0x28(%ebp)
80100bf9:	e8 e0 12 00 00       	call   80101ede <readi>
80100bfe:	83 c4 10             	add    $0x10,%esp
80100c01:	83 f8 34             	cmp    $0x34,%eax
80100c04:	0f 85 66 03 00 00    	jne    80100f70 <exec+0x3e6>
    goto bad;
  if(elf.magic != ELF_MAGIC)
80100c0a:	8b 85 08 ff ff ff    	mov    -0xf8(%ebp),%eax
80100c10:	3d 7f 45 4c 46       	cmp    $0x464c457f,%eax
80100c15:	0f 85 58 03 00 00    	jne    80100f73 <exec+0x3e9>
    goto bad;

  if((pgdir = setupkvm()) == 0)
80100c1b:	e8 87 6e 00 00       	call   80107aa7 <setupkvm>
80100c20:	89 45 d4             	mov    %eax,-0x2c(%ebp)
80100c23:	83 7d d4 00          	cmpl   $0x0,-0x2c(%ebp)
80100c27:	0f 84 49 03 00 00    	je     80100f76 <exec+0x3ec>
    goto bad;

  // Load program into memory.
  sz = 0;
80100c2d:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
80100c34:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
80100c3b:	8b 85 24 ff ff ff    	mov    -0xdc(%ebp),%eax
80100c41:	89 45 e8             	mov    %eax,-0x18(%ebp)
80100c44:	e9 de 00 00 00       	jmp    80100d27 <exec+0x19d>
    if(readi(ip, (char*)&ph, off, sizeof(ph)) != sizeof(ph))
80100c49:	8b 45 e8             	mov    -0x18(%ebp),%eax
80100c4c:	6a 20                	push   $0x20
80100c4e:	50                   	push   %eax
80100c4f:	8d 85 e8 fe ff ff    	lea    -0x118(%ebp),%eax
80100c55:	50                   	push   %eax
80100c56:	ff 75 d8             	push   -0x28(%ebp)
80100c59:	e8 80 12 00 00       	call   80101ede <readi>
80100c5e:	83 c4 10             	add    $0x10,%esp
80100c61:	83 f8 20             	cmp    $0x20,%eax
80100c64:	0f 85 0f 03 00 00    	jne    80100f79 <exec+0x3ef>
      goto bad;
    if(ph.type != ELF_PROG_LOAD)
80100c6a:	8b 85 e8 fe ff ff    	mov    -0x118(%ebp),%eax
80100c70:	83 f8 01             	cmp    $0x1,%eax
80100c73:	0f 85 a0 00 00 00    	jne    80100d19 <exec+0x18f>
      continue;
    if(ph.memsz < ph.filesz)
80100c79:	8b 95 fc fe ff ff    	mov    -0x104(%ebp),%edx
80100c7f:	8b 85 f8 fe ff ff    	mov    -0x108(%ebp),%eax
80100c85:	39 c2                	cmp    %eax,%edx
80100c87:	0f 82 ef 02 00 00    	jb     80100f7c <exec+0x3f2>
      goto bad;
    if(ph.vaddr + ph.memsz < ph.vaddr)
80100c8d:	8b 95 f0 fe ff ff    	mov    -0x110(%ebp),%edx
80100c93:	8b 85 fc fe ff ff    	mov    -0x104(%ebp),%eax
80100c99:	01 c2                	add    %eax,%edx
80100c9b:	8b 85 f0 fe ff ff    	mov    -0x110(%ebp),%eax
80100ca1:	39 c2                	cmp    %eax,%edx
80100ca3:	0f 82 d6 02 00 00    	jb     80100f7f <exec+0x3f5>
      goto bad;
    if((sz = allocuvm(pgdir, sz, ph.vaddr + ph.memsz)) == 0)
80100ca9:	8b 95 f0 fe ff ff    	mov    -0x110(%ebp),%edx
80100caf:	8b 85 fc fe ff ff    	mov    -0x104(%ebp),%eax
80100cb5:	01 d0                	add    %edx,%eax
80100cb7:	83 ec 04             	sub    $0x4,%esp
80100cba:	50                   	push   %eax
80100cbb:	ff 75 e0             	push   -0x20(%ebp)
80100cbe:	ff 75 d4             	push   -0x2c(%ebp)
80100cc1:	e8 db 71 00 00       	call   80107ea1 <allocuvm>
80100cc6:	83 c4 10             	add    $0x10,%esp
80100cc9:	89 45 e0             	mov    %eax,-0x20(%ebp)
80100ccc:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80100cd0:	0f 84 ac 02 00 00    	je     80100f82 <exec+0x3f8>
      goto bad;
    if(ph.vaddr % PGSIZE != 0)
80100cd6:	8b 85 f0 fe ff ff    	mov    -0x110(%ebp),%eax
80100cdc:	25 ff 0f 00 00       	and    $0xfff,%eax
80100ce1:	85 c0                	test   %eax,%eax
80100ce3:	0f 85 9c 02 00 00    	jne    80100f85 <exec+0x3fb>
      goto bad;
    if(loaduvm(pgdir, (char*)ph.vaddr, ip, ph.off, ph.filesz) < 0)
80100ce9:	8b 95 f8 fe ff ff    	mov    -0x108(%ebp),%edx
80100cef:	8b 85 ec fe ff ff    	mov    -0x114(%ebp),%eax
80100cf5:	8b 8d f0 fe ff ff    	mov    -0x110(%ebp),%ecx
80100cfb:	83 ec 0c             	sub    $0xc,%esp
80100cfe:	52                   	push   %edx
80100cff:	50                   	push   %eax
80100d00:	ff 75 d8             	push   -0x28(%ebp)
80100d03:	51                   	push   %ecx
80100d04:	ff 75 d4             	push   -0x2c(%ebp)
80100d07:	e8 c8 70 00 00       	call   80107dd4 <loaduvm>
80100d0c:	83 c4 20             	add    $0x20,%esp
80100d0f:	85 c0                	test   %eax,%eax
80100d11:	0f 88 71 02 00 00    	js     80100f88 <exec+0x3fe>
80100d17:	eb 01                	jmp    80100d1a <exec+0x190>
      continue;
80100d19:	90                   	nop
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
80100d1a:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
80100d1e:	8b 45 e8             	mov    -0x18(%ebp),%eax
80100d21:	83 c0 20             	add    $0x20,%eax
80100d24:	89 45 e8             	mov    %eax,-0x18(%ebp)
80100d27:	0f b7 85 34 ff ff ff 	movzwl -0xcc(%ebp),%eax
80100d2e:	0f b7 c0             	movzwl %ax,%eax
80100d31:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80100d34:	0f 8c 0f ff ff ff    	jl     80100c49 <exec+0xbf>
      goto bad;
  }
  iunlockput(ip);
80100d3a:	83 ec 0c             	sub    $0xc,%esp
80100d3d:	ff 75 d8             	push   -0x28(%ebp)
80100d40:	e8 de 0e 00 00       	call   80101c23 <iunlockput>
80100d45:	83 c4 10             	add    $0x10,%esp
  end_op();
80100d48:	e8 5f 28 00 00       	call   801035ac <end_op>
  ip = 0;
80100d4d:	c7 45 d8 00 00 00 00 	movl   $0x0,-0x28(%ebp)

  // Allocate two pages at the next page boundary.
  // Make the first inaccessible.  Use the second as the user stack.
  sz = PGROUNDUP(sz);
80100d54:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100d57:	05 ff 0f 00 00       	add    $0xfff,%eax
80100d5c:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80100d61:	89 45 e0             	mov    %eax,-0x20(%ebp)
  if((sz = allocuvm(pgdir, sz, sz + 2*PGSIZE)) == 0)
80100d64:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100d67:	05 00 20 00 00       	add    $0x2000,%eax
80100d6c:	83 ec 04             	sub    $0x4,%esp
80100d6f:	50                   	push   %eax
80100d70:	ff 75 e0             	push   -0x20(%ebp)
80100d73:	ff 75 d4             	push   -0x2c(%ebp)
80100d76:	e8 26 71 00 00       	call   80107ea1 <allocuvm>
80100d7b:	83 c4 10             	add    $0x10,%esp
80100d7e:	89 45 e0             	mov    %eax,-0x20(%ebp)
80100d81:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80100d85:	0f 84 00 02 00 00    	je     80100f8b <exec+0x401>
    goto bad;
  clearpteu(pgdir, (char*)(sz - 2*PGSIZE));
80100d8b:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100d8e:	2d 00 20 00 00       	sub    $0x2000,%eax
80100d93:	83 ec 08             	sub    $0x8,%esp
80100d96:	50                   	push   %eax
80100d97:	ff 75 d4             	push   -0x2c(%ebp)
80100d9a:	e8 64 73 00 00       	call   80108103 <clearpteu>
80100d9f:	83 c4 10             	add    $0x10,%esp
  sp = sz;
80100da2:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100da5:	89 45 dc             	mov    %eax,-0x24(%ebp)

  // Push argument strings, prepare rest of stack in ustack.
  for(argc = 0; argv[argc]; argc++) {
80100da8:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80100daf:	e9 96 00 00 00       	jmp    80100e4a <exec+0x2c0>
    if(argc >= MAXARG)
80100db4:	83 7d e4 1f          	cmpl   $0x1f,-0x1c(%ebp)
80100db8:	0f 87 d0 01 00 00    	ja     80100f8e <exec+0x404>
      goto bad;
    sp = (sp - (strlen(argv[argc]) + 1)) & ~3;
80100dbe:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100dc1:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100dc8:	8b 45 0c             	mov    0xc(%ebp),%eax
80100dcb:	01 d0                	add    %edx,%eax
80100dcd:	8b 00                	mov    (%eax),%eax
80100dcf:	83 ec 0c             	sub    $0xc,%esp
80100dd2:	50                   	push   %eax
80100dd3:	e8 3b 45 00 00       	call   80105313 <strlen>
80100dd8:	83 c4 10             	add    $0x10,%esp
80100ddb:	89 c2                	mov    %eax,%edx
80100ddd:	8b 45 dc             	mov    -0x24(%ebp),%eax
80100de0:	29 d0                	sub    %edx,%eax
80100de2:	83 e8 01             	sub    $0x1,%eax
80100de5:	83 e0 fc             	and    $0xfffffffc,%eax
80100de8:	89 45 dc             	mov    %eax,-0x24(%ebp)
    if(copyout(pgdir, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
80100deb:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100dee:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100df5:	8b 45 0c             	mov    0xc(%ebp),%eax
80100df8:	01 d0                	add    %edx,%eax
80100dfa:	8b 00                	mov    (%eax),%eax
80100dfc:	83 ec 0c             	sub    $0xc,%esp
80100dff:	50                   	push   %eax
80100e00:	e8 0e 45 00 00       	call   80105313 <strlen>
80100e05:	83 c4 10             	add    $0x10,%esp
80100e08:	83 c0 01             	add    $0x1,%eax
80100e0b:	89 c1                	mov    %eax,%ecx
80100e0d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e10:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100e17:	8b 45 0c             	mov    0xc(%ebp),%eax
80100e1a:	01 d0                	add    %edx,%eax
80100e1c:	8b 00                	mov    (%eax),%eax
80100e1e:	51                   	push   %ecx
80100e1f:	50                   	push   %eax
80100e20:	ff 75 dc             	push   -0x24(%ebp)
80100e23:	ff 75 d4             	push   -0x2c(%ebp)
80100e26:	e8 77 74 00 00       	call   801082a2 <copyout>
80100e2b:	83 c4 10             	add    $0x10,%esp
80100e2e:	85 c0                	test   %eax,%eax
80100e30:	0f 88 5b 01 00 00    	js     80100f91 <exec+0x407>
      goto bad;
    ustack[3+argc] = sp;
80100e36:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e39:	8d 50 03             	lea    0x3(%eax),%edx
80100e3c:	8b 45 dc             	mov    -0x24(%ebp),%eax
80100e3f:	89 84 95 3c ff ff ff 	mov    %eax,-0xc4(%ebp,%edx,4)
  for(argc = 0; argv[argc]; argc++) {
80100e46:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80100e4a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e4d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100e54:	8b 45 0c             	mov    0xc(%ebp),%eax
80100e57:	01 d0                	add    %edx,%eax
80100e59:	8b 00                	mov    (%eax),%eax
80100e5b:	85 c0                	test   %eax,%eax
80100e5d:	0f 85 51 ff ff ff    	jne    80100db4 <exec+0x22a>
  }
  ustack[3+argc] = 0;
80100e63:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e66:	83 c0 03             	add    $0x3,%eax
80100e69:	c7 84 85 3c ff ff ff 	movl   $0x0,-0xc4(%ebp,%eax,4)
80100e70:	00 00 00 00 

  ustack[0] = 0xffffffff;  // fake return PC
80100e74:	c7 85 3c ff ff ff ff 	movl   $0xffffffff,-0xc4(%ebp)
80100e7b:	ff ff ff 
  ustack[1] = argc;
80100e7e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e81:	89 85 40 ff ff ff    	mov    %eax,-0xc0(%ebp)
  ustack[2] = sp - (argc+1)*4;  // argv pointer
80100e87:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e8a:	83 c0 01             	add    $0x1,%eax
80100e8d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100e94:	8b 45 dc             	mov    -0x24(%ebp),%eax
80100e97:	29 d0                	sub    %edx,%eax
80100e99:	89 85 44 ff ff ff    	mov    %eax,-0xbc(%ebp)

  sp -= (3+argc+1) * 4;
80100e9f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100ea2:	83 c0 04             	add    $0x4,%eax
80100ea5:	c1 e0 02             	shl    $0x2,%eax
80100ea8:	29 45 dc             	sub    %eax,-0x24(%ebp)
  if(copyout(pgdir, sp, ustack, (3+argc+1)*4) < 0)
80100eab:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100eae:	83 c0 04             	add    $0x4,%eax
80100eb1:	c1 e0 02             	shl    $0x2,%eax
80100eb4:	50                   	push   %eax
80100eb5:	8d 85 3c ff ff ff    	lea    -0xc4(%ebp),%eax
80100ebb:	50                   	push   %eax
80100ebc:	ff 75 dc             	push   -0x24(%ebp)
80100ebf:	ff 75 d4             	push   -0x2c(%ebp)
80100ec2:	e8 db 73 00 00       	call   801082a2 <copyout>
80100ec7:	83 c4 10             	add    $0x10,%esp
80100eca:	85 c0                	test   %eax,%eax
80100ecc:	0f 88 c2 00 00 00    	js     80100f94 <exec+0x40a>
    goto bad;

  // Save program name for debugging.
  for(last=s=path; *s; s++)
80100ed2:	8b 45 08             	mov    0x8(%ebp),%eax
80100ed5:	89 45 f4             	mov    %eax,-0xc(%ebp)
80100ed8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100edb:	89 45 f0             	mov    %eax,-0x10(%ebp)
80100ede:	eb 17                	jmp    80100ef7 <exec+0x36d>
    if(*s == '/')
80100ee0:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100ee3:	0f b6 00             	movzbl (%eax),%eax
80100ee6:	3c 2f                	cmp    $0x2f,%al
80100ee8:	75 09                	jne    80100ef3 <exec+0x369>
      last = s+1;
80100eea:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100eed:	83 c0 01             	add    $0x1,%eax
80100ef0:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(last=s=path; *s; s++)
80100ef3:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100ef7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100efa:	0f b6 00             	movzbl (%eax),%eax
80100efd:	84 c0                	test   %al,%al
80100eff:	75 df                	jne    80100ee0 <exec+0x356>
  safestrcpy(curproc->name, last, sizeof(curproc->name));
80100f01:	8b 45 d0             	mov    -0x30(%ebp),%eax
80100f04:	83 c0 6c             	add    $0x6c,%eax
80100f07:	83 ec 04             	sub    $0x4,%esp
80100f0a:	6a 10                	push   $0x10
80100f0c:	ff 75 f0             	push   -0x10(%ebp)
80100f0f:	50                   	push   %eax
80100f10:	e8 b3 43 00 00       	call   801052c8 <safestrcpy>
80100f15:	83 c4 10             	add    $0x10,%esp

  // Commit to the user image.
  oldpgdir = curproc->pgdir;
80100f18:	8b 45 d0             	mov    -0x30(%ebp),%eax
80100f1b:	8b 40 04             	mov    0x4(%eax),%eax
80100f1e:	89 45 cc             	mov    %eax,-0x34(%ebp)
  curproc->pgdir = pgdir;
80100f21:	8b 45 d0             	mov    -0x30(%ebp),%eax
80100f24:	8b 55 d4             	mov    -0x2c(%ebp),%edx
80100f27:	89 50 04             	mov    %edx,0x4(%eax)
  curproc->sz = sz;
80100f2a:	8b 45 d0             	mov    -0x30(%ebp),%eax
80100f2d:	8b 55 e0             	mov    -0x20(%ebp),%edx
80100f30:	89 10                	mov    %edx,(%eax)
  curproc->tf->eip = elf.entry;  // main
80100f32:	8b 45 d0             	mov    -0x30(%ebp),%eax
80100f35:	8b 40 18             	mov    0x18(%eax),%eax
80100f38:	8b 95 20 ff ff ff    	mov    -0xe0(%ebp),%edx
80100f3e:	89 50 38             	mov    %edx,0x38(%eax)
  curproc->tf->esp = sp;
80100f41:	8b 45 d0             	mov    -0x30(%ebp),%eax
80100f44:	8b 40 18             	mov    0x18(%eax),%eax
80100f47:	8b 55 dc             	mov    -0x24(%ebp),%edx
80100f4a:	89 50 44             	mov    %edx,0x44(%eax)
  switchuvm(curproc);
80100f4d:	83 ec 0c             	sub    $0xc,%esp
80100f50:	ff 75 d0             	push   -0x30(%ebp)
80100f53:	e8 6d 6c 00 00       	call   80107bc5 <switchuvm>
80100f58:	83 c4 10             	add    $0x10,%esp
  freevm(oldpgdir);
80100f5b:	83 ec 0c             	sub    $0xc,%esp
80100f5e:	ff 75 cc             	push   -0x34(%ebp)
80100f61:	e8 04 71 00 00       	call   8010806a <freevm>
80100f66:	83 c4 10             	add    $0x10,%esp
  return 0;
80100f69:	b8 00 00 00 00       	mov    $0x0,%eax
80100f6e:	eb 57                	jmp    80100fc7 <exec+0x43d>
    goto bad;
80100f70:	90                   	nop
80100f71:	eb 22                	jmp    80100f95 <exec+0x40b>
    goto bad;
80100f73:	90                   	nop
80100f74:	eb 1f                	jmp    80100f95 <exec+0x40b>
    goto bad;
80100f76:	90                   	nop
80100f77:	eb 1c                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f79:	90                   	nop
80100f7a:	eb 19                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f7c:	90                   	nop
80100f7d:	eb 16                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f7f:	90                   	nop
80100f80:	eb 13                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f82:	90                   	nop
80100f83:	eb 10                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f85:	90                   	nop
80100f86:	eb 0d                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f88:	90                   	nop
80100f89:	eb 0a                	jmp    80100f95 <exec+0x40b>
    goto bad;
80100f8b:	90                   	nop
80100f8c:	eb 07                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f8e:	90                   	nop
80100f8f:	eb 04                	jmp    80100f95 <exec+0x40b>
      goto bad;
80100f91:	90                   	nop
80100f92:	eb 01                	jmp    80100f95 <exec+0x40b>
    goto bad;
80100f94:	90                   	nop

 bad:
  if(pgdir)
80100f95:	83 7d d4 00          	cmpl   $0x0,-0x2c(%ebp)
80100f99:	74 0e                	je     80100fa9 <exec+0x41f>
    freevm(pgdir);
80100f9b:	83 ec 0c             	sub    $0xc,%esp
80100f9e:	ff 75 d4             	push   -0x2c(%ebp)
80100fa1:	e8 c4 70 00 00       	call   8010806a <freevm>
80100fa6:	83 c4 10             	add    $0x10,%esp
  if(ip){
80100fa9:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
80100fad:	74 13                	je     80100fc2 <exec+0x438>
    iunlockput(ip);
80100faf:	83 ec 0c             	sub    $0xc,%esp
80100fb2:	ff 75 d8             	push   -0x28(%ebp)
80100fb5:	e8 69 0c 00 00       	call   80101c23 <iunlockput>
80100fba:	83 c4 10             	add    $0x10,%esp
    end_op();
80100fbd:	e8 ea 25 00 00       	call   801035ac <end_op>
  }
  return -1;
80100fc2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80100fc7:	c9                   	leave
80100fc8:	c3                   	ret

80100fc9 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
80100fc9:	55                   	push   %ebp
80100fca:	89 e5                	mov    %esp,%ebp
80100fcc:	83 ec 08             	sub    $0x8,%esp
  initlock(&ftable.lock, "ftable");
80100fcf:	83 ec 08             	sub    $0x8,%esp
80100fd2:	68 41 a7 10 80       	push   $0x8010a741
80100fd7:	68 a0 4a 11 80       	push   $0x80114aa0
80100fdc:	e8 4c 3e 00 00       	call   80104e2d <initlock>
80100fe1:	83 c4 10             	add    $0x10,%esp
}
80100fe4:	90                   	nop
80100fe5:	c9                   	leave
80100fe6:	c3                   	ret

80100fe7 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
80100fe7:	55                   	push   %ebp
80100fe8:	89 e5                	mov    %esp,%ebp
80100fea:	83 ec 18             	sub    $0x18,%esp
  struct file *f;

  acquire(&ftable.lock);
80100fed:	83 ec 0c             	sub    $0xc,%esp
80100ff0:	68 a0 4a 11 80       	push   $0x80114aa0
80100ff5:	e8 55 3e 00 00       	call   80104e4f <acquire>
80100ffa:	83 c4 10             	add    $0x10,%esp
  for(f = ftable.file; f < ftable.file + NFILE; f++){
80100ffd:	c7 45 f4 d4 4a 11 80 	movl   $0x80114ad4,-0xc(%ebp)
80101004:	eb 2d                	jmp    80101033 <filealloc+0x4c>
    if(f->ref == 0){
80101006:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101009:	8b 40 04             	mov    0x4(%eax),%eax
8010100c:	85 c0                	test   %eax,%eax
8010100e:	75 1f                	jne    8010102f <filealloc+0x48>
      f->ref = 1;
80101010:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101013:	c7 40 04 01 00 00 00 	movl   $0x1,0x4(%eax)
      release(&ftable.lock);
8010101a:	83 ec 0c             	sub    $0xc,%esp
8010101d:	68 a0 4a 11 80       	push   $0x80114aa0
80101022:	e8 96 3e 00 00       	call   80104ebd <release>
80101027:	83 c4 10             	add    $0x10,%esp
      return f;
8010102a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010102d:	eb 23                	jmp    80101052 <filealloc+0x6b>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
8010102f:	83 45 f4 18          	addl   $0x18,-0xc(%ebp)
80101033:	b8 34 54 11 80       	mov    $0x80115434,%eax
80101038:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010103b:	72 c9                	jb     80101006 <filealloc+0x1f>
    }
  }
  release(&ftable.lock);
8010103d:	83 ec 0c             	sub    $0xc,%esp
80101040:	68 a0 4a 11 80       	push   $0x80114aa0
80101045:	e8 73 3e 00 00       	call   80104ebd <release>
8010104a:	83 c4 10             	add    $0x10,%esp
  return 0;
8010104d:	b8 00 00 00 00       	mov    $0x0,%eax
}
80101052:	c9                   	leave
80101053:	c3                   	ret

80101054 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
80101054:	55                   	push   %ebp
80101055:	89 e5                	mov    %esp,%ebp
80101057:	83 ec 08             	sub    $0x8,%esp
  acquire(&ftable.lock);
8010105a:	83 ec 0c             	sub    $0xc,%esp
8010105d:	68 a0 4a 11 80       	push   $0x80114aa0
80101062:	e8 e8 3d 00 00       	call   80104e4f <acquire>
80101067:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
8010106a:	8b 45 08             	mov    0x8(%ebp),%eax
8010106d:	8b 40 04             	mov    0x4(%eax),%eax
80101070:	85 c0                	test   %eax,%eax
80101072:	7f 0d                	jg     80101081 <filedup+0x2d>
    panic("filedup");
80101074:	83 ec 0c             	sub    $0xc,%esp
80101077:	68 48 a7 10 80       	push   $0x8010a748
8010107c:	e8 28 f5 ff ff       	call   801005a9 <panic>
  f->ref++;
80101081:	8b 45 08             	mov    0x8(%ebp),%eax
80101084:	8b 40 04             	mov    0x4(%eax),%eax
80101087:	8d 50 01             	lea    0x1(%eax),%edx
8010108a:	8b 45 08             	mov    0x8(%ebp),%eax
8010108d:	89 50 04             	mov    %edx,0x4(%eax)
  release(&ftable.lock);
80101090:	83 ec 0c             	sub    $0xc,%esp
80101093:	68 a0 4a 11 80       	push   $0x80114aa0
80101098:	e8 20 3e 00 00       	call   80104ebd <release>
8010109d:	83 c4 10             	add    $0x10,%esp
  return f;
801010a0:	8b 45 08             	mov    0x8(%ebp),%eax
}
801010a3:	c9                   	leave
801010a4:	c3                   	ret

801010a5 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
801010a5:	55                   	push   %ebp
801010a6:	89 e5                	mov    %esp,%ebp
801010a8:	83 ec 28             	sub    $0x28,%esp
  struct file ff;

  acquire(&ftable.lock);
801010ab:	83 ec 0c             	sub    $0xc,%esp
801010ae:	68 a0 4a 11 80       	push   $0x80114aa0
801010b3:	e8 97 3d 00 00       	call   80104e4f <acquire>
801010b8:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
801010bb:	8b 45 08             	mov    0x8(%ebp),%eax
801010be:	8b 40 04             	mov    0x4(%eax),%eax
801010c1:	85 c0                	test   %eax,%eax
801010c3:	7f 0d                	jg     801010d2 <fileclose+0x2d>
    panic("fileclose");
801010c5:	83 ec 0c             	sub    $0xc,%esp
801010c8:	68 50 a7 10 80       	push   $0x8010a750
801010cd:	e8 d7 f4 ff ff       	call   801005a9 <panic>
  if(--f->ref > 0){
801010d2:	8b 45 08             	mov    0x8(%ebp),%eax
801010d5:	8b 40 04             	mov    0x4(%eax),%eax
801010d8:	8d 50 ff             	lea    -0x1(%eax),%edx
801010db:	8b 45 08             	mov    0x8(%ebp),%eax
801010de:	89 50 04             	mov    %edx,0x4(%eax)
801010e1:	8b 45 08             	mov    0x8(%ebp),%eax
801010e4:	8b 40 04             	mov    0x4(%eax),%eax
801010e7:	85 c0                	test   %eax,%eax
801010e9:	7e 15                	jle    80101100 <fileclose+0x5b>
    release(&ftable.lock);
801010eb:	83 ec 0c             	sub    $0xc,%esp
801010ee:	68 a0 4a 11 80       	push   $0x80114aa0
801010f3:	e8 c5 3d 00 00       	call   80104ebd <release>
801010f8:	83 c4 10             	add    $0x10,%esp
801010fb:	e9 8b 00 00 00       	jmp    8010118b <fileclose+0xe6>
    return;
  }
  ff = *f;
80101100:	8b 45 08             	mov    0x8(%ebp),%eax
80101103:	8b 10                	mov    (%eax),%edx
80101105:	89 55 e0             	mov    %edx,-0x20(%ebp)
80101108:	8b 50 04             	mov    0x4(%eax),%edx
8010110b:	89 55 e4             	mov    %edx,-0x1c(%ebp)
8010110e:	8b 50 08             	mov    0x8(%eax),%edx
80101111:	89 55 e8             	mov    %edx,-0x18(%ebp)
80101114:	8b 50 0c             	mov    0xc(%eax),%edx
80101117:	89 55 ec             	mov    %edx,-0x14(%ebp)
8010111a:	8b 50 10             	mov    0x10(%eax),%edx
8010111d:	89 55 f0             	mov    %edx,-0x10(%ebp)
80101120:	8b 40 14             	mov    0x14(%eax),%eax
80101123:	89 45 f4             	mov    %eax,-0xc(%ebp)
  f->ref = 0;
80101126:	8b 45 08             	mov    0x8(%ebp),%eax
80101129:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
  f->type = FD_NONE;
80101130:	8b 45 08             	mov    0x8(%ebp),%eax
80101133:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  release(&ftable.lock);
80101139:	83 ec 0c             	sub    $0xc,%esp
8010113c:	68 a0 4a 11 80       	push   $0x80114aa0
80101141:	e8 77 3d 00 00       	call   80104ebd <release>
80101146:	83 c4 10             	add    $0x10,%esp

  if(ff.type == FD_PIPE)
80101149:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010114c:	83 f8 01             	cmp    $0x1,%eax
8010114f:	75 19                	jne    8010116a <fileclose+0xc5>
    pipeclose(ff.pipe, ff.writable);
80101151:	0f b6 45 e9          	movzbl -0x17(%ebp),%eax
80101155:	0f be d0             	movsbl %al,%edx
80101158:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010115b:	83 ec 08             	sub    $0x8,%esp
8010115e:	52                   	push   %edx
8010115f:	50                   	push   %eax
80101160:	e8 3c 2a 00 00       	call   80103ba1 <pipeclose>
80101165:	83 c4 10             	add    $0x10,%esp
80101168:	eb 21                	jmp    8010118b <fileclose+0xe6>
  else if(ff.type == FD_INODE){
8010116a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010116d:	83 f8 02             	cmp    $0x2,%eax
80101170:	75 19                	jne    8010118b <fileclose+0xe6>
    begin_op();
80101172:	e8 a9 23 00 00       	call   80103520 <begin_op>
    iput(ff.ip);
80101177:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010117a:	83 ec 0c             	sub    $0xc,%esp
8010117d:	50                   	push   %eax
8010117e:	e8 d0 09 00 00       	call   80101b53 <iput>
80101183:	83 c4 10             	add    $0x10,%esp
    end_op();
80101186:	e8 21 24 00 00       	call   801035ac <end_op>
  }
}
8010118b:	c9                   	leave
8010118c:	c3                   	ret

8010118d <filestat>:

// Get metadata about file f.
int
filestat(struct file *f, struct stat *st)
{
8010118d:	55                   	push   %ebp
8010118e:	89 e5                	mov    %esp,%ebp
80101190:	83 ec 08             	sub    $0x8,%esp
  if(f->type == FD_INODE){
80101193:	8b 45 08             	mov    0x8(%ebp),%eax
80101196:	8b 00                	mov    (%eax),%eax
80101198:	83 f8 02             	cmp    $0x2,%eax
8010119b:	75 40                	jne    801011dd <filestat+0x50>
    ilock(f->ip);
8010119d:	8b 45 08             	mov    0x8(%ebp),%eax
801011a0:	8b 40 10             	mov    0x10(%eax),%eax
801011a3:	83 ec 0c             	sub    $0xc,%esp
801011a6:	50                   	push   %eax
801011a7:	e8 46 08 00 00       	call   801019f2 <ilock>
801011ac:	83 c4 10             	add    $0x10,%esp
    stati(f->ip, st);
801011af:	8b 45 08             	mov    0x8(%ebp),%eax
801011b2:	8b 40 10             	mov    0x10(%eax),%eax
801011b5:	83 ec 08             	sub    $0x8,%esp
801011b8:	ff 75 0c             	push   0xc(%ebp)
801011bb:	50                   	push   %eax
801011bc:	e8 d7 0c 00 00       	call   80101e98 <stati>
801011c1:	83 c4 10             	add    $0x10,%esp
    iunlock(f->ip);
801011c4:	8b 45 08             	mov    0x8(%ebp),%eax
801011c7:	8b 40 10             	mov    0x10(%eax),%eax
801011ca:	83 ec 0c             	sub    $0xc,%esp
801011cd:	50                   	push   %eax
801011ce:	e8 32 09 00 00       	call   80101b05 <iunlock>
801011d3:	83 c4 10             	add    $0x10,%esp
    return 0;
801011d6:	b8 00 00 00 00       	mov    $0x0,%eax
801011db:	eb 05                	jmp    801011e2 <filestat+0x55>
  }
  return -1;
801011dd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801011e2:	c9                   	leave
801011e3:	c3                   	ret

801011e4 <fileread>:

// Read from file f.
int
fileread(struct file *f, char *addr, int n)
{
801011e4:	55                   	push   %ebp
801011e5:	89 e5                	mov    %esp,%ebp
801011e7:	83 ec 18             	sub    $0x18,%esp
  int r;

  if(f->readable == 0)
801011ea:	8b 45 08             	mov    0x8(%ebp),%eax
801011ed:	0f b6 40 08          	movzbl 0x8(%eax),%eax
801011f1:	84 c0                	test   %al,%al
801011f3:	75 0a                	jne    801011ff <fileread+0x1b>
    return -1;
801011f5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801011fa:	e9 9b 00 00 00       	jmp    8010129a <fileread+0xb6>
  if(f->type == FD_PIPE)
801011ff:	8b 45 08             	mov    0x8(%ebp),%eax
80101202:	8b 00                	mov    (%eax),%eax
80101204:	83 f8 01             	cmp    $0x1,%eax
80101207:	75 1a                	jne    80101223 <fileread+0x3f>
    return piperead(f->pipe, addr, n);
80101209:	8b 45 08             	mov    0x8(%ebp),%eax
8010120c:	8b 40 0c             	mov    0xc(%eax),%eax
8010120f:	83 ec 04             	sub    $0x4,%esp
80101212:	ff 75 10             	push   0x10(%ebp)
80101215:	ff 75 0c             	push   0xc(%ebp)
80101218:	50                   	push   %eax
80101219:	e8 30 2b 00 00       	call   80103d4e <piperead>
8010121e:	83 c4 10             	add    $0x10,%esp
80101221:	eb 77                	jmp    8010129a <fileread+0xb6>
  if(f->type == FD_INODE){
80101223:	8b 45 08             	mov    0x8(%ebp),%eax
80101226:	8b 00                	mov    (%eax),%eax
80101228:	83 f8 02             	cmp    $0x2,%eax
8010122b:	75 60                	jne    8010128d <fileread+0xa9>
    ilock(f->ip);
8010122d:	8b 45 08             	mov    0x8(%ebp),%eax
80101230:	8b 40 10             	mov    0x10(%eax),%eax
80101233:	83 ec 0c             	sub    $0xc,%esp
80101236:	50                   	push   %eax
80101237:	e8 b6 07 00 00       	call   801019f2 <ilock>
8010123c:	83 c4 10             	add    $0x10,%esp
    if((r = readi(f->ip, addr, f->off, n)) > 0)
8010123f:	8b 4d 10             	mov    0x10(%ebp),%ecx
80101242:	8b 45 08             	mov    0x8(%ebp),%eax
80101245:	8b 50 14             	mov    0x14(%eax),%edx
80101248:	8b 45 08             	mov    0x8(%ebp),%eax
8010124b:	8b 40 10             	mov    0x10(%eax),%eax
8010124e:	51                   	push   %ecx
8010124f:	52                   	push   %edx
80101250:	ff 75 0c             	push   0xc(%ebp)
80101253:	50                   	push   %eax
80101254:	e8 85 0c 00 00       	call   80101ede <readi>
80101259:	83 c4 10             	add    $0x10,%esp
8010125c:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010125f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101263:	7e 11                	jle    80101276 <fileread+0x92>
      f->off += r;
80101265:	8b 45 08             	mov    0x8(%ebp),%eax
80101268:	8b 50 14             	mov    0x14(%eax),%edx
8010126b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010126e:	01 c2                	add    %eax,%edx
80101270:	8b 45 08             	mov    0x8(%ebp),%eax
80101273:	89 50 14             	mov    %edx,0x14(%eax)
    iunlock(f->ip);
80101276:	8b 45 08             	mov    0x8(%ebp),%eax
80101279:	8b 40 10             	mov    0x10(%eax),%eax
8010127c:	83 ec 0c             	sub    $0xc,%esp
8010127f:	50                   	push   %eax
80101280:	e8 80 08 00 00       	call   80101b05 <iunlock>
80101285:	83 c4 10             	add    $0x10,%esp
    return r;
80101288:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010128b:	eb 0d                	jmp    8010129a <fileread+0xb6>
  }
  panic("fileread");
8010128d:	83 ec 0c             	sub    $0xc,%esp
80101290:	68 5a a7 10 80       	push   $0x8010a75a
80101295:	e8 0f f3 ff ff       	call   801005a9 <panic>
}
8010129a:	c9                   	leave
8010129b:	c3                   	ret

8010129c <filewrite>:

//PAGEBREAK!
// Write to file f.
int
filewrite(struct file *f, char *addr, int n)
{
8010129c:	55                   	push   %ebp
8010129d:	89 e5                	mov    %esp,%ebp
8010129f:	53                   	push   %ebx
801012a0:	83 ec 14             	sub    $0x14,%esp
  int r;

  if(f->writable == 0)
801012a3:	8b 45 08             	mov    0x8(%ebp),%eax
801012a6:	0f b6 40 09          	movzbl 0x9(%eax),%eax
801012aa:	84 c0                	test   %al,%al
801012ac:	75 0a                	jne    801012b8 <filewrite+0x1c>
    return -1;
801012ae:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801012b3:	e9 1b 01 00 00       	jmp    801013d3 <filewrite+0x137>
  if(f->type == FD_PIPE)
801012b8:	8b 45 08             	mov    0x8(%ebp),%eax
801012bb:	8b 00                	mov    (%eax),%eax
801012bd:	83 f8 01             	cmp    $0x1,%eax
801012c0:	75 1d                	jne    801012df <filewrite+0x43>
    return pipewrite(f->pipe, addr, n);
801012c2:	8b 45 08             	mov    0x8(%ebp),%eax
801012c5:	8b 40 0c             	mov    0xc(%eax),%eax
801012c8:	83 ec 04             	sub    $0x4,%esp
801012cb:	ff 75 10             	push   0x10(%ebp)
801012ce:	ff 75 0c             	push   0xc(%ebp)
801012d1:	50                   	push   %eax
801012d2:	e8 75 29 00 00       	call   80103c4c <pipewrite>
801012d7:	83 c4 10             	add    $0x10,%esp
801012da:	e9 f4 00 00 00       	jmp    801013d3 <filewrite+0x137>
  if(f->type == FD_INODE){
801012df:	8b 45 08             	mov    0x8(%ebp),%eax
801012e2:	8b 00                	mov    (%eax),%eax
801012e4:	83 f8 02             	cmp    $0x2,%eax
801012e7:	0f 85 d9 00 00 00    	jne    801013c6 <filewrite+0x12a>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * 512;
801012ed:	c7 45 ec 00 06 00 00 	movl   $0x600,-0x14(%ebp)
    int i = 0;
801012f4:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    while(i < n){
801012fb:	e9 a3 00 00 00       	jmp    801013a3 <filewrite+0x107>
      int n1 = n - i;
80101300:	8b 45 10             	mov    0x10(%ebp),%eax
80101303:	2b 45 f4             	sub    -0xc(%ebp),%eax
80101306:	89 45 f0             	mov    %eax,-0x10(%ebp)
      if(n1 > max)
80101309:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010130c:	3b 45 ec             	cmp    -0x14(%ebp),%eax
8010130f:	7e 06                	jle    80101317 <filewrite+0x7b>
        n1 = max;
80101311:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101314:	89 45 f0             	mov    %eax,-0x10(%ebp)

      begin_op();
80101317:	e8 04 22 00 00       	call   80103520 <begin_op>
      ilock(f->ip);
8010131c:	8b 45 08             	mov    0x8(%ebp),%eax
8010131f:	8b 40 10             	mov    0x10(%eax),%eax
80101322:	83 ec 0c             	sub    $0xc,%esp
80101325:	50                   	push   %eax
80101326:	e8 c7 06 00 00       	call   801019f2 <ilock>
8010132b:	83 c4 10             	add    $0x10,%esp
      if ((r = writei(f->ip, addr + i, f->off, n1)) > 0)
8010132e:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80101331:	8b 45 08             	mov    0x8(%ebp),%eax
80101334:	8b 50 14             	mov    0x14(%eax),%edx
80101337:	8b 5d f4             	mov    -0xc(%ebp),%ebx
8010133a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010133d:	01 c3                	add    %eax,%ebx
8010133f:	8b 45 08             	mov    0x8(%ebp),%eax
80101342:	8b 40 10             	mov    0x10(%eax),%eax
80101345:	51                   	push   %ecx
80101346:	52                   	push   %edx
80101347:	53                   	push   %ebx
80101348:	50                   	push   %eax
80101349:	e8 e5 0c 00 00       	call   80102033 <writei>
8010134e:	83 c4 10             	add    $0x10,%esp
80101351:	89 45 e8             	mov    %eax,-0x18(%ebp)
80101354:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80101358:	7e 11                	jle    8010136b <filewrite+0xcf>
        f->off += r;
8010135a:	8b 45 08             	mov    0x8(%ebp),%eax
8010135d:	8b 50 14             	mov    0x14(%eax),%edx
80101360:	8b 45 e8             	mov    -0x18(%ebp),%eax
80101363:	01 c2                	add    %eax,%edx
80101365:	8b 45 08             	mov    0x8(%ebp),%eax
80101368:	89 50 14             	mov    %edx,0x14(%eax)
      iunlock(f->ip);
8010136b:	8b 45 08             	mov    0x8(%ebp),%eax
8010136e:	8b 40 10             	mov    0x10(%eax),%eax
80101371:	83 ec 0c             	sub    $0xc,%esp
80101374:	50                   	push   %eax
80101375:	e8 8b 07 00 00       	call   80101b05 <iunlock>
8010137a:	83 c4 10             	add    $0x10,%esp
      end_op();
8010137d:	e8 2a 22 00 00       	call   801035ac <end_op>

      if(r < 0)
80101382:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80101386:	78 29                	js     801013b1 <filewrite+0x115>
        break;
      if(r != n1)
80101388:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010138b:	3b 45 f0             	cmp    -0x10(%ebp),%eax
8010138e:	74 0d                	je     8010139d <filewrite+0x101>
        panic("short filewrite");
80101390:	83 ec 0c             	sub    $0xc,%esp
80101393:	68 63 a7 10 80       	push   $0x8010a763
80101398:	e8 0c f2 ff ff       	call   801005a9 <panic>
      i += r;
8010139d:	8b 45 e8             	mov    -0x18(%ebp),%eax
801013a0:	01 45 f4             	add    %eax,-0xc(%ebp)
    while(i < n){
801013a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801013a6:	3b 45 10             	cmp    0x10(%ebp),%eax
801013a9:	0f 8c 51 ff ff ff    	jl     80101300 <filewrite+0x64>
801013af:	eb 01                	jmp    801013b2 <filewrite+0x116>
        break;
801013b1:	90                   	nop
    }
    return i == n ? n : -1;
801013b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801013b5:	3b 45 10             	cmp    0x10(%ebp),%eax
801013b8:	75 05                	jne    801013bf <filewrite+0x123>
801013ba:	8b 45 10             	mov    0x10(%ebp),%eax
801013bd:	eb 14                	jmp    801013d3 <filewrite+0x137>
801013bf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801013c4:	eb 0d                	jmp    801013d3 <filewrite+0x137>
  }
  panic("filewrite");
801013c6:	83 ec 0c             	sub    $0xc,%esp
801013c9:	68 73 a7 10 80       	push   $0x8010a773
801013ce:	e8 d6 f1 ff ff       	call   801005a9 <panic>
}
801013d3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801013d6:	c9                   	leave
801013d7:	c3                   	ret

801013d8 <readsb>:
struct superblock sb; 

// Read the super block.
void
readsb(int dev, struct superblock *sb)
{
801013d8:	55                   	push   %ebp
801013d9:	89 e5                	mov    %esp,%ebp
801013db:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;

  bp = bread(dev, 1);
801013de:	8b 45 08             	mov    0x8(%ebp),%eax
801013e1:	83 ec 08             	sub    $0x8,%esp
801013e4:	6a 01                	push   $0x1
801013e6:	50                   	push   %eax
801013e7:	e8 15 ee ff ff       	call   80100201 <bread>
801013ec:	83 c4 10             	add    $0x10,%esp
801013ef:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memmove(sb, bp->data, sizeof(*sb));
801013f2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801013f5:	83 c0 5c             	add    $0x5c,%eax
801013f8:	83 ec 04             	sub    $0x4,%esp
801013fb:	6a 1c                	push   $0x1c
801013fd:	50                   	push   %eax
801013fe:	ff 75 0c             	push   0xc(%ebp)
80101401:	e8 7e 3d 00 00       	call   80105184 <memmove>
80101406:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
80101409:	83 ec 0c             	sub    $0xc,%esp
8010140c:	ff 75 f4             	push   -0xc(%ebp)
8010140f:	e8 6f ee ff ff       	call   80100283 <brelse>
80101414:	83 c4 10             	add    $0x10,%esp
}
80101417:	90                   	nop
80101418:	c9                   	leave
80101419:	c3                   	ret

8010141a <bzero>:

// Zero a block.
static void
bzero(int dev, int bno)
{
8010141a:	55                   	push   %ebp
8010141b:	89 e5                	mov    %esp,%ebp
8010141d:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;

  bp = bread(dev, bno);
80101420:	8b 55 0c             	mov    0xc(%ebp),%edx
80101423:	8b 45 08             	mov    0x8(%ebp),%eax
80101426:	83 ec 08             	sub    $0x8,%esp
80101429:	52                   	push   %edx
8010142a:	50                   	push   %eax
8010142b:	e8 d1 ed ff ff       	call   80100201 <bread>
80101430:	83 c4 10             	add    $0x10,%esp
80101433:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(bp->data, 0, BSIZE);
80101436:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101439:	83 c0 5c             	add    $0x5c,%eax
8010143c:	83 ec 04             	sub    $0x4,%esp
8010143f:	68 00 02 00 00       	push   $0x200
80101444:	6a 00                	push   $0x0
80101446:	50                   	push   %eax
80101447:	e8 79 3c 00 00       	call   801050c5 <memset>
8010144c:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
8010144f:	83 ec 0c             	sub    $0xc,%esp
80101452:	ff 75 f4             	push   -0xc(%ebp)
80101455:	e8 ff 22 00 00       	call   80103759 <log_write>
8010145a:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
8010145d:	83 ec 0c             	sub    $0xc,%esp
80101460:	ff 75 f4             	push   -0xc(%ebp)
80101463:	e8 1b ee ff ff       	call   80100283 <brelse>
80101468:	83 c4 10             	add    $0x10,%esp
}
8010146b:	90                   	nop
8010146c:	c9                   	leave
8010146d:	c3                   	ret

8010146e <balloc>:
// Blocks.

// Allocate a zeroed disk block.
static uint
balloc(uint dev)
{
8010146e:	55                   	push   %ebp
8010146f:	89 e5                	mov    %esp,%ebp
80101471:	83 ec 18             	sub    $0x18,%esp
  int b, bi, m;
  struct buf *bp;

  bp = 0;
80101474:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(b = 0; b < sb.size; b += BPB){
8010147b:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80101482:	e9 0b 01 00 00       	jmp    80101592 <balloc+0x124>
    bp = bread(dev, BBLOCK(b, sb));
80101487:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010148a:	8d 90 ff 0f 00 00    	lea    0xfff(%eax),%edx
80101490:	85 c0                	test   %eax,%eax
80101492:	0f 48 c2             	cmovs  %edx,%eax
80101495:	c1 f8 0c             	sar    $0xc,%eax
80101498:	89 c2                	mov    %eax,%edx
8010149a:	a1 58 54 11 80       	mov    0x80115458,%eax
8010149f:	01 d0                	add    %edx,%eax
801014a1:	83 ec 08             	sub    $0x8,%esp
801014a4:	50                   	push   %eax
801014a5:	ff 75 08             	push   0x8(%ebp)
801014a8:	e8 54 ed ff ff       	call   80100201 <bread>
801014ad:	83 c4 10             	add    $0x10,%esp
801014b0:	89 45 ec             	mov    %eax,-0x14(%ebp)
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
801014b3:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801014ba:	e9 9e 00 00 00       	jmp    8010155d <balloc+0xef>
      m = 1 << (bi % 8);
801014bf:	8b 45 f0             	mov    -0x10(%ebp),%eax
801014c2:	83 e0 07             	and    $0x7,%eax
801014c5:	ba 01 00 00 00       	mov    $0x1,%edx
801014ca:	89 c1                	mov    %eax,%ecx
801014cc:	d3 e2                	shl    %cl,%edx
801014ce:	89 d0                	mov    %edx,%eax
801014d0:	89 45 e8             	mov    %eax,-0x18(%ebp)
      if((bp->data[bi/8] & m) == 0){  // Is block free?
801014d3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801014d6:	8d 50 07             	lea    0x7(%eax),%edx
801014d9:	85 c0                	test   %eax,%eax
801014db:	0f 48 c2             	cmovs  %edx,%eax
801014de:	c1 f8 03             	sar    $0x3,%eax
801014e1:	89 c2                	mov    %eax,%edx
801014e3:	8b 45 ec             	mov    -0x14(%ebp),%eax
801014e6:	0f b6 44 10 5c       	movzbl 0x5c(%eax,%edx,1),%eax
801014eb:	0f b6 c0             	movzbl %al,%eax
801014ee:	23 45 e8             	and    -0x18(%ebp),%eax
801014f1:	85 c0                	test   %eax,%eax
801014f3:	75 64                	jne    80101559 <balloc+0xeb>
        bp->data[bi/8] |= m;  // Mark block in use.
801014f5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801014f8:	8d 50 07             	lea    0x7(%eax),%edx
801014fb:	85 c0                	test   %eax,%eax
801014fd:	0f 48 c2             	cmovs  %edx,%eax
80101500:	c1 f8 03             	sar    $0x3,%eax
80101503:	8b 55 ec             	mov    -0x14(%ebp),%edx
80101506:	0f b6 54 02 5c       	movzbl 0x5c(%edx,%eax,1),%edx
8010150b:	89 d1                	mov    %edx,%ecx
8010150d:	8b 55 e8             	mov    -0x18(%ebp),%edx
80101510:	09 ca                	or     %ecx,%edx
80101512:	89 d1                	mov    %edx,%ecx
80101514:	8b 55 ec             	mov    -0x14(%ebp),%edx
80101517:	88 4c 02 5c          	mov    %cl,0x5c(%edx,%eax,1)
        log_write(bp);
8010151b:	83 ec 0c             	sub    $0xc,%esp
8010151e:	ff 75 ec             	push   -0x14(%ebp)
80101521:	e8 33 22 00 00       	call   80103759 <log_write>
80101526:	83 c4 10             	add    $0x10,%esp
        brelse(bp);
80101529:	83 ec 0c             	sub    $0xc,%esp
8010152c:	ff 75 ec             	push   -0x14(%ebp)
8010152f:	e8 4f ed ff ff       	call   80100283 <brelse>
80101534:	83 c4 10             	add    $0x10,%esp
        bzero(dev, b + bi);
80101537:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010153a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010153d:	01 c2                	add    %eax,%edx
8010153f:	8b 45 08             	mov    0x8(%ebp),%eax
80101542:	83 ec 08             	sub    $0x8,%esp
80101545:	52                   	push   %edx
80101546:	50                   	push   %eax
80101547:	e8 ce fe ff ff       	call   8010141a <bzero>
8010154c:	83 c4 10             	add    $0x10,%esp
        return b + bi;
8010154f:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101552:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101555:	01 d0                	add    %edx,%eax
80101557:	eb 56                	jmp    801015af <balloc+0x141>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
80101559:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
8010155d:	81 7d f0 ff 0f 00 00 	cmpl   $0xfff,-0x10(%ebp)
80101564:	7f 17                	jg     8010157d <balloc+0x10f>
80101566:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101569:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010156c:	01 d0                	add    %edx,%eax
8010156e:	89 c2                	mov    %eax,%edx
80101570:	a1 40 54 11 80       	mov    0x80115440,%eax
80101575:	39 c2                	cmp    %eax,%edx
80101577:	0f 82 42 ff ff ff    	jb     801014bf <balloc+0x51>
      }
    }
    brelse(bp);
8010157d:	83 ec 0c             	sub    $0xc,%esp
80101580:	ff 75 ec             	push   -0x14(%ebp)
80101583:	e8 fb ec ff ff       	call   80100283 <brelse>
80101588:	83 c4 10             	add    $0x10,%esp
  for(b = 0; b < sb.size; b += BPB){
8010158b:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80101592:	a1 40 54 11 80       	mov    0x80115440,%eax
80101597:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010159a:	39 c2                	cmp    %eax,%edx
8010159c:	0f 82 e5 fe ff ff    	jb     80101487 <balloc+0x19>
  }
  panic("balloc: out of blocks");
801015a2:	83 ec 0c             	sub    $0xc,%esp
801015a5:	68 80 a7 10 80       	push   $0x8010a780
801015aa:	e8 fa ef ff ff       	call   801005a9 <panic>
}
801015af:	c9                   	leave
801015b0:	c3                   	ret

801015b1 <bfree>:

// Free a disk block.
static void
bfree(int dev, uint b)
{
801015b1:	55                   	push   %ebp
801015b2:	89 e5                	mov    %esp,%ebp
801015b4:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  int bi, m;

  readsb(dev, &sb);
801015b7:	83 ec 08             	sub    $0x8,%esp
801015ba:	68 40 54 11 80       	push   $0x80115440
801015bf:	ff 75 08             	push   0x8(%ebp)
801015c2:	e8 11 fe ff ff       	call   801013d8 <readsb>
801015c7:	83 c4 10             	add    $0x10,%esp
  bp = bread(dev, BBLOCK(b, sb));
801015ca:	8b 45 0c             	mov    0xc(%ebp),%eax
801015cd:	c1 e8 0c             	shr    $0xc,%eax
801015d0:	89 c2                	mov    %eax,%edx
801015d2:	a1 58 54 11 80       	mov    0x80115458,%eax
801015d7:	01 c2                	add    %eax,%edx
801015d9:	8b 45 08             	mov    0x8(%ebp),%eax
801015dc:	83 ec 08             	sub    $0x8,%esp
801015df:	52                   	push   %edx
801015e0:	50                   	push   %eax
801015e1:	e8 1b ec ff ff       	call   80100201 <bread>
801015e6:	83 c4 10             	add    $0x10,%esp
801015e9:	89 45 f4             	mov    %eax,-0xc(%ebp)
  bi = b % BPB;
801015ec:	8b 45 0c             	mov    0xc(%ebp),%eax
801015ef:	25 ff 0f 00 00       	and    $0xfff,%eax
801015f4:	89 45 f0             	mov    %eax,-0x10(%ebp)
  m = 1 << (bi % 8);
801015f7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801015fa:	83 e0 07             	and    $0x7,%eax
801015fd:	ba 01 00 00 00       	mov    $0x1,%edx
80101602:	89 c1                	mov    %eax,%ecx
80101604:	d3 e2                	shl    %cl,%edx
80101606:	89 d0                	mov    %edx,%eax
80101608:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((bp->data[bi/8] & m) == 0)
8010160b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010160e:	8d 50 07             	lea    0x7(%eax),%edx
80101611:	85 c0                	test   %eax,%eax
80101613:	0f 48 c2             	cmovs  %edx,%eax
80101616:	c1 f8 03             	sar    $0x3,%eax
80101619:	89 c2                	mov    %eax,%edx
8010161b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010161e:	0f b6 44 10 5c       	movzbl 0x5c(%eax,%edx,1),%eax
80101623:	0f b6 c0             	movzbl %al,%eax
80101626:	23 45 ec             	and    -0x14(%ebp),%eax
80101629:	85 c0                	test   %eax,%eax
8010162b:	75 0d                	jne    8010163a <bfree+0x89>
    panic("freeing free block");
8010162d:	83 ec 0c             	sub    $0xc,%esp
80101630:	68 96 a7 10 80       	push   $0x8010a796
80101635:	e8 6f ef ff ff       	call   801005a9 <panic>
  bp->data[bi/8] &= ~m;
8010163a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010163d:	8d 50 07             	lea    0x7(%eax),%edx
80101640:	85 c0                	test   %eax,%eax
80101642:	0f 48 c2             	cmovs  %edx,%eax
80101645:	c1 f8 03             	sar    $0x3,%eax
80101648:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010164b:	0f b6 54 02 5c       	movzbl 0x5c(%edx,%eax,1),%edx
80101650:	89 d1                	mov    %edx,%ecx
80101652:	8b 55 ec             	mov    -0x14(%ebp),%edx
80101655:	f7 d2                	not    %edx
80101657:	21 ca                	and    %ecx,%edx
80101659:	89 d1                	mov    %edx,%ecx
8010165b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010165e:	88 4c 02 5c          	mov    %cl,0x5c(%edx,%eax,1)
  log_write(bp);
80101662:	83 ec 0c             	sub    $0xc,%esp
80101665:	ff 75 f4             	push   -0xc(%ebp)
80101668:	e8 ec 20 00 00       	call   80103759 <log_write>
8010166d:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
80101670:	83 ec 0c             	sub    $0xc,%esp
80101673:	ff 75 f4             	push   -0xc(%ebp)
80101676:	e8 08 ec ff ff       	call   80100283 <brelse>
8010167b:	83 c4 10             	add    $0x10,%esp
}
8010167e:	90                   	nop
8010167f:	c9                   	leave
80101680:	c3                   	ret

80101681 <iinit>:
  struct inode inode[NINODE];
} icache;

void
iinit(int dev)
{
80101681:	55                   	push   %ebp
80101682:	89 e5                	mov    %esp,%ebp
80101684:	57                   	push   %edi
80101685:	56                   	push   %esi
80101686:	53                   	push   %ebx
80101687:	83 ec 2c             	sub    $0x2c,%esp
  int i = 0;
8010168a:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
  
  initlock(&icache.lock, "icache");
80101691:	83 ec 08             	sub    $0x8,%esp
80101694:	68 a9 a7 10 80       	push   $0x8010a7a9
80101699:	68 60 54 11 80       	push   $0x80115460
8010169e:	e8 8a 37 00 00       	call   80104e2d <initlock>
801016a3:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NINODE; i++) {
801016a6:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
801016ad:	eb 2d                	jmp    801016dc <iinit+0x5b>
    initsleeplock(&icache.inode[i].lock, "inode");
801016af:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801016b2:	89 d0                	mov    %edx,%eax
801016b4:	c1 e0 03             	shl    $0x3,%eax
801016b7:	01 d0                	add    %edx,%eax
801016b9:	c1 e0 04             	shl    $0x4,%eax
801016bc:	83 c0 30             	add    $0x30,%eax
801016bf:	05 60 54 11 80       	add    $0x80115460,%eax
801016c4:	83 c0 10             	add    $0x10,%eax
801016c7:	83 ec 08             	sub    $0x8,%esp
801016ca:	68 b0 a7 10 80       	push   $0x8010a7b0
801016cf:	50                   	push   %eax
801016d0:	e8 fb 35 00 00       	call   80104cd0 <initsleeplock>
801016d5:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NINODE; i++) {
801016d8:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
801016dc:	83 7d e4 31          	cmpl   $0x31,-0x1c(%ebp)
801016e0:	7e cd                	jle    801016af <iinit+0x2e>
  }

  readsb(dev, &sb);
801016e2:	83 ec 08             	sub    $0x8,%esp
801016e5:	68 40 54 11 80       	push   $0x80115440
801016ea:	ff 75 08             	push   0x8(%ebp)
801016ed:	e8 e6 fc ff ff       	call   801013d8 <readsb>
801016f2:	83 c4 10             	add    $0x10,%esp
  cprintf("sb: size %d nblocks %d ninodes %d nlog %d logstart %d\
801016f5:	a1 58 54 11 80       	mov    0x80115458,%eax
801016fa:	89 45 d4             	mov    %eax,-0x2c(%ebp)
801016fd:	8b 3d 54 54 11 80    	mov    0x80115454,%edi
80101703:	8b 35 50 54 11 80    	mov    0x80115450,%esi
80101709:	8b 1d 4c 54 11 80    	mov    0x8011544c,%ebx
8010170f:	8b 0d 48 54 11 80    	mov    0x80115448,%ecx
80101715:	8b 15 44 54 11 80    	mov    0x80115444,%edx
8010171b:	a1 40 54 11 80       	mov    0x80115440,%eax
80101720:	ff 75 d4             	push   -0x2c(%ebp)
80101723:	57                   	push   %edi
80101724:	56                   	push   %esi
80101725:	53                   	push   %ebx
80101726:	51                   	push   %ecx
80101727:	52                   	push   %edx
80101728:	50                   	push   %eax
80101729:	68 b8 a7 10 80       	push   $0x8010a7b8
8010172e:	e8 c1 ec ff ff       	call   801003f4 <cprintf>
80101733:	83 c4 20             	add    $0x20,%esp
 inodestart %d bmap start %d\n", sb.size, sb.nblocks,
          sb.ninodes, sb.nlog, sb.logstart, sb.inodestart,
          sb.bmapstart);
}
80101736:	90                   	nop
80101737:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010173a:	5b                   	pop    %ebx
8010173b:	5e                   	pop    %esi
8010173c:	5f                   	pop    %edi
8010173d:	5d                   	pop    %ebp
8010173e:	c3                   	ret

8010173f <ialloc>:
// Allocate an inode on device dev.
// Mark it as allocated by  giving it type type.
// Returns an unlocked but allocated and referenced inode.
struct inode*
ialloc(uint dev, short type)
{
8010173f:	55                   	push   %ebp
80101740:	89 e5                	mov    %esp,%ebp
80101742:	83 ec 28             	sub    $0x28,%esp
80101745:	8b 45 0c             	mov    0xc(%ebp),%eax
80101748:	66 89 45 e4          	mov    %ax,-0x1c(%ebp)
  int inum;
  struct buf *bp;
  struct dinode *dip;

  for(inum = 1; inum < sb.ninodes; inum++){
8010174c:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
80101753:	e9 9e 00 00 00       	jmp    801017f6 <ialloc+0xb7>
    bp = bread(dev, IBLOCK(inum, sb));
80101758:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010175b:	c1 e8 03             	shr    $0x3,%eax
8010175e:	89 c2                	mov    %eax,%edx
80101760:	a1 54 54 11 80       	mov    0x80115454,%eax
80101765:	01 d0                	add    %edx,%eax
80101767:	83 ec 08             	sub    $0x8,%esp
8010176a:	50                   	push   %eax
8010176b:	ff 75 08             	push   0x8(%ebp)
8010176e:	e8 8e ea ff ff       	call   80100201 <bread>
80101773:	83 c4 10             	add    $0x10,%esp
80101776:	89 45 f0             	mov    %eax,-0x10(%ebp)
    dip = (struct dinode*)bp->data + inum%IPB;
80101779:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010177c:	8d 50 5c             	lea    0x5c(%eax),%edx
8010177f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101782:	83 e0 07             	and    $0x7,%eax
80101785:	c1 e0 06             	shl    $0x6,%eax
80101788:	01 d0                	add    %edx,%eax
8010178a:	89 45 ec             	mov    %eax,-0x14(%ebp)
    if(dip->type == 0){  // a free inode
8010178d:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101790:	0f b7 00             	movzwl (%eax),%eax
80101793:	66 85 c0             	test   %ax,%ax
80101796:	75 4c                	jne    801017e4 <ialloc+0xa5>
      memset(dip, 0, sizeof(*dip));
80101798:	83 ec 04             	sub    $0x4,%esp
8010179b:	6a 40                	push   $0x40
8010179d:	6a 00                	push   $0x0
8010179f:	ff 75 ec             	push   -0x14(%ebp)
801017a2:	e8 1e 39 00 00       	call   801050c5 <memset>
801017a7:	83 c4 10             	add    $0x10,%esp
      dip->type = type;
801017aa:	8b 45 ec             	mov    -0x14(%ebp),%eax
801017ad:	0f b7 55 e4          	movzwl -0x1c(%ebp),%edx
801017b1:	66 89 10             	mov    %dx,(%eax)
      log_write(bp);   // mark it allocated on the disk
801017b4:	83 ec 0c             	sub    $0xc,%esp
801017b7:	ff 75 f0             	push   -0x10(%ebp)
801017ba:	e8 9a 1f 00 00       	call   80103759 <log_write>
801017bf:	83 c4 10             	add    $0x10,%esp
      brelse(bp);
801017c2:	83 ec 0c             	sub    $0xc,%esp
801017c5:	ff 75 f0             	push   -0x10(%ebp)
801017c8:	e8 b6 ea ff ff       	call   80100283 <brelse>
801017cd:	83 c4 10             	add    $0x10,%esp
      return iget(dev, inum);
801017d0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801017d3:	83 ec 08             	sub    $0x8,%esp
801017d6:	50                   	push   %eax
801017d7:	ff 75 08             	push   0x8(%ebp)
801017da:	e8 f7 00 00 00       	call   801018d6 <iget>
801017df:	83 c4 10             	add    $0x10,%esp
801017e2:	eb 2f                	jmp    80101813 <ialloc+0xd4>
    }
    brelse(bp);
801017e4:	83 ec 0c             	sub    $0xc,%esp
801017e7:	ff 75 f0             	push   -0x10(%ebp)
801017ea:	e8 94 ea ff ff       	call   80100283 <brelse>
801017ef:	83 c4 10             	add    $0x10,%esp
  for(inum = 1; inum < sb.ninodes; inum++){
801017f2:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801017f6:	a1 48 54 11 80       	mov    0x80115448,%eax
801017fb:	8b 55 f4             	mov    -0xc(%ebp),%edx
801017fe:	39 c2                	cmp    %eax,%edx
80101800:	0f 82 52 ff ff ff    	jb     80101758 <ialloc+0x19>
  }
  panic("ialloc: no inodes");
80101806:	83 ec 0c             	sub    $0xc,%esp
80101809:	68 0b a8 10 80       	push   $0x8010a80b
8010180e:	e8 96 ed ff ff       	call   801005a9 <panic>
}
80101813:	c9                   	leave
80101814:	c3                   	ret

80101815 <iupdate>:
// Must be called after every change to an ip->xxx field
// that lives on disk, since i-node cache is write-through.
// Caller must hold ip->lock.
void
iupdate(struct inode *ip)
{
80101815:	55                   	push   %ebp
80101816:	89 e5                	mov    %esp,%ebp
80101818:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  struct dinode *dip;

  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
8010181b:	8b 45 08             	mov    0x8(%ebp),%eax
8010181e:	8b 40 04             	mov    0x4(%eax),%eax
80101821:	c1 e8 03             	shr    $0x3,%eax
80101824:	89 c2                	mov    %eax,%edx
80101826:	a1 54 54 11 80       	mov    0x80115454,%eax
8010182b:	01 c2                	add    %eax,%edx
8010182d:	8b 45 08             	mov    0x8(%ebp),%eax
80101830:	8b 00                	mov    (%eax),%eax
80101832:	83 ec 08             	sub    $0x8,%esp
80101835:	52                   	push   %edx
80101836:	50                   	push   %eax
80101837:	e8 c5 e9 ff ff       	call   80100201 <bread>
8010183c:	83 c4 10             	add    $0x10,%esp
8010183f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  dip = (struct dinode*)bp->data + ip->inum%IPB;
80101842:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101845:	8d 50 5c             	lea    0x5c(%eax),%edx
80101848:	8b 45 08             	mov    0x8(%ebp),%eax
8010184b:	8b 40 04             	mov    0x4(%eax),%eax
8010184e:	83 e0 07             	and    $0x7,%eax
80101851:	c1 e0 06             	shl    $0x6,%eax
80101854:	01 d0                	add    %edx,%eax
80101856:	89 45 f0             	mov    %eax,-0x10(%ebp)
  dip->type = ip->type;
80101859:	8b 45 08             	mov    0x8(%ebp),%eax
8010185c:	0f b7 50 50          	movzwl 0x50(%eax),%edx
80101860:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101863:	66 89 10             	mov    %dx,(%eax)
  dip->major = ip->major;
80101866:	8b 45 08             	mov    0x8(%ebp),%eax
80101869:	0f b7 50 52          	movzwl 0x52(%eax),%edx
8010186d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101870:	66 89 50 02          	mov    %dx,0x2(%eax)
  dip->minor = ip->minor;
80101874:	8b 45 08             	mov    0x8(%ebp),%eax
80101877:	0f b7 50 54          	movzwl 0x54(%eax),%edx
8010187b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010187e:	66 89 50 04          	mov    %dx,0x4(%eax)
  dip->nlink = ip->nlink;
80101882:	8b 45 08             	mov    0x8(%ebp),%eax
80101885:	0f b7 50 56          	movzwl 0x56(%eax),%edx
80101889:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010188c:	66 89 50 06          	mov    %dx,0x6(%eax)
  dip->size = ip->size;
80101890:	8b 45 08             	mov    0x8(%ebp),%eax
80101893:	8b 50 58             	mov    0x58(%eax),%edx
80101896:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101899:	89 50 08             	mov    %edx,0x8(%eax)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
8010189c:	8b 45 08             	mov    0x8(%ebp),%eax
8010189f:	8d 50 5c             	lea    0x5c(%eax),%edx
801018a2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801018a5:	83 c0 0c             	add    $0xc,%eax
801018a8:	83 ec 04             	sub    $0x4,%esp
801018ab:	6a 34                	push   $0x34
801018ad:	52                   	push   %edx
801018ae:	50                   	push   %eax
801018af:	e8 d0 38 00 00       	call   80105184 <memmove>
801018b4:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
801018b7:	83 ec 0c             	sub    $0xc,%esp
801018ba:	ff 75 f4             	push   -0xc(%ebp)
801018bd:	e8 97 1e 00 00       	call   80103759 <log_write>
801018c2:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
801018c5:	83 ec 0c             	sub    $0xc,%esp
801018c8:	ff 75 f4             	push   -0xc(%ebp)
801018cb:	e8 b3 e9 ff ff       	call   80100283 <brelse>
801018d0:	83 c4 10             	add    $0x10,%esp
}
801018d3:	90                   	nop
801018d4:	c9                   	leave
801018d5:	c3                   	ret

801018d6 <iget>:
// Find the inode with number inum on device dev
// and return the in-memory copy. Does not lock
// the inode and does not read it from disk.
static struct inode*
iget(uint dev, uint inum)
{
801018d6:	55                   	push   %ebp
801018d7:	89 e5                	mov    %esp,%ebp
801018d9:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip, *empty;

  acquire(&icache.lock);
801018dc:	83 ec 0c             	sub    $0xc,%esp
801018df:	68 60 54 11 80       	push   $0x80115460
801018e4:	e8 66 35 00 00       	call   80104e4f <acquire>
801018e9:	83 c4 10             	add    $0x10,%esp

  // Is the inode already cached?
  empty = 0;
801018ec:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
801018f3:	c7 45 f4 94 54 11 80 	movl   $0x80115494,-0xc(%ebp)
801018fa:	eb 60                	jmp    8010195c <iget+0x86>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
801018fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801018ff:	8b 40 08             	mov    0x8(%eax),%eax
80101902:	85 c0                	test   %eax,%eax
80101904:	7e 39                	jle    8010193f <iget+0x69>
80101906:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101909:	8b 00                	mov    (%eax),%eax
8010190b:	39 45 08             	cmp    %eax,0x8(%ebp)
8010190e:	75 2f                	jne    8010193f <iget+0x69>
80101910:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101913:	8b 40 04             	mov    0x4(%eax),%eax
80101916:	39 45 0c             	cmp    %eax,0xc(%ebp)
80101919:	75 24                	jne    8010193f <iget+0x69>
      ip->ref++;
8010191b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010191e:	8b 40 08             	mov    0x8(%eax),%eax
80101921:	8d 50 01             	lea    0x1(%eax),%edx
80101924:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101927:	89 50 08             	mov    %edx,0x8(%eax)
      release(&icache.lock);
8010192a:	83 ec 0c             	sub    $0xc,%esp
8010192d:	68 60 54 11 80       	push   $0x80115460
80101932:	e8 86 35 00 00       	call   80104ebd <release>
80101937:	83 c4 10             	add    $0x10,%esp
      return ip;
8010193a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010193d:	eb 77                	jmp    801019b6 <iget+0xe0>
    }
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
8010193f:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80101943:	75 10                	jne    80101955 <iget+0x7f>
80101945:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101948:	8b 40 08             	mov    0x8(%eax),%eax
8010194b:	85 c0                	test   %eax,%eax
8010194d:	75 06                	jne    80101955 <iget+0x7f>
      empty = ip;
8010194f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101952:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
80101955:	81 45 f4 90 00 00 00 	addl   $0x90,-0xc(%ebp)
8010195c:	81 7d f4 b4 70 11 80 	cmpl   $0x801170b4,-0xc(%ebp)
80101963:	72 97                	jb     801018fc <iget+0x26>
  }

  // Recycle an inode cache entry.
  if(empty == 0)
80101965:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80101969:	75 0d                	jne    80101978 <iget+0xa2>
    panic("iget: no inodes");
8010196b:	83 ec 0c             	sub    $0xc,%esp
8010196e:	68 1d a8 10 80       	push   $0x8010a81d
80101973:	e8 31 ec ff ff       	call   801005a9 <panic>

  ip = empty;
80101978:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010197b:	89 45 f4             	mov    %eax,-0xc(%ebp)
  ip->dev = dev;
8010197e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101981:	8b 55 08             	mov    0x8(%ebp),%edx
80101984:	89 10                	mov    %edx,(%eax)
  ip->inum = inum;
80101986:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101989:	8b 55 0c             	mov    0xc(%ebp),%edx
8010198c:	89 50 04             	mov    %edx,0x4(%eax)
  ip->ref = 1;
8010198f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101992:	c7 40 08 01 00 00 00 	movl   $0x1,0x8(%eax)
  ip->valid = 0;
80101999:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010199c:	c7 40 4c 00 00 00 00 	movl   $0x0,0x4c(%eax)
  release(&icache.lock);
801019a3:	83 ec 0c             	sub    $0xc,%esp
801019a6:	68 60 54 11 80       	push   $0x80115460
801019ab:	e8 0d 35 00 00       	call   80104ebd <release>
801019b0:	83 c4 10             	add    $0x10,%esp

  return ip;
801019b3:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801019b6:	c9                   	leave
801019b7:	c3                   	ret

801019b8 <idup>:

// Increment reference count for ip.
// Returns ip to enable ip = idup(ip1) idiom.
struct inode*
idup(struct inode *ip)
{
801019b8:	55                   	push   %ebp
801019b9:	89 e5                	mov    %esp,%ebp
801019bb:	83 ec 08             	sub    $0x8,%esp
  acquire(&icache.lock);
801019be:	83 ec 0c             	sub    $0xc,%esp
801019c1:	68 60 54 11 80       	push   $0x80115460
801019c6:	e8 84 34 00 00       	call   80104e4f <acquire>
801019cb:	83 c4 10             	add    $0x10,%esp
  ip->ref++;
801019ce:	8b 45 08             	mov    0x8(%ebp),%eax
801019d1:	8b 40 08             	mov    0x8(%eax),%eax
801019d4:	8d 50 01             	lea    0x1(%eax),%edx
801019d7:	8b 45 08             	mov    0x8(%ebp),%eax
801019da:	89 50 08             	mov    %edx,0x8(%eax)
  release(&icache.lock);
801019dd:	83 ec 0c             	sub    $0xc,%esp
801019e0:	68 60 54 11 80       	push   $0x80115460
801019e5:	e8 d3 34 00 00       	call   80104ebd <release>
801019ea:	83 c4 10             	add    $0x10,%esp
  return ip;
801019ed:	8b 45 08             	mov    0x8(%ebp),%eax
}
801019f0:	c9                   	leave
801019f1:	c3                   	ret

801019f2 <ilock>:

// Lock the given inode.
// Reads the inode from disk if necessary.
void
ilock(struct inode *ip)
{
801019f2:	55                   	push   %ebp
801019f3:	89 e5                	mov    %esp,%ebp
801019f5:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  struct dinode *dip;

  if(ip == 0 || ip->ref < 1)
801019f8:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801019fc:	74 0a                	je     80101a08 <ilock+0x16>
801019fe:	8b 45 08             	mov    0x8(%ebp),%eax
80101a01:	8b 40 08             	mov    0x8(%eax),%eax
80101a04:	85 c0                	test   %eax,%eax
80101a06:	7f 0d                	jg     80101a15 <ilock+0x23>
    panic("ilock");
80101a08:	83 ec 0c             	sub    $0xc,%esp
80101a0b:	68 2d a8 10 80       	push   $0x8010a82d
80101a10:	e8 94 eb ff ff       	call   801005a9 <panic>

  acquiresleep(&ip->lock);
80101a15:	8b 45 08             	mov    0x8(%ebp),%eax
80101a18:	83 c0 0c             	add    $0xc,%eax
80101a1b:	83 ec 0c             	sub    $0xc,%esp
80101a1e:	50                   	push   %eax
80101a1f:	e8 e8 32 00 00       	call   80104d0c <acquiresleep>
80101a24:	83 c4 10             	add    $0x10,%esp

  if(ip->valid == 0){
80101a27:	8b 45 08             	mov    0x8(%ebp),%eax
80101a2a:	8b 40 4c             	mov    0x4c(%eax),%eax
80101a2d:	85 c0                	test   %eax,%eax
80101a2f:	0f 85 cd 00 00 00    	jne    80101b02 <ilock+0x110>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
80101a35:	8b 45 08             	mov    0x8(%ebp),%eax
80101a38:	8b 40 04             	mov    0x4(%eax),%eax
80101a3b:	c1 e8 03             	shr    $0x3,%eax
80101a3e:	89 c2                	mov    %eax,%edx
80101a40:	a1 54 54 11 80       	mov    0x80115454,%eax
80101a45:	01 c2                	add    %eax,%edx
80101a47:	8b 45 08             	mov    0x8(%ebp),%eax
80101a4a:	8b 00                	mov    (%eax),%eax
80101a4c:	83 ec 08             	sub    $0x8,%esp
80101a4f:	52                   	push   %edx
80101a50:	50                   	push   %eax
80101a51:	e8 ab e7 ff ff       	call   80100201 <bread>
80101a56:	83 c4 10             	add    $0x10,%esp
80101a59:	89 45 f4             	mov    %eax,-0xc(%ebp)
    dip = (struct dinode*)bp->data + ip->inum%IPB;
80101a5c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101a5f:	8d 50 5c             	lea    0x5c(%eax),%edx
80101a62:	8b 45 08             	mov    0x8(%ebp),%eax
80101a65:	8b 40 04             	mov    0x4(%eax),%eax
80101a68:	83 e0 07             	and    $0x7,%eax
80101a6b:	c1 e0 06             	shl    $0x6,%eax
80101a6e:	01 d0                	add    %edx,%eax
80101a70:	89 45 f0             	mov    %eax,-0x10(%ebp)
    ip->type = dip->type;
80101a73:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101a76:	0f b7 10             	movzwl (%eax),%edx
80101a79:	8b 45 08             	mov    0x8(%ebp),%eax
80101a7c:	66 89 50 50          	mov    %dx,0x50(%eax)
    ip->major = dip->major;
80101a80:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101a83:	0f b7 50 02          	movzwl 0x2(%eax),%edx
80101a87:	8b 45 08             	mov    0x8(%ebp),%eax
80101a8a:	66 89 50 52          	mov    %dx,0x52(%eax)
    ip->minor = dip->minor;
80101a8e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101a91:	0f b7 50 04          	movzwl 0x4(%eax),%edx
80101a95:	8b 45 08             	mov    0x8(%ebp),%eax
80101a98:	66 89 50 54          	mov    %dx,0x54(%eax)
    ip->nlink = dip->nlink;
80101a9c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101a9f:	0f b7 50 06          	movzwl 0x6(%eax),%edx
80101aa3:	8b 45 08             	mov    0x8(%ebp),%eax
80101aa6:	66 89 50 56          	mov    %dx,0x56(%eax)
    ip->size = dip->size;
80101aaa:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101aad:	8b 50 08             	mov    0x8(%eax),%edx
80101ab0:	8b 45 08             	mov    0x8(%ebp),%eax
80101ab3:	89 50 58             	mov    %edx,0x58(%eax)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
80101ab6:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101ab9:	8d 50 0c             	lea    0xc(%eax),%edx
80101abc:	8b 45 08             	mov    0x8(%ebp),%eax
80101abf:	83 c0 5c             	add    $0x5c,%eax
80101ac2:	83 ec 04             	sub    $0x4,%esp
80101ac5:	6a 34                	push   $0x34
80101ac7:	52                   	push   %edx
80101ac8:	50                   	push   %eax
80101ac9:	e8 b6 36 00 00       	call   80105184 <memmove>
80101ace:	83 c4 10             	add    $0x10,%esp
    brelse(bp);
80101ad1:	83 ec 0c             	sub    $0xc,%esp
80101ad4:	ff 75 f4             	push   -0xc(%ebp)
80101ad7:	e8 a7 e7 ff ff       	call   80100283 <brelse>
80101adc:	83 c4 10             	add    $0x10,%esp
    ip->valid = 1;
80101adf:	8b 45 08             	mov    0x8(%ebp),%eax
80101ae2:	c7 40 4c 01 00 00 00 	movl   $0x1,0x4c(%eax)
    if(ip->type == 0)
80101ae9:	8b 45 08             	mov    0x8(%ebp),%eax
80101aec:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80101af0:	66 85 c0             	test   %ax,%ax
80101af3:	75 0d                	jne    80101b02 <ilock+0x110>
      panic("ilock: no type");
80101af5:	83 ec 0c             	sub    $0xc,%esp
80101af8:	68 33 a8 10 80       	push   $0x8010a833
80101afd:	e8 a7 ea ff ff       	call   801005a9 <panic>
  }
}
80101b02:	90                   	nop
80101b03:	c9                   	leave
80101b04:	c3                   	ret

80101b05 <iunlock>:

// Unlock the given inode.
void
iunlock(struct inode *ip)
{
80101b05:	55                   	push   %ebp
80101b06:	89 e5                	mov    %esp,%ebp
80101b08:	83 ec 08             	sub    $0x8,%esp
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
80101b0b:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80101b0f:	74 20                	je     80101b31 <iunlock+0x2c>
80101b11:	8b 45 08             	mov    0x8(%ebp),%eax
80101b14:	83 c0 0c             	add    $0xc,%eax
80101b17:	83 ec 0c             	sub    $0xc,%esp
80101b1a:	50                   	push   %eax
80101b1b:	e8 9e 32 00 00       	call   80104dbe <holdingsleep>
80101b20:	83 c4 10             	add    $0x10,%esp
80101b23:	85 c0                	test   %eax,%eax
80101b25:	74 0a                	je     80101b31 <iunlock+0x2c>
80101b27:	8b 45 08             	mov    0x8(%ebp),%eax
80101b2a:	8b 40 08             	mov    0x8(%eax),%eax
80101b2d:	85 c0                	test   %eax,%eax
80101b2f:	7f 0d                	jg     80101b3e <iunlock+0x39>
    panic("iunlock");
80101b31:	83 ec 0c             	sub    $0xc,%esp
80101b34:	68 42 a8 10 80       	push   $0x8010a842
80101b39:	e8 6b ea ff ff       	call   801005a9 <panic>

  releasesleep(&ip->lock);
80101b3e:	8b 45 08             	mov    0x8(%ebp),%eax
80101b41:	83 c0 0c             	add    $0xc,%eax
80101b44:	83 ec 0c             	sub    $0xc,%esp
80101b47:	50                   	push   %eax
80101b48:	e8 23 32 00 00       	call   80104d70 <releasesleep>
80101b4d:	83 c4 10             	add    $0x10,%esp
}
80101b50:	90                   	nop
80101b51:	c9                   	leave
80101b52:	c3                   	ret

80101b53 <iput>:
// to it, free the inode (and its content) on disk.
// All calls to iput() must be inside a transaction in
// case it has to free the inode.
void
iput(struct inode *ip)
{
80101b53:	55                   	push   %ebp
80101b54:	89 e5                	mov    %esp,%ebp
80101b56:	83 ec 18             	sub    $0x18,%esp
  acquiresleep(&ip->lock);
80101b59:	8b 45 08             	mov    0x8(%ebp),%eax
80101b5c:	83 c0 0c             	add    $0xc,%eax
80101b5f:	83 ec 0c             	sub    $0xc,%esp
80101b62:	50                   	push   %eax
80101b63:	e8 a4 31 00 00       	call   80104d0c <acquiresleep>
80101b68:	83 c4 10             	add    $0x10,%esp
  if(ip->valid && ip->nlink == 0){
80101b6b:	8b 45 08             	mov    0x8(%ebp),%eax
80101b6e:	8b 40 4c             	mov    0x4c(%eax),%eax
80101b71:	85 c0                	test   %eax,%eax
80101b73:	74 6a                	je     80101bdf <iput+0x8c>
80101b75:	8b 45 08             	mov    0x8(%ebp),%eax
80101b78:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80101b7c:	66 85 c0             	test   %ax,%ax
80101b7f:	75 5e                	jne    80101bdf <iput+0x8c>
    acquire(&icache.lock);
80101b81:	83 ec 0c             	sub    $0xc,%esp
80101b84:	68 60 54 11 80       	push   $0x80115460
80101b89:	e8 c1 32 00 00       	call   80104e4f <acquire>
80101b8e:	83 c4 10             	add    $0x10,%esp
    int r = ip->ref;
80101b91:	8b 45 08             	mov    0x8(%ebp),%eax
80101b94:	8b 40 08             	mov    0x8(%eax),%eax
80101b97:	89 45 f4             	mov    %eax,-0xc(%ebp)
    release(&icache.lock);
80101b9a:	83 ec 0c             	sub    $0xc,%esp
80101b9d:	68 60 54 11 80       	push   $0x80115460
80101ba2:	e8 16 33 00 00       	call   80104ebd <release>
80101ba7:	83 c4 10             	add    $0x10,%esp
    if(r == 1){
80101baa:	83 7d f4 01          	cmpl   $0x1,-0xc(%ebp)
80101bae:	75 2f                	jne    80101bdf <iput+0x8c>
      // inode has no links and no other references: truncate and free.
      itrunc(ip);
80101bb0:	83 ec 0c             	sub    $0xc,%esp
80101bb3:	ff 75 08             	push   0x8(%ebp)
80101bb6:	e8 ad 01 00 00       	call   80101d68 <itrunc>
80101bbb:	83 c4 10             	add    $0x10,%esp
      ip->type = 0;
80101bbe:	8b 45 08             	mov    0x8(%ebp),%eax
80101bc1:	66 c7 40 50 00 00    	movw   $0x0,0x50(%eax)
      iupdate(ip);
80101bc7:	83 ec 0c             	sub    $0xc,%esp
80101bca:	ff 75 08             	push   0x8(%ebp)
80101bcd:	e8 43 fc ff ff       	call   80101815 <iupdate>
80101bd2:	83 c4 10             	add    $0x10,%esp
      ip->valid = 0;
80101bd5:	8b 45 08             	mov    0x8(%ebp),%eax
80101bd8:	c7 40 4c 00 00 00 00 	movl   $0x0,0x4c(%eax)
    }
  }
  releasesleep(&ip->lock);
80101bdf:	8b 45 08             	mov    0x8(%ebp),%eax
80101be2:	83 c0 0c             	add    $0xc,%eax
80101be5:	83 ec 0c             	sub    $0xc,%esp
80101be8:	50                   	push   %eax
80101be9:	e8 82 31 00 00       	call   80104d70 <releasesleep>
80101bee:	83 c4 10             	add    $0x10,%esp

  acquire(&icache.lock);
80101bf1:	83 ec 0c             	sub    $0xc,%esp
80101bf4:	68 60 54 11 80       	push   $0x80115460
80101bf9:	e8 51 32 00 00       	call   80104e4f <acquire>
80101bfe:	83 c4 10             	add    $0x10,%esp
  ip->ref--;
80101c01:	8b 45 08             	mov    0x8(%ebp),%eax
80101c04:	8b 40 08             	mov    0x8(%eax),%eax
80101c07:	8d 50 ff             	lea    -0x1(%eax),%edx
80101c0a:	8b 45 08             	mov    0x8(%ebp),%eax
80101c0d:	89 50 08             	mov    %edx,0x8(%eax)
  release(&icache.lock);
80101c10:	83 ec 0c             	sub    $0xc,%esp
80101c13:	68 60 54 11 80       	push   $0x80115460
80101c18:	e8 a0 32 00 00       	call   80104ebd <release>
80101c1d:	83 c4 10             	add    $0x10,%esp
}
80101c20:	90                   	nop
80101c21:	c9                   	leave
80101c22:	c3                   	ret

80101c23 <iunlockput>:

// Common idiom: unlock, then put.
void
iunlockput(struct inode *ip)
{
80101c23:	55                   	push   %ebp
80101c24:	89 e5                	mov    %esp,%ebp
80101c26:	83 ec 08             	sub    $0x8,%esp
  iunlock(ip);
80101c29:	83 ec 0c             	sub    $0xc,%esp
80101c2c:	ff 75 08             	push   0x8(%ebp)
80101c2f:	e8 d1 fe ff ff       	call   80101b05 <iunlock>
80101c34:	83 c4 10             	add    $0x10,%esp
  iput(ip);
80101c37:	83 ec 0c             	sub    $0xc,%esp
80101c3a:	ff 75 08             	push   0x8(%ebp)
80101c3d:	e8 11 ff ff ff       	call   80101b53 <iput>
80101c42:	83 c4 10             	add    $0x10,%esp
}
80101c45:	90                   	nop
80101c46:	c9                   	leave
80101c47:	c3                   	ret

80101c48 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
80101c48:	55                   	push   %ebp
80101c49:	89 e5                	mov    %esp,%ebp
80101c4b:	83 ec 18             	sub    $0x18,%esp
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
80101c4e:	83 7d 0c 0b          	cmpl   $0xb,0xc(%ebp)
80101c52:	77 42                	ja     80101c96 <bmap+0x4e>
    if((addr = ip->addrs[bn]) == 0)
80101c54:	8b 45 08             	mov    0x8(%ebp),%eax
80101c57:	8b 55 0c             	mov    0xc(%ebp),%edx
80101c5a:	83 c2 14             	add    $0x14,%edx
80101c5d:	8b 44 90 0c          	mov    0xc(%eax,%edx,4),%eax
80101c61:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101c64:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101c68:	75 24                	jne    80101c8e <bmap+0x46>
      ip->addrs[bn] = addr = balloc(ip->dev);
80101c6a:	8b 45 08             	mov    0x8(%ebp),%eax
80101c6d:	8b 00                	mov    (%eax),%eax
80101c6f:	83 ec 0c             	sub    $0xc,%esp
80101c72:	50                   	push   %eax
80101c73:	e8 f6 f7 ff ff       	call   8010146e <balloc>
80101c78:	83 c4 10             	add    $0x10,%esp
80101c7b:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101c7e:	8b 45 08             	mov    0x8(%ebp),%eax
80101c81:	8b 55 0c             	mov    0xc(%ebp),%edx
80101c84:	8d 4a 14             	lea    0x14(%edx),%ecx
80101c87:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101c8a:	89 54 88 0c          	mov    %edx,0xc(%eax,%ecx,4)
    return addr;
80101c8e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101c91:	e9 d0 00 00 00       	jmp    80101d66 <bmap+0x11e>
  }
  bn -= NDIRECT;
80101c96:	83 6d 0c 0c          	subl   $0xc,0xc(%ebp)

  if(bn < NINDIRECT){
80101c9a:	83 7d 0c 7f          	cmpl   $0x7f,0xc(%ebp)
80101c9e:	0f 87 b5 00 00 00    	ja     80101d59 <bmap+0x111>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
80101ca4:	8b 45 08             	mov    0x8(%ebp),%eax
80101ca7:	8b 80 8c 00 00 00    	mov    0x8c(%eax),%eax
80101cad:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101cb0:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101cb4:	75 20                	jne    80101cd6 <bmap+0x8e>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
80101cb6:	8b 45 08             	mov    0x8(%ebp),%eax
80101cb9:	8b 00                	mov    (%eax),%eax
80101cbb:	83 ec 0c             	sub    $0xc,%esp
80101cbe:	50                   	push   %eax
80101cbf:	e8 aa f7 ff ff       	call   8010146e <balloc>
80101cc4:	83 c4 10             	add    $0x10,%esp
80101cc7:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101cca:	8b 45 08             	mov    0x8(%ebp),%eax
80101ccd:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101cd0:	89 90 8c 00 00 00    	mov    %edx,0x8c(%eax)
    bp = bread(ip->dev, addr);
80101cd6:	8b 45 08             	mov    0x8(%ebp),%eax
80101cd9:	8b 00                	mov    (%eax),%eax
80101cdb:	83 ec 08             	sub    $0x8,%esp
80101cde:	ff 75 f4             	push   -0xc(%ebp)
80101ce1:	50                   	push   %eax
80101ce2:	e8 1a e5 ff ff       	call   80100201 <bread>
80101ce7:	83 c4 10             	add    $0x10,%esp
80101cea:	89 45 f0             	mov    %eax,-0x10(%ebp)
    a = (uint*)bp->data;
80101ced:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101cf0:	83 c0 5c             	add    $0x5c,%eax
80101cf3:	89 45 ec             	mov    %eax,-0x14(%ebp)
    if((addr = a[bn]) == 0){
80101cf6:	8b 45 0c             	mov    0xc(%ebp),%eax
80101cf9:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101d00:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101d03:	01 d0                	add    %edx,%eax
80101d05:	8b 00                	mov    (%eax),%eax
80101d07:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101d0a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101d0e:	75 36                	jne    80101d46 <bmap+0xfe>
      a[bn] = addr = balloc(ip->dev);
80101d10:	8b 45 08             	mov    0x8(%ebp),%eax
80101d13:	8b 00                	mov    (%eax),%eax
80101d15:	83 ec 0c             	sub    $0xc,%esp
80101d18:	50                   	push   %eax
80101d19:	e8 50 f7 ff ff       	call   8010146e <balloc>
80101d1e:	83 c4 10             	add    $0x10,%esp
80101d21:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101d24:	8b 45 0c             	mov    0xc(%ebp),%eax
80101d27:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101d2e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101d31:	01 c2                	add    %eax,%edx
80101d33:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101d36:	89 02                	mov    %eax,(%edx)
      log_write(bp);
80101d38:	83 ec 0c             	sub    $0xc,%esp
80101d3b:	ff 75 f0             	push   -0x10(%ebp)
80101d3e:	e8 16 1a 00 00       	call   80103759 <log_write>
80101d43:	83 c4 10             	add    $0x10,%esp
    }
    brelse(bp);
80101d46:	83 ec 0c             	sub    $0xc,%esp
80101d49:	ff 75 f0             	push   -0x10(%ebp)
80101d4c:	e8 32 e5 ff ff       	call   80100283 <brelse>
80101d51:	83 c4 10             	add    $0x10,%esp
    return addr;
80101d54:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101d57:	eb 0d                	jmp    80101d66 <bmap+0x11e>
  }

  panic("bmap: out of range");
80101d59:	83 ec 0c             	sub    $0xc,%esp
80101d5c:	68 4a a8 10 80       	push   $0x8010a84a
80101d61:	e8 43 e8 ff ff       	call   801005a9 <panic>
}
80101d66:	c9                   	leave
80101d67:	c3                   	ret

80101d68 <itrunc>:
// to it (no directory entries referring to it)
// and has no in-memory reference to it (is
// not an open file or current directory).
static void
itrunc(struct inode *ip)
{
80101d68:	55                   	push   %ebp
80101d69:	89 e5                	mov    %esp,%ebp
80101d6b:	83 ec 18             	sub    $0x18,%esp
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
80101d6e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80101d75:	eb 45                	jmp    80101dbc <itrunc+0x54>
    if(ip->addrs[i]){
80101d77:	8b 45 08             	mov    0x8(%ebp),%eax
80101d7a:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101d7d:	83 c2 14             	add    $0x14,%edx
80101d80:	8b 44 90 0c          	mov    0xc(%eax,%edx,4),%eax
80101d84:	85 c0                	test   %eax,%eax
80101d86:	74 30                	je     80101db8 <itrunc+0x50>
      bfree(ip->dev, ip->addrs[i]);
80101d88:	8b 45 08             	mov    0x8(%ebp),%eax
80101d8b:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101d8e:	83 c2 14             	add    $0x14,%edx
80101d91:	8b 44 90 0c          	mov    0xc(%eax,%edx,4),%eax
80101d95:	8b 55 08             	mov    0x8(%ebp),%edx
80101d98:	8b 12                	mov    (%edx),%edx
80101d9a:	83 ec 08             	sub    $0x8,%esp
80101d9d:	50                   	push   %eax
80101d9e:	52                   	push   %edx
80101d9f:	e8 0d f8 ff ff       	call   801015b1 <bfree>
80101da4:	83 c4 10             	add    $0x10,%esp
      ip->addrs[i] = 0;
80101da7:	8b 45 08             	mov    0x8(%ebp),%eax
80101daa:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101dad:	83 c2 14             	add    $0x14,%edx
80101db0:	c7 44 90 0c 00 00 00 	movl   $0x0,0xc(%eax,%edx,4)
80101db7:	00 
  for(i = 0; i < NDIRECT; i++){
80101db8:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80101dbc:	83 7d f4 0b          	cmpl   $0xb,-0xc(%ebp)
80101dc0:	7e b5                	jle    80101d77 <itrunc+0xf>
    }
  }

  if(ip->addrs[NDIRECT]){
80101dc2:	8b 45 08             	mov    0x8(%ebp),%eax
80101dc5:	8b 80 8c 00 00 00    	mov    0x8c(%eax),%eax
80101dcb:	85 c0                	test   %eax,%eax
80101dcd:	0f 84 aa 00 00 00    	je     80101e7d <itrunc+0x115>
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
80101dd3:	8b 45 08             	mov    0x8(%ebp),%eax
80101dd6:	8b 90 8c 00 00 00    	mov    0x8c(%eax),%edx
80101ddc:	8b 45 08             	mov    0x8(%ebp),%eax
80101ddf:	8b 00                	mov    (%eax),%eax
80101de1:	83 ec 08             	sub    $0x8,%esp
80101de4:	52                   	push   %edx
80101de5:	50                   	push   %eax
80101de6:	e8 16 e4 ff ff       	call   80100201 <bread>
80101deb:	83 c4 10             	add    $0x10,%esp
80101dee:	89 45 ec             	mov    %eax,-0x14(%ebp)
    a = (uint*)bp->data;
80101df1:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101df4:	83 c0 5c             	add    $0x5c,%eax
80101df7:	89 45 e8             	mov    %eax,-0x18(%ebp)
    for(j = 0; j < NINDIRECT; j++){
80101dfa:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80101e01:	eb 3c                	jmp    80101e3f <itrunc+0xd7>
      if(a[j])
80101e03:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101e06:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101e0d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80101e10:	01 d0                	add    %edx,%eax
80101e12:	8b 00                	mov    (%eax),%eax
80101e14:	85 c0                	test   %eax,%eax
80101e16:	74 23                	je     80101e3b <itrunc+0xd3>
        bfree(ip->dev, a[j]);
80101e18:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101e1b:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101e22:	8b 45 e8             	mov    -0x18(%ebp),%eax
80101e25:	01 d0                	add    %edx,%eax
80101e27:	8b 00                	mov    (%eax),%eax
80101e29:	8b 55 08             	mov    0x8(%ebp),%edx
80101e2c:	8b 12                	mov    (%edx),%edx
80101e2e:	83 ec 08             	sub    $0x8,%esp
80101e31:	50                   	push   %eax
80101e32:	52                   	push   %edx
80101e33:	e8 79 f7 ff ff       	call   801015b1 <bfree>
80101e38:	83 c4 10             	add    $0x10,%esp
    for(j = 0; j < NINDIRECT; j++){
80101e3b:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80101e3f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101e42:	83 f8 7f             	cmp    $0x7f,%eax
80101e45:	76 bc                	jbe    80101e03 <itrunc+0x9b>
    }
    brelse(bp);
80101e47:	83 ec 0c             	sub    $0xc,%esp
80101e4a:	ff 75 ec             	push   -0x14(%ebp)
80101e4d:	e8 31 e4 ff ff       	call   80100283 <brelse>
80101e52:	83 c4 10             	add    $0x10,%esp
    bfree(ip->dev, ip->addrs[NDIRECT]);
80101e55:	8b 45 08             	mov    0x8(%ebp),%eax
80101e58:	8b 80 8c 00 00 00    	mov    0x8c(%eax),%eax
80101e5e:	8b 55 08             	mov    0x8(%ebp),%edx
80101e61:	8b 12                	mov    (%edx),%edx
80101e63:	83 ec 08             	sub    $0x8,%esp
80101e66:	50                   	push   %eax
80101e67:	52                   	push   %edx
80101e68:	e8 44 f7 ff ff       	call   801015b1 <bfree>
80101e6d:	83 c4 10             	add    $0x10,%esp
    ip->addrs[NDIRECT] = 0;
80101e70:	8b 45 08             	mov    0x8(%ebp),%eax
80101e73:	c7 80 8c 00 00 00 00 	movl   $0x0,0x8c(%eax)
80101e7a:	00 00 00 
  }

  ip->size = 0;
80101e7d:	8b 45 08             	mov    0x8(%ebp),%eax
80101e80:	c7 40 58 00 00 00 00 	movl   $0x0,0x58(%eax)
  iupdate(ip);
80101e87:	83 ec 0c             	sub    $0xc,%esp
80101e8a:	ff 75 08             	push   0x8(%ebp)
80101e8d:	e8 83 f9 ff ff       	call   80101815 <iupdate>
80101e92:	83 c4 10             	add    $0x10,%esp
}
80101e95:	90                   	nop
80101e96:	c9                   	leave
80101e97:	c3                   	ret

80101e98 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
80101e98:	55                   	push   %ebp
80101e99:	89 e5                	mov    %esp,%ebp
  st->dev = ip->dev;
80101e9b:	8b 45 08             	mov    0x8(%ebp),%eax
80101e9e:	8b 00                	mov    (%eax),%eax
80101ea0:	89 c2                	mov    %eax,%edx
80101ea2:	8b 45 0c             	mov    0xc(%ebp),%eax
80101ea5:	89 50 04             	mov    %edx,0x4(%eax)
  st->ino = ip->inum;
80101ea8:	8b 45 08             	mov    0x8(%ebp),%eax
80101eab:	8b 50 04             	mov    0x4(%eax),%edx
80101eae:	8b 45 0c             	mov    0xc(%ebp),%eax
80101eb1:	89 50 08             	mov    %edx,0x8(%eax)
  st->type = ip->type;
80101eb4:	8b 45 08             	mov    0x8(%ebp),%eax
80101eb7:	0f b7 50 50          	movzwl 0x50(%eax),%edx
80101ebb:	8b 45 0c             	mov    0xc(%ebp),%eax
80101ebe:	66 89 10             	mov    %dx,(%eax)
  st->nlink = ip->nlink;
80101ec1:	8b 45 08             	mov    0x8(%ebp),%eax
80101ec4:	0f b7 50 56          	movzwl 0x56(%eax),%edx
80101ec8:	8b 45 0c             	mov    0xc(%ebp),%eax
80101ecb:	66 89 50 0c          	mov    %dx,0xc(%eax)
  st->size = ip->size;
80101ecf:	8b 45 08             	mov    0x8(%ebp),%eax
80101ed2:	8b 50 58             	mov    0x58(%eax),%edx
80101ed5:	8b 45 0c             	mov    0xc(%ebp),%eax
80101ed8:	89 50 10             	mov    %edx,0x10(%eax)
}
80101edb:	90                   	nop
80101edc:	5d                   	pop    %ebp
80101edd:	c3                   	ret

80101ede <readi>:
//PAGEBREAK!
// Read data from inode.
// Caller must hold ip->lock.
int
readi(struct inode *ip, char *dst, uint off, uint n)
{
80101ede:	55                   	push   %ebp
80101edf:	89 e5                	mov    %esp,%ebp
80101ee1:	83 ec 18             	sub    $0x18,%esp
  uint tot, m;
  struct buf *bp;

  if(ip->type == T_DEV){
80101ee4:	8b 45 08             	mov    0x8(%ebp),%eax
80101ee7:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80101eeb:	66 83 f8 03          	cmp    $0x3,%ax
80101eef:	75 5c                	jne    80101f4d <readi+0x6f>
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].read)
80101ef1:	8b 45 08             	mov    0x8(%ebp),%eax
80101ef4:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80101ef8:	66 85 c0             	test   %ax,%ax
80101efb:	78 20                	js     80101f1d <readi+0x3f>
80101efd:	8b 45 08             	mov    0x8(%ebp),%eax
80101f00:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80101f04:	66 83 f8 09          	cmp    $0x9,%ax
80101f08:	7f 13                	jg     80101f1d <readi+0x3f>
80101f0a:	8b 45 08             	mov    0x8(%ebp),%eax
80101f0d:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80101f11:	98                   	cwtl
80101f12:	8b 04 c5 40 4a 11 80 	mov    -0x7feeb5c0(,%eax,8),%eax
80101f19:	85 c0                	test   %eax,%eax
80101f1b:	75 0a                	jne    80101f27 <readi+0x49>
      return -1;
80101f1d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80101f22:	e9 0a 01 00 00       	jmp    80102031 <readi+0x153>
    return devsw[ip->major].read(ip, dst, n);
80101f27:	8b 45 08             	mov    0x8(%ebp),%eax
80101f2a:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80101f2e:	98                   	cwtl
80101f2f:	8b 04 c5 40 4a 11 80 	mov    -0x7feeb5c0(,%eax,8),%eax
80101f36:	8b 55 14             	mov    0x14(%ebp),%edx
80101f39:	83 ec 04             	sub    $0x4,%esp
80101f3c:	52                   	push   %edx
80101f3d:	ff 75 0c             	push   0xc(%ebp)
80101f40:	ff 75 08             	push   0x8(%ebp)
80101f43:	ff d0                	call   *%eax
80101f45:	83 c4 10             	add    $0x10,%esp
80101f48:	e9 e4 00 00 00       	jmp    80102031 <readi+0x153>
  }

  if(off > ip->size || off + n < off)
80101f4d:	8b 45 08             	mov    0x8(%ebp),%eax
80101f50:	8b 40 58             	mov    0x58(%eax),%eax
80101f53:	3b 45 10             	cmp    0x10(%ebp),%eax
80101f56:	72 0d                	jb     80101f65 <readi+0x87>
80101f58:	8b 55 10             	mov    0x10(%ebp),%edx
80101f5b:	8b 45 14             	mov    0x14(%ebp),%eax
80101f5e:	01 d0                	add    %edx,%eax
80101f60:	3b 45 10             	cmp    0x10(%ebp),%eax
80101f63:	73 0a                	jae    80101f6f <readi+0x91>
    return -1;
80101f65:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80101f6a:	e9 c2 00 00 00       	jmp    80102031 <readi+0x153>
  if(off + n > ip->size)
80101f6f:	8b 55 10             	mov    0x10(%ebp),%edx
80101f72:	8b 45 14             	mov    0x14(%ebp),%eax
80101f75:	01 c2                	add    %eax,%edx
80101f77:	8b 45 08             	mov    0x8(%ebp),%eax
80101f7a:	8b 40 58             	mov    0x58(%eax),%eax
80101f7d:	39 d0                	cmp    %edx,%eax
80101f7f:	73 0c                	jae    80101f8d <readi+0xaf>
    n = ip->size - off;
80101f81:	8b 45 08             	mov    0x8(%ebp),%eax
80101f84:	8b 40 58             	mov    0x58(%eax),%eax
80101f87:	2b 45 10             	sub    0x10(%ebp),%eax
80101f8a:	89 45 14             	mov    %eax,0x14(%ebp)

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
80101f8d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80101f94:	e9 89 00 00 00       	jmp    80102022 <readi+0x144>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
80101f99:	8b 45 10             	mov    0x10(%ebp),%eax
80101f9c:	c1 e8 09             	shr    $0x9,%eax
80101f9f:	83 ec 08             	sub    $0x8,%esp
80101fa2:	50                   	push   %eax
80101fa3:	ff 75 08             	push   0x8(%ebp)
80101fa6:	e8 9d fc ff ff       	call   80101c48 <bmap>
80101fab:	83 c4 10             	add    $0x10,%esp
80101fae:	8b 55 08             	mov    0x8(%ebp),%edx
80101fb1:	8b 12                	mov    (%edx),%edx
80101fb3:	83 ec 08             	sub    $0x8,%esp
80101fb6:	50                   	push   %eax
80101fb7:	52                   	push   %edx
80101fb8:	e8 44 e2 ff ff       	call   80100201 <bread>
80101fbd:	83 c4 10             	add    $0x10,%esp
80101fc0:	89 45 f0             	mov    %eax,-0x10(%ebp)
    m = min(n - tot, BSIZE - off%BSIZE);
80101fc3:	8b 45 10             	mov    0x10(%ebp),%eax
80101fc6:	25 ff 01 00 00       	and    $0x1ff,%eax
80101fcb:	ba 00 02 00 00       	mov    $0x200,%edx
80101fd0:	29 c2                	sub    %eax,%edx
80101fd2:	8b 45 14             	mov    0x14(%ebp),%eax
80101fd5:	2b 45 f4             	sub    -0xc(%ebp),%eax
80101fd8:	39 c2                	cmp    %eax,%edx
80101fda:	0f 46 c2             	cmovbe %edx,%eax
80101fdd:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(dst, bp->data + off%BSIZE, m);
80101fe0:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101fe3:	8d 50 5c             	lea    0x5c(%eax),%edx
80101fe6:	8b 45 10             	mov    0x10(%ebp),%eax
80101fe9:	25 ff 01 00 00       	and    $0x1ff,%eax
80101fee:	01 d0                	add    %edx,%eax
80101ff0:	83 ec 04             	sub    $0x4,%esp
80101ff3:	ff 75 ec             	push   -0x14(%ebp)
80101ff6:	50                   	push   %eax
80101ff7:	ff 75 0c             	push   0xc(%ebp)
80101ffa:	e8 85 31 00 00       	call   80105184 <memmove>
80101fff:	83 c4 10             	add    $0x10,%esp
    brelse(bp);
80102002:	83 ec 0c             	sub    $0xc,%esp
80102005:	ff 75 f0             	push   -0x10(%ebp)
80102008:	e8 76 e2 ff ff       	call   80100283 <brelse>
8010200d:	83 c4 10             	add    $0x10,%esp
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
80102010:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102013:	01 45 f4             	add    %eax,-0xc(%ebp)
80102016:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102019:	01 45 10             	add    %eax,0x10(%ebp)
8010201c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010201f:	01 45 0c             	add    %eax,0xc(%ebp)
80102022:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102025:	3b 45 14             	cmp    0x14(%ebp),%eax
80102028:	0f 82 6b ff ff ff    	jb     80101f99 <readi+0xbb>
  }
  return n;
8010202e:	8b 45 14             	mov    0x14(%ebp),%eax
}
80102031:	c9                   	leave
80102032:	c3                   	ret

80102033 <writei>:
// PAGEBREAK!
// Write data to inode.
// Caller must hold ip->lock.
int
writei(struct inode *ip, char *src, uint off, uint n)
{
80102033:	55                   	push   %ebp
80102034:	89 e5                	mov    %esp,%ebp
80102036:	83 ec 18             	sub    $0x18,%esp
  uint tot, m;
  struct buf *bp;

  if(ip->type == T_DEV){
80102039:	8b 45 08             	mov    0x8(%ebp),%eax
8010203c:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80102040:	66 83 f8 03          	cmp    $0x3,%ax
80102044:	75 5c                	jne    801020a2 <writei+0x6f>
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].write)
80102046:	8b 45 08             	mov    0x8(%ebp),%eax
80102049:	0f b7 40 52          	movzwl 0x52(%eax),%eax
8010204d:	66 85 c0             	test   %ax,%ax
80102050:	78 20                	js     80102072 <writei+0x3f>
80102052:	8b 45 08             	mov    0x8(%ebp),%eax
80102055:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80102059:	66 83 f8 09          	cmp    $0x9,%ax
8010205d:	7f 13                	jg     80102072 <writei+0x3f>
8010205f:	8b 45 08             	mov    0x8(%ebp),%eax
80102062:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80102066:	98                   	cwtl
80102067:	8b 04 c5 44 4a 11 80 	mov    -0x7feeb5bc(,%eax,8),%eax
8010206e:	85 c0                	test   %eax,%eax
80102070:	75 0a                	jne    8010207c <writei+0x49>
      return -1;
80102072:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102077:	e9 3b 01 00 00       	jmp    801021b7 <writei+0x184>
    return devsw[ip->major].write(ip, src, n);
8010207c:	8b 45 08             	mov    0x8(%ebp),%eax
8010207f:	0f b7 40 52          	movzwl 0x52(%eax),%eax
80102083:	98                   	cwtl
80102084:	8b 04 c5 44 4a 11 80 	mov    -0x7feeb5bc(,%eax,8),%eax
8010208b:	8b 55 14             	mov    0x14(%ebp),%edx
8010208e:	83 ec 04             	sub    $0x4,%esp
80102091:	52                   	push   %edx
80102092:	ff 75 0c             	push   0xc(%ebp)
80102095:	ff 75 08             	push   0x8(%ebp)
80102098:	ff d0                	call   *%eax
8010209a:	83 c4 10             	add    $0x10,%esp
8010209d:	e9 15 01 00 00       	jmp    801021b7 <writei+0x184>
  }

  if(off > ip->size || off + n < off)
801020a2:	8b 45 08             	mov    0x8(%ebp),%eax
801020a5:	8b 40 58             	mov    0x58(%eax),%eax
801020a8:	3b 45 10             	cmp    0x10(%ebp),%eax
801020ab:	72 0d                	jb     801020ba <writei+0x87>
801020ad:	8b 55 10             	mov    0x10(%ebp),%edx
801020b0:	8b 45 14             	mov    0x14(%ebp),%eax
801020b3:	01 d0                	add    %edx,%eax
801020b5:	3b 45 10             	cmp    0x10(%ebp),%eax
801020b8:	73 0a                	jae    801020c4 <writei+0x91>
    return -1;
801020ba:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801020bf:	e9 f3 00 00 00       	jmp    801021b7 <writei+0x184>
  if(off + n > MAXFILE*BSIZE)
801020c4:	8b 55 10             	mov    0x10(%ebp),%edx
801020c7:	8b 45 14             	mov    0x14(%ebp),%eax
801020ca:	01 d0                	add    %edx,%eax
801020cc:	3d 00 18 01 00       	cmp    $0x11800,%eax
801020d1:	76 0a                	jbe    801020dd <writei+0xaa>
    return -1;
801020d3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801020d8:	e9 da 00 00 00       	jmp    801021b7 <writei+0x184>

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
801020dd:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801020e4:	e9 97 00 00 00       	jmp    80102180 <writei+0x14d>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
801020e9:	8b 45 10             	mov    0x10(%ebp),%eax
801020ec:	c1 e8 09             	shr    $0x9,%eax
801020ef:	83 ec 08             	sub    $0x8,%esp
801020f2:	50                   	push   %eax
801020f3:	ff 75 08             	push   0x8(%ebp)
801020f6:	e8 4d fb ff ff       	call   80101c48 <bmap>
801020fb:	83 c4 10             	add    $0x10,%esp
801020fe:	8b 55 08             	mov    0x8(%ebp),%edx
80102101:	8b 12                	mov    (%edx),%edx
80102103:	83 ec 08             	sub    $0x8,%esp
80102106:	50                   	push   %eax
80102107:	52                   	push   %edx
80102108:	e8 f4 e0 ff ff       	call   80100201 <bread>
8010210d:	83 c4 10             	add    $0x10,%esp
80102110:	89 45 f0             	mov    %eax,-0x10(%ebp)
    m = min(n - tot, BSIZE - off%BSIZE);
80102113:	8b 45 10             	mov    0x10(%ebp),%eax
80102116:	25 ff 01 00 00       	and    $0x1ff,%eax
8010211b:	ba 00 02 00 00       	mov    $0x200,%edx
80102120:	29 c2                	sub    %eax,%edx
80102122:	8b 45 14             	mov    0x14(%ebp),%eax
80102125:	2b 45 f4             	sub    -0xc(%ebp),%eax
80102128:	39 c2                	cmp    %eax,%edx
8010212a:	0f 46 c2             	cmovbe %edx,%eax
8010212d:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(bp->data + off%BSIZE, src, m);
80102130:	8b 45 f0             	mov    -0x10(%ebp),%eax
80102133:	8d 50 5c             	lea    0x5c(%eax),%edx
80102136:	8b 45 10             	mov    0x10(%ebp),%eax
80102139:	25 ff 01 00 00       	and    $0x1ff,%eax
8010213e:	01 d0                	add    %edx,%eax
80102140:	83 ec 04             	sub    $0x4,%esp
80102143:	ff 75 ec             	push   -0x14(%ebp)
80102146:	ff 75 0c             	push   0xc(%ebp)
80102149:	50                   	push   %eax
8010214a:	e8 35 30 00 00       	call   80105184 <memmove>
8010214f:	83 c4 10             	add    $0x10,%esp
    log_write(bp);
80102152:	83 ec 0c             	sub    $0xc,%esp
80102155:	ff 75 f0             	push   -0x10(%ebp)
80102158:	e8 fc 15 00 00       	call   80103759 <log_write>
8010215d:	83 c4 10             	add    $0x10,%esp
    brelse(bp);
80102160:	83 ec 0c             	sub    $0xc,%esp
80102163:	ff 75 f0             	push   -0x10(%ebp)
80102166:	e8 18 e1 ff ff       	call   80100283 <brelse>
8010216b:	83 c4 10             	add    $0x10,%esp
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
8010216e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102171:	01 45 f4             	add    %eax,-0xc(%ebp)
80102174:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102177:	01 45 10             	add    %eax,0x10(%ebp)
8010217a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010217d:	01 45 0c             	add    %eax,0xc(%ebp)
80102180:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102183:	3b 45 14             	cmp    0x14(%ebp),%eax
80102186:	0f 82 5d ff ff ff    	jb     801020e9 <writei+0xb6>
  }

  if(n > 0 && off > ip->size){
8010218c:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
80102190:	74 22                	je     801021b4 <writei+0x181>
80102192:	8b 45 08             	mov    0x8(%ebp),%eax
80102195:	8b 40 58             	mov    0x58(%eax),%eax
80102198:	3b 45 10             	cmp    0x10(%ebp),%eax
8010219b:	73 17                	jae    801021b4 <writei+0x181>
    ip->size = off;
8010219d:	8b 45 08             	mov    0x8(%ebp),%eax
801021a0:	8b 55 10             	mov    0x10(%ebp),%edx
801021a3:	89 50 58             	mov    %edx,0x58(%eax)
    iupdate(ip);
801021a6:	83 ec 0c             	sub    $0xc,%esp
801021a9:	ff 75 08             	push   0x8(%ebp)
801021ac:	e8 64 f6 ff ff       	call   80101815 <iupdate>
801021b1:	83 c4 10             	add    $0x10,%esp
  }
  return n;
801021b4:	8b 45 14             	mov    0x14(%ebp),%eax
}
801021b7:	c9                   	leave
801021b8:	c3                   	ret

801021b9 <namecmp>:
//PAGEBREAK!
// Directories

int
namecmp(const char *s, const char *t)
{
801021b9:	55                   	push   %ebp
801021ba:	89 e5                	mov    %esp,%ebp
801021bc:	83 ec 08             	sub    $0x8,%esp
  return strncmp(s, t, DIRSIZ);
801021bf:	83 ec 04             	sub    $0x4,%esp
801021c2:	6a 0e                	push   $0xe
801021c4:	ff 75 0c             	push   0xc(%ebp)
801021c7:	ff 75 08             	push   0x8(%ebp)
801021ca:	e8 4b 30 00 00       	call   8010521a <strncmp>
801021cf:	83 c4 10             	add    $0x10,%esp
}
801021d2:	c9                   	leave
801021d3:	c3                   	ret

801021d4 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
801021d4:	55                   	push   %ebp
801021d5:	89 e5                	mov    %esp,%ebp
801021d7:	83 ec 28             	sub    $0x28,%esp
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
801021da:	8b 45 08             	mov    0x8(%ebp),%eax
801021dd:	0f b7 40 50          	movzwl 0x50(%eax),%eax
801021e1:	66 83 f8 01          	cmp    $0x1,%ax
801021e5:	74 0d                	je     801021f4 <dirlookup+0x20>
    panic("dirlookup not DIR");
801021e7:	83 ec 0c             	sub    $0xc,%esp
801021ea:	68 5d a8 10 80       	push   $0x8010a85d
801021ef:	e8 b5 e3 ff ff       	call   801005a9 <panic>

  for(off = 0; off < dp->size; off += sizeof(de)){
801021f4:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801021fb:	eb 7b                	jmp    80102278 <dirlookup+0xa4>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
801021fd:	6a 10                	push   $0x10
801021ff:	ff 75 f4             	push   -0xc(%ebp)
80102202:	8d 45 e0             	lea    -0x20(%ebp),%eax
80102205:	50                   	push   %eax
80102206:	ff 75 08             	push   0x8(%ebp)
80102209:	e8 d0 fc ff ff       	call   80101ede <readi>
8010220e:	83 c4 10             	add    $0x10,%esp
80102211:	83 f8 10             	cmp    $0x10,%eax
80102214:	74 0d                	je     80102223 <dirlookup+0x4f>
      panic("dirlookup read");
80102216:	83 ec 0c             	sub    $0xc,%esp
80102219:	68 6f a8 10 80       	push   $0x8010a86f
8010221e:	e8 86 e3 ff ff       	call   801005a9 <panic>
    if(de.inum == 0)
80102223:	0f b7 45 e0          	movzwl -0x20(%ebp),%eax
80102227:	66 85 c0             	test   %ax,%ax
8010222a:	74 47                	je     80102273 <dirlookup+0x9f>
      continue;
    if(namecmp(name, de.name) == 0){
8010222c:	83 ec 08             	sub    $0x8,%esp
8010222f:	8d 45 e0             	lea    -0x20(%ebp),%eax
80102232:	83 c0 02             	add    $0x2,%eax
80102235:	50                   	push   %eax
80102236:	ff 75 0c             	push   0xc(%ebp)
80102239:	e8 7b ff ff ff       	call   801021b9 <namecmp>
8010223e:	83 c4 10             	add    $0x10,%esp
80102241:	85 c0                	test   %eax,%eax
80102243:	75 2f                	jne    80102274 <dirlookup+0xa0>
      // entry matches path element
      if(poff)
80102245:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80102249:	74 08                	je     80102253 <dirlookup+0x7f>
        *poff = off;
8010224b:	8b 45 10             	mov    0x10(%ebp),%eax
8010224e:	8b 55 f4             	mov    -0xc(%ebp),%edx
80102251:	89 10                	mov    %edx,(%eax)
      inum = de.inum;
80102253:	0f b7 45 e0          	movzwl -0x20(%ebp),%eax
80102257:	0f b7 c0             	movzwl %ax,%eax
8010225a:	89 45 f0             	mov    %eax,-0x10(%ebp)
      return iget(dp->dev, inum);
8010225d:	8b 45 08             	mov    0x8(%ebp),%eax
80102260:	8b 00                	mov    (%eax),%eax
80102262:	83 ec 08             	sub    $0x8,%esp
80102265:	ff 75 f0             	push   -0x10(%ebp)
80102268:	50                   	push   %eax
80102269:	e8 68 f6 ff ff       	call   801018d6 <iget>
8010226e:	83 c4 10             	add    $0x10,%esp
80102271:	eb 19                	jmp    8010228c <dirlookup+0xb8>
      continue;
80102273:	90                   	nop
  for(off = 0; off < dp->size; off += sizeof(de)){
80102274:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80102278:	8b 45 08             	mov    0x8(%ebp),%eax
8010227b:	8b 40 58             	mov    0x58(%eax),%eax
8010227e:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80102281:	0f 82 76 ff ff ff    	jb     801021fd <dirlookup+0x29>
    }
  }

  return 0;
80102287:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010228c:	c9                   	leave
8010228d:	c3                   	ret

8010228e <dirlink>:

// Write a new directory entry (name, inum) into the directory dp.
int
dirlink(struct inode *dp, char *name, uint inum)
{
8010228e:	55                   	push   %ebp
8010228f:	89 e5                	mov    %esp,%ebp
80102291:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;
  struct inode *ip;

  // Check that name is not present.
  if((ip = dirlookup(dp, name, 0)) != 0){
80102294:	83 ec 04             	sub    $0x4,%esp
80102297:	6a 00                	push   $0x0
80102299:	ff 75 0c             	push   0xc(%ebp)
8010229c:	ff 75 08             	push   0x8(%ebp)
8010229f:	e8 30 ff ff ff       	call   801021d4 <dirlookup>
801022a4:	83 c4 10             	add    $0x10,%esp
801022a7:	89 45 f0             	mov    %eax,-0x10(%ebp)
801022aa:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801022ae:	74 18                	je     801022c8 <dirlink+0x3a>
    iput(ip);
801022b0:	83 ec 0c             	sub    $0xc,%esp
801022b3:	ff 75 f0             	push   -0x10(%ebp)
801022b6:	e8 98 f8 ff ff       	call   80101b53 <iput>
801022bb:	83 c4 10             	add    $0x10,%esp
    return -1;
801022be:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801022c3:	e9 9c 00 00 00       	jmp    80102364 <dirlink+0xd6>
  }

  // Look for an empty dirent.
  for(off = 0; off < dp->size; off += sizeof(de)){
801022c8:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801022cf:	eb 39                	jmp    8010230a <dirlink+0x7c>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
801022d1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801022d4:	6a 10                	push   $0x10
801022d6:	50                   	push   %eax
801022d7:	8d 45 e0             	lea    -0x20(%ebp),%eax
801022da:	50                   	push   %eax
801022db:	ff 75 08             	push   0x8(%ebp)
801022de:	e8 fb fb ff ff       	call   80101ede <readi>
801022e3:	83 c4 10             	add    $0x10,%esp
801022e6:	83 f8 10             	cmp    $0x10,%eax
801022e9:	74 0d                	je     801022f8 <dirlink+0x6a>
      panic("dirlink read");
801022eb:	83 ec 0c             	sub    $0xc,%esp
801022ee:	68 7e a8 10 80       	push   $0x8010a87e
801022f3:	e8 b1 e2 ff ff       	call   801005a9 <panic>
    if(de.inum == 0)
801022f8:	0f b7 45 e0          	movzwl -0x20(%ebp),%eax
801022fc:	66 85 c0             	test   %ax,%ax
801022ff:	74 18                	je     80102319 <dirlink+0x8b>
  for(off = 0; off < dp->size; off += sizeof(de)){
80102301:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102304:	83 c0 10             	add    $0x10,%eax
80102307:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010230a:	8b 45 08             	mov    0x8(%ebp),%eax
8010230d:	8b 40 58             	mov    0x58(%eax),%eax
80102310:	8b 55 f4             	mov    -0xc(%ebp),%edx
80102313:	39 c2                	cmp    %eax,%edx
80102315:	72 ba                	jb     801022d1 <dirlink+0x43>
80102317:	eb 01                	jmp    8010231a <dirlink+0x8c>
      break;
80102319:	90                   	nop
  }

  strncpy(de.name, name, DIRSIZ);
8010231a:	83 ec 04             	sub    $0x4,%esp
8010231d:	6a 0e                	push   $0xe
8010231f:	ff 75 0c             	push   0xc(%ebp)
80102322:	8d 45 e0             	lea    -0x20(%ebp),%eax
80102325:	83 c0 02             	add    $0x2,%eax
80102328:	50                   	push   %eax
80102329:	e8 42 2f 00 00       	call   80105270 <strncpy>
8010232e:	83 c4 10             	add    $0x10,%esp
  de.inum = inum;
80102331:	8b 45 10             	mov    0x10(%ebp),%eax
80102334:	66 89 45 e0          	mov    %ax,-0x20(%ebp)
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80102338:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010233b:	6a 10                	push   $0x10
8010233d:	50                   	push   %eax
8010233e:	8d 45 e0             	lea    -0x20(%ebp),%eax
80102341:	50                   	push   %eax
80102342:	ff 75 08             	push   0x8(%ebp)
80102345:	e8 e9 fc ff ff       	call   80102033 <writei>
8010234a:	83 c4 10             	add    $0x10,%esp
8010234d:	83 f8 10             	cmp    $0x10,%eax
80102350:	74 0d                	je     8010235f <dirlink+0xd1>
    panic("dirlink");
80102352:	83 ec 0c             	sub    $0xc,%esp
80102355:	68 8b a8 10 80       	push   $0x8010a88b
8010235a:	e8 4a e2 ff ff       	call   801005a9 <panic>

  return 0;
8010235f:	b8 00 00 00 00       	mov    $0x0,%eax
}
80102364:	c9                   	leave
80102365:	c3                   	ret

80102366 <skipelem>:
//   skipelem("a", name) = "", setting name = "a"
//   skipelem("", name) = skipelem("////", name) = 0
//
static char*
skipelem(char *path, char *name)
{
80102366:	55                   	push   %ebp
80102367:	89 e5                	mov    %esp,%ebp
80102369:	83 ec 18             	sub    $0x18,%esp
  char *s;
  int len;

  while(*path == '/')
8010236c:	eb 04                	jmp    80102372 <skipelem+0xc>
    path++;
8010236e:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  while(*path == '/')
80102372:	8b 45 08             	mov    0x8(%ebp),%eax
80102375:	0f b6 00             	movzbl (%eax),%eax
80102378:	3c 2f                	cmp    $0x2f,%al
8010237a:	74 f2                	je     8010236e <skipelem+0x8>
  if(*path == 0)
8010237c:	8b 45 08             	mov    0x8(%ebp),%eax
8010237f:	0f b6 00             	movzbl (%eax),%eax
80102382:	84 c0                	test   %al,%al
80102384:	75 07                	jne    8010238d <skipelem+0x27>
    return 0;
80102386:	b8 00 00 00 00       	mov    $0x0,%eax
8010238b:	eb 77                	jmp    80102404 <skipelem+0x9e>
  s = path;
8010238d:	8b 45 08             	mov    0x8(%ebp),%eax
80102390:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(*path != '/' && *path != 0)
80102393:	eb 04                	jmp    80102399 <skipelem+0x33>
    path++;
80102395:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  while(*path != '/' && *path != 0)
80102399:	8b 45 08             	mov    0x8(%ebp),%eax
8010239c:	0f b6 00             	movzbl (%eax),%eax
8010239f:	3c 2f                	cmp    $0x2f,%al
801023a1:	74 0a                	je     801023ad <skipelem+0x47>
801023a3:	8b 45 08             	mov    0x8(%ebp),%eax
801023a6:	0f b6 00             	movzbl (%eax),%eax
801023a9:	84 c0                	test   %al,%al
801023ab:	75 e8                	jne    80102395 <skipelem+0x2f>
  len = path - s;
801023ad:	8b 45 08             	mov    0x8(%ebp),%eax
801023b0:	2b 45 f4             	sub    -0xc(%ebp),%eax
801023b3:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(len >= DIRSIZ)
801023b6:	83 7d f0 0d          	cmpl   $0xd,-0x10(%ebp)
801023ba:	7e 15                	jle    801023d1 <skipelem+0x6b>
    memmove(name, s, DIRSIZ);
801023bc:	83 ec 04             	sub    $0x4,%esp
801023bf:	6a 0e                	push   $0xe
801023c1:	ff 75 f4             	push   -0xc(%ebp)
801023c4:	ff 75 0c             	push   0xc(%ebp)
801023c7:	e8 b8 2d 00 00       	call   80105184 <memmove>
801023cc:	83 c4 10             	add    $0x10,%esp
801023cf:	eb 26                	jmp    801023f7 <skipelem+0x91>
  else {
    memmove(name, s, len);
801023d1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801023d4:	83 ec 04             	sub    $0x4,%esp
801023d7:	50                   	push   %eax
801023d8:	ff 75 f4             	push   -0xc(%ebp)
801023db:	ff 75 0c             	push   0xc(%ebp)
801023de:	e8 a1 2d 00 00       	call   80105184 <memmove>
801023e3:	83 c4 10             	add    $0x10,%esp
    name[len] = 0;
801023e6:	8b 55 f0             	mov    -0x10(%ebp),%edx
801023e9:	8b 45 0c             	mov    0xc(%ebp),%eax
801023ec:	01 d0                	add    %edx,%eax
801023ee:	c6 00 00             	movb   $0x0,(%eax)
  }
  while(*path == '/')
801023f1:	eb 04                	jmp    801023f7 <skipelem+0x91>
    path++;
801023f3:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  while(*path == '/')
801023f7:	8b 45 08             	mov    0x8(%ebp),%eax
801023fa:	0f b6 00             	movzbl (%eax),%eax
801023fd:	3c 2f                	cmp    $0x2f,%al
801023ff:	74 f2                	je     801023f3 <skipelem+0x8d>
  return path;
80102401:	8b 45 08             	mov    0x8(%ebp),%eax
}
80102404:	c9                   	leave
80102405:	c3                   	ret

80102406 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
80102406:	55                   	push   %ebp
80102407:	89 e5                	mov    %esp,%ebp
80102409:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip, *next;

  if(*path == '/')
8010240c:	8b 45 08             	mov    0x8(%ebp),%eax
8010240f:	0f b6 00             	movzbl (%eax),%eax
80102412:	3c 2f                	cmp    $0x2f,%al
80102414:	75 17                	jne    8010242d <namex+0x27>
    ip = iget(ROOTDEV, ROOTINO);
80102416:	83 ec 08             	sub    $0x8,%esp
80102419:	6a 01                	push   $0x1
8010241b:	6a 01                	push   $0x1
8010241d:	e8 b4 f4 ff ff       	call   801018d6 <iget>
80102422:	83 c4 10             	add    $0x10,%esp
80102425:	89 45 f4             	mov    %eax,-0xc(%ebp)
80102428:	e9 ba 00 00 00       	jmp    801024e7 <namex+0xe1>
  else
    ip = idup(myproc()->cwd);
8010242d:	e8 e0 1a 00 00       	call   80103f12 <myproc>
80102432:	8b 40 68             	mov    0x68(%eax),%eax
80102435:	83 ec 0c             	sub    $0xc,%esp
80102438:	50                   	push   %eax
80102439:	e8 7a f5 ff ff       	call   801019b8 <idup>
8010243e:	83 c4 10             	add    $0x10,%esp
80102441:	89 45 f4             	mov    %eax,-0xc(%ebp)

  while((path = skipelem(path, name)) != 0){
80102444:	e9 9e 00 00 00       	jmp    801024e7 <namex+0xe1>
    ilock(ip);
80102449:	83 ec 0c             	sub    $0xc,%esp
8010244c:	ff 75 f4             	push   -0xc(%ebp)
8010244f:	e8 9e f5 ff ff       	call   801019f2 <ilock>
80102454:	83 c4 10             	add    $0x10,%esp
    if(ip->type != T_DIR){
80102457:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010245a:	0f b7 40 50          	movzwl 0x50(%eax),%eax
8010245e:	66 83 f8 01          	cmp    $0x1,%ax
80102462:	74 18                	je     8010247c <namex+0x76>
      iunlockput(ip);
80102464:	83 ec 0c             	sub    $0xc,%esp
80102467:	ff 75 f4             	push   -0xc(%ebp)
8010246a:	e8 b4 f7 ff ff       	call   80101c23 <iunlockput>
8010246f:	83 c4 10             	add    $0x10,%esp
      return 0;
80102472:	b8 00 00 00 00       	mov    $0x0,%eax
80102477:	e9 a7 00 00 00       	jmp    80102523 <namex+0x11d>
    }
    if(nameiparent && *path == '\0'){
8010247c:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80102480:	74 20                	je     801024a2 <namex+0x9c>
80102482:	8b 45 08             	mov    0x8(%ebp),%eax
80102485:	0f b6 00             	movzbl (%eax),%eax
80102488:	84 c0                	test   %al,%al
8010248a:	75 16                	jne    801024a2 <namex+0x9c>
      // Stop one level early.
      iunlock(ip);
8010248c:	83 ec 0c             	sub    $0xc,%esp
8010248f:	ff 75 f4             	push   -0xc(%ebp)
80102492:	e8 6e f6 ff ff       	call   80101b05 <iunlock>
80102497:	83 c4 10             	add    $0x10,%esp
      return ip;
8010249a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010249d:	e9 81 00 00 00       	jmp    80102523 <namex+0x11d>
    }
    if((next = dirlookup(ip, name, 0)) == 0){
801024a2:	83 ec 04             	sub    $0x4,%esp
801024a5:	6a 00                	push   $0x0
801024a7:	ff 75 10             	push   0x10(%ebp)
801024aa:	ff 75 f4             	push   -0xc(%ebp)
801024ad:	e8 22 fd ff ff       	call   801021d4 <dirlookup>
801024b2:	83 c4 10             	add    $0x10,%esp
801024b5:	89 45 f0             	mov    %eax,-0x10(%ebp)
801024b8:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801024bc:	75 15                	jne    801024d3 <namex+0xcd>
      iunlockput(ip);
801024be:	83 ec 0c             	sub    $0xc,%esp
801024c1:	ff 75 f4             	push   -0xc(%ebp)
801024c4:	e8 5a f7 ff ff       	call   80101c23 <iunlockput>
801024c9:	83 c4 10             	add    $0x10,%esp
      return 0;
801024cc:	b8 00 00 00 00       	mov    $0x0,%eax
801024d1:	eb 50                	jmp    80102523 <namex+0x11d>
    }
    iunlockput(ip);
801024d3:	83 ec 0c             	sub    $0xc,%esp
801024d6:	ff 75 f4             	push   -0xc(%ebp)
801024d9:	e8 45 f7 ff ff       	call   80101c23 <iunlockput>
801024de:	83 c4 10             	add    $0x10,%esp
    ip = next;
801024e1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801024e4:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while((path = skipelem(path, name)) != 0){
801024e7:	83 ec 08             	sub    $0x8,%esp
801024ea:	ff 75 10             	push   0x10(%ebp)
801024ed:	ff 75 08             	push   0x8(%ebp)
801024f0:	e8 71 fe ff ff       	call   80102366 <skipelem>
801024f5:	83 c4 10             	add    $0x10,%esp
801024f8:	89 45 08             	mov    %eax,0x8(%ebp)
801024fb:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801024ff:	0f 85 44 ff ff ff    	jne    80102449 <namex+0x43>
  }
  if(nameiparent){
80102505:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80102509:	74 15                	je     80102520 <namex+0x11a>
    iput(ip);
8010250b:	83 ec 0c             	sub    $0xc,%esp
8010250e:	ff 75 f4             	push   -0xc(%ebp)
80102511:	e8 3d f6 ff ff       	call   80101b53 <iput>
80102516:	83 c4 10             	add    $0x10,%esp
    return 0;
80102519:	b8 00 00 00 00       	mov    $0x0,%eax
8010251e:	eb 03                	jmp    80102523 <namex+0x11d>
  }
  return ip;
80102520:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80102523:	c9                   	leave
80102524:	c3                   	ret

80102525 <namei>:

struct inode*
namei(char *path)
{
80102525:	55                   	push   %ebp
80102526:	89 e5                	mov    %esp,%ebp
80102528:	83 ec 18             	sub    $0x18,%esp
  char name[DIRSIZ];
  return namex(path, 0, name);
8010252b:	83 ec 04             	sub    $0x4,%esp
8010252e:	8d 45 ea             	lea    -0x16(%ebp),%eax
80102531:	50                   	push   %eax
80102532:	6a 00                	push   $0x0
80102534:	ff 75 08             	push   0x8(%ebp)
80102537:	e8 ca fe ff ff       	call   80102406 <namex>
8010253c:	83 c4 10             	add    $0x10,%esp
}
8010253f:	c9                   	leave
80102540:	c3                   	ret

80102541 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
80102541:	55                   	push   %ebp
80102542:	89 e5                	mov    %esp,%ebp
80102544:	83 ec 08             	sub    $0x8,%esp
  return namex(path, 1, name);
80102547:	83 ec 04             	sub    $0x4,%esp
8010254a:	ff 75 0c             	push   0xc(%ebp)
8010254d:	6a 01                	push   $0x1
8010254f:	ff 75 08             	push   0x8(%ebp)
80102552:	e8 af fe ff ff       	call   80102406 <namex>
80102557:	83 c4 10             	add    $0x10,%esp
}
8010255a:	c9                   	leave
8010255b:	c3                   	ret

8010255c <inb>:
{
8010255c:	55                   	push   %ebp
8010255d:	89 e5                	mov    %esp,%ebp
8010255f:	83 ec 14             	sub    $0x14,%esp
80102562:	8b 45 08             	mov    0x8(%ebp),%eax
80102565:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102569:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
8010256d:	89 c2                	mov    %eax,%edx
8010256f:	ec                   	in     (%dx),%al
80102570:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102573:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102577:	c9                   	leave
80102578:	c3                   	ret

80102579 <insl>:
{
80102579:	55                   	push   %ebp
8010257a:	89 e5                	mov    %esp,%ebp
8010257c:	57                   	push   %edi
8010257d:	53                   	push   %ebx
  asm volatile("cld; rep insl" :
8010257e:	8b 55 08             	mov    0x8(%ebp),%edx
80102581:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80102584:	8b 45 10             	mov    0x10(%ebp),%eax
80102587:	89 cb                	mov    %ecx,%ebx
80102589:	89 df                	mov    %ebx,%edi
8010258b:	89 c1                	mov    %eax,%ecx
8010258d:	fc                   	cld
8010258e:	f3 6d                	rep insl (%dx),%es:(%edi)
80102590:	89 c8                	mov    %ecx,%eax
80102592:	89 fb                	mov    %edi,%ebx
80102594:	89 5d 0c             	mov    %ebx,0xc(%ebp)
80102597:	89 45 10             	mov    %eax,0x10(%ebp)
}
8010259a:	90                   	nop
8010259b:	5b                   	pop    %ebx
8010259c:	5f                   	pop    %edi
8010259d:	5d                   	pop    %ebp
8010259e:	c3                   	ret

8010259f <outb>:
{
8010259f:	55                   	push   %ebp
801025a0:	89 e5                	mov    %esp,%ebp
801025a2:	83 ec 08             	sub    $0x8,%esp
801025a5:	8b 55 08             	mov    0x8(%ebp),%edx
801025a8:	8b 45 0c             	mov    0xc(%ebp),%eax
801025ab:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
801025af:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801025b2:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801025b6:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801025ba:	ee                   	out    %al,(%dx)
}
801025bb:	90                   	nop
801025bc:	c9                   	leave
801025bd:	c3                   	ret

801025be <outsl>:
{
801025be:	55                   	push   %ebp
801025bf:	89 e5                	mov    %esp,%ebp
801025c1:	56                   	push   %esi
801025c2:	53                   	push   %ebx
  asm volatile("cld; rep outsl" :
801025c3:	8b 55 08             	mov    0x8(%ebp),%edx
801025c6:	8b 4d 0c             	mov    0xc(%ebp),%ecx
801025c9:	8b 45 10             	mov    0x10(%ebp),%eax
801025cc:	89 cb                	mov    %ecx,%ebx
801025ce:	89 de                	mov    %ebx,%esi
801025d0:	89 c1                	mov    %eax,%ecx
801025d2:	fc                   	cld
801025d3:	f3 6f                	rep outsl %ds:(%esi),(%dx)
801025d5:	89 c8                	mov    %ecx,%eax
801025d7:	89 f3                	mov    %esi,%ebx
801025d9:	89 5d 0c             	mov    %ebx,0xc(%ebp)
801025dc:	89 45 10             	mov    %eax,0x10(%ebp)
}
801025df:	90                   	nop
801025e0:	5b                   	pop    %ebx
801025e1:	5e                   	pop    %esi
801025e2:	5d                   	pop    %ebp
801025e3:	c3                   	ret

801025e4 <idewait>:
static void idestart(struct buf*);

// Wait for IDE disk to become ready.
static int
idewait(int checkerr)
{
801025e4:	55                   	push   %ebp
801025e5:	89 e5                	mov    %esp,%ebp
801025e7:	83 ec 10             	sub    $0x10,%esp
  int r;

  while(((r = inb(0x1f7)) & (IDE_BSY|IDE_DRDY)) != IDE_DRDY)
801025ea:	90                   	nop
801025eb:	68 f7 01 00 00       	push   $0x1f7
801025f0:	e8 67 ff ff ff       	call   8010255c <inb>
801025f5:	83 c4 04             	add    $0x4,%esp
801025f8:	0f b6 c0             	movzbl %al,%eax
801025fb:	89 45 fc             	mov    %eax,-0x4(%ebp)
801025fe:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102601:	25 c0 00 00 00       	and    $0xc0,%eax
80102606:	83 f8 40             	cmp    $0x40,%eax
80102609:	75 e0                	jne    801025eb <idewait+0x7>
    ;
  if(checkerr && (r & (IDE_DF|IDE_ERR)) != 0)
8010260b:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
8010260f:	74 11                	je     80102622 <idewait+0x3e>
80102611:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102614:	83 e0 21             	and    $0x21,%eax
80102617:	85 c0                	test   %eax,%eax
80102619:	74 07                	je     80102622 <idewait+0x3e>
    return -1;
8010261b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102620:	eb 05                	jmp    80102627 <idewait+0x43>
  return 0;
80102622:	b8 00 00 00 00       	mov    $0x0,%eax
}
80102627:	c9                   	leave
80102628:	c3                   	ret

80102629 <ideinit>:

void
ideinit(void)
{
80102629:	55                   	push   %ebp
8010262a:	89 e5                	mov    %esp,%ebp
8010262c:	83 ec 18             	sub    $0x18,%esp
  int i;

  initlock(&idelock, "ide");
8010262f:	83 ec 08             	sub    $0x8,%esp
80102632:	68 93 a8 10 80       	push   $0x8010a893
80102637:	68 c0 70 11 80       	push   $0x801170c0
8010263c:	e8 ec 27 00 00       	call   80104e2d <initlock>
80102641:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_IDE, ncpu - 1);
80102644:	a1 80 9f 11 80       	mov    0x80119f80,%eax
80102649:	83 e8 01             	sub    $0x1,%eax
8010264c:	83 ec 08             	sub    $0x8,%esp
8010264f:	50                   	push   %eax
80102650:	6a 0e                	push   $0xe
80102652:	e8 c1 04 00 00       	call   80102b18 <ioapicenable>
80102657:	83 c4 10             	add    $0x10,%esp
  idewait(0);
8010265a:	83 ec 0c             	sub    $0xc,%esp
8010265d:	6a 00                	push   $0x0
8010265f:	e8 80 ff ff ff       	call   801025e4 <idewait>
80102664:	83 c4 10             	add    $0x10,%esp

  // Check if disk 1 is present
  outb(0x1f6, 0xe0 | (1<<4));
80102667:	83 ec 08             	sub    $0x8,%esp
8010266a:	68 f0 00 00 00       	push   $0xf0
8010266f:	68 f6 01 00 00       	push   $0x1f6
80102674:	e8 26 ff ff ff       	call   8010259f <outb>
80102679:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<1000; i++){
8010267c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80102683:	eb 24                	jmp    801026a9 <ideinit+0x80>
    if(inb(0x1f7) != 0){
80102685:	83 ec 0c             	sub    $0xc,%esp
80102688:	68 f7 01 00 00       	push   $0x1f7
8010268d:	e8 ca fe ff ff       	call   8010255c <inb>
80102692:	83 c4 10             	add    $0x10,%esp
80102695:	84 c0                	test   %al,%al
80102697:	74 0c                	je     801026a5 <ideinit+0x7c>
      havedisk1 = 1;
80102699:	c7 05 f8 70 11 80 01 	movl   $0x1,0x801170f8
801026a0:	00 00 00 
      break;
801026a3:	eb 0d                	jmp    801026b2 <ideinit+0x89>
  for(i=0; i<1000; i++){
801026a5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801026a9:	81 7d f4 e7 03 00 00 	cmpl   $0x3e7,-0xc(%ebp)
801026b0:	7e d3                	jle    80102685 <ideinit+0x5c>
    }
  }

  // Switch back to disk 0.
  outb(0x1f6, 0xe0 | (0<<4));
801026b2:	83 ec 08             	sub    $0x8,%esp
801026b5:	68 e0 00 00 00       	push   $0xe0
801026ba:	68 f6 01 00 00       	push   $0x1f6
801026bf:	e8 db fe ff ff       	call   8010259f <outb>
801026c4:	83 c4 10             	add    $0x10,%esp
}
801026c7:	90                   	nop
801026c8:	c9                   	leave
801026c9:	c3                   	ret

801026ca <idestart>:

// Start the request for b.  Caller must hold idelock.
static void
idestart(struct buf *b)
{
801026ca:	55                   	push   %ebp
801026cb:	89 e5                	mov    %esp,%ebp
801026cd:	83 ec 18             	sub    $0x18,%esp
  if(b == 0)
801026d0:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801026d4:	75 0d                	jne    801026e3 <idestart+0x19>
    panic("idestart");
801026d6:	83 ec 0c             	sub    $0xc,%esp
801026d9:	68 97 a8 10 80       	push   $0x8010a897
801026de:	e8 c6 de ff ff       	call   801005a9 <panic>
  if(b->blockno >= FSSIZE)
801026e3:	8b 45 08             	mov    0x8(%ebp),%eax
801026e6:	8b 40 08             	mov    0x8(%eax),%eax
801026e9:	3d e7 03 00 00       	cmp    $0x3e7,%eax
801026ee:	76 0d                	jbe    801026fd <idestart+0x33>
    panic("incorrect blockno");
801026f0:	83 ec 0c             	sub    $0xc,%esp
801026f3:	68 a0 a8 10 80       	push   $0x8010a8a0
801026f8:	e8 ac de ff ff       	call   801005a9 <panic>
  int sector_per_block =  BSIZE/SECTOR_SIZE;
801026fd:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
  int sector = b->blockno * sector_per_block;
80102704:	8b 45 08             	mov    0x8(%ebp),%eax
80102707:	8b 50 08             	mov    0x8(%eax),%edx
8010270a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010270d:	0f af c2             	imul   %edx,%eax
80102710:	89 45 f0             	mov    %eax,-0x10(%ebp)
  int read_cmd = (sector_per_block == 1) ? IDE_CMD_READ :  IDE_CMD_RDMUL;
80102713:	83 7d f4 01          	cmpl   $0x1,-0xc(%ebp)
80102717:	75 07                	jne    80102720 <idestart+0x56>
80102719:	b8 20 00 00 00       	mov    $0x20,%eax
8010271e:	eb 05                	jmp    80102725 <idestart+0x5b>
80102720:	b8 c4 00 00 00       	mov    $0xc4,%eax
80102725:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int write_cmd = (sector_per_block == 1) ? IDE_CMD_WRITE : IDE_CMD_WRMUL;
80102728:	83 7d f4 01          	cmpl   $0x1,-0xc(%ebp)
8010272c:	75 07                	jne    80102735 <idestart+0x6b>
8010272e:	b8 30 00 00 00       	mov    $0x30,%eax
80102733:	eb 05                	jmp    8010273a <idestart+0x70>
80102735:	b8 c5 00 00 00       	mov    $0xc5,%eax
8010273a:	89 45 e8             	mov    %eax,-0x18(%ebp)

  if (sector_per_block > 7) panic("idestart");
8010273d:	83 7d f4 07          	cmpl   $0x7,-0xc(%ebp)
80102741:	7e 0d                	jle    80102750 <idestart+0x86>
80102743:	83 ec 0c             	sub    $0xc,%esp
80102746:	68 97 a8 10 80       	push   $0x8010a897
8010274b:	e8 59 de ff ff       	call   801005a9 <panic>

  idewait(0);
80102750:	83 ec 0c             	sub    $0xc,%esp
80102753:	6a 00                	push   $0x0
80102755:	e8 8a fe ff ff       	call   801025e4 <idewait>
8010275a:	83 c4 10             	add    $0x10,%esp
  outb(0x3f6, 0);  // generate interrupt
8010275d:	83 ec 08             	sub    $0x8,%esp
80102760:	6a 00                	push   $0x0
80102762:	68 f6 03 00 00       	push   $0x3f6
80102767:	e8 33 fe ff ff       	call   8010259f <outb>
8010276c:	83 c4 10             	add    $0x10,%esp
  outb(0x1f2, sector_per_block);  // number of sectors
8010276f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102772:	0f b6 c0             	movzbl %al,%eax
80102775:	83 ec 08             	sub    $0x8,%esp
80102778:	50                   	push   %eax
80102779:	68 f2 01 00 00       	push   $0x1f2
8010277e:	e8 1c fe ff ff       	call   8010259f <outb>
80102783:	83 c4 10             	add    $0x10,%esp
  outb(0x1f3, sector & 0xff);
80102786:	8b 45 f0             	mov    -0x10(%ebp),%eax
80102789:	0f b6 c0             	movzbl %al,%eax
8010278c:	83 ec 08             	sub    $0x8,%esp
8010278f:	50                   	push   %eax
80102790:	68 f3 01 00 00       	push   $0x1f3
80102795:	e8 05 fe ff ff       	call   8010259f <outb>
8010279a:	83 c4 10             	add    $0x10,%esp
  outb(0x1f4, (sector >> 8) & 0xff);
8010279d:	8b 45 f0             	mov    -0x10(%ebp),%eax
801027a0:	c1 f8 08             	sar    $0x8,%eax
801027a3:	0f b6 c0             	movzbl %al,%eax
801027a6:	83 ec 08             	sub    $0x8,%esp
801027a9:	50                   	push   %eax
801027aa:	68 f4 01 00 00       	push   $0x1f4
801027af:	e8 eb fd ff ff       	call   8010259f <outb>
801027b4:	83 c4 10             	add    $0x10,%esp
  outb(0x1f5, (sector >> 16) & 0xff);
801027b7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801027ba:	c1 f8 10             	sar    $0x10,%eax
801027bd:	0f b6 c0             	movzbl %al,%eax
801027c0:	83 ec 08             	sub    $0x8,%esp
801027c3:	50                   	push   %eax
801027c4:	68 f5 01 00 00       	push   $0x1f5
801027c9:	e8 d1 fd ff ff       	call   8010259f <outb>
801027ce:	83 c4 10             	add    $0x10,%esp
  outb(0x1f6, 0xe0 | ((b->dev&1)<<4) | ((sector>>24)&0x0f));
801027d1:	8b 45 08             	mov    0x8(%ebp),%eax
801027d4:	8b 40 04             	mov    0x4(%eax),%eax
801027d7:	c1 e0 04             	shl    $0x4,%eax
801027da:	83 e0 10             	and    $0x10,%eax
801027dd:	89 c2                	mov    %eax,%edx
801027df:	8b 45 f0             	mov    -0x10(%ebp),%eax
801027e2:	c1 f8 18             	sar    $0x18,%eax
801027e5:	83 e0 0f             	and    $0xf,%eax
801027e8:	09 d0                	or     %edx,%eax
801027ea:	83 c8 e0             	or     $0xffffffe0,%eax
801027ed:	0f b6 c0             	movzbl %al,%eax
801027f0:	83 ec 08             	sub    $0x8,%esp
801027f3:	50                   	push   %eax
801027f4:	68 f6 01 00 00       	push   $0x1f6
801027f9:	e8 a1 fd ff ff       	call   8010259f <outb>
801027fe:	83 c4 10             	add    $0x10,%esp
  if(b->flags & B_DIRTY){
80102801:	8b 45 08             	mov    0x8(%ebp),%eax
80102804:	8b 00                	mov    (%eax),%eax
80102806:	83 e0 04             	and    $0x4,%eax
80102809:	85 c0                	test   %eax,%eax
8010280b:	74 35                	je     80102842 <idestart+0x178>
    outb(0x1f7, write_cmd);
8010280d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80102810:	0f b6 c0             	movzbl %al,%eax
80102813:	83 ec 08             	sub    $0x8,%esp
80102816:	50                   	push   %eax
80102817:	68 f7 01 00 00       	push   $0x1f7
8010281c:	e8 7e fd ff ff       	call   8010259f <outb>
80102821:	83 c4 10             	add    $0x10,%esp
    outsl(0x1f0, b->data, BSIZE/4);
80102824:	8b 45 08             	mov    0x8(%ebp),%eax
80102827:	83 c0 5c             	add    $0x5c,%eax
8010282a:	83 ec 04             	sub    $0x4,%esp
8010282d:	68 80 00 00 00       	push   $0x80
80102832:	50                   	push   %eax
80102833:	68 f0 01 00 00       	push   $0x1f0
80102838:	e8 81 fd ff ff       	call   801025be <outsl>
8010283d:	83 c4 10             	add    $0x10,%esp
  } else {
    outb(0x1f7, read_cmd);
  }
}
80102840:	eb 17                	jmp    80102859 <idestart+0x18f>
    outb(0x1f7, read_cmd);
80102842:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102845:	0f b6 c0             	movzbl %al,%eax
80102848:	83 ec 08             	sub    $0x8,%esp
8010284b:	50                   	push   %eax
8010284c:	68 f7 01 00 00       	push   $0x1f7
80102851:	e8 49 fd ff ff       	call   8010259f <outb>
80102856:	83 c4 10             	add    $0x10,%esp
}
80102859:	90                   	nop
8010285a:	c9                   	leave
8010285b:	c3                   	ret

8010285c <ideintr>:

// Interrupt handler.
void
ideintr(void)
{
8010285c:	55                   	push   %ebp
8010285d:	89 e5                	mov    %esp,%ebp
8010285f:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  // First queued buffer is the active request.
  acquire(&idelock);
80102862:	83 ec 0c             	sub    $0xc,%esp
80102865:	68 c0 70 11 80       	push   $0x801170c0
8010286a:	e8 e0 25 00 00       	call   80104e4f <acquire>
8010286f:	83 c4 10             	add    $0x10,%esp

  if((b = idequeue) == 0){
80102872:	a1 f4 70 11 80       	mov    0x801170f4,%eax
80102877:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010287a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010287e:	75 15                	jne    80102895 <ideintr+0x39>
    release(&idelock);
80102880:	83 ec 0c             	sub    $0xc,%esp
80102883:	68 c0 70 11 80       	push   $0x801170c0
80102888:	e8 30 26 00 00       	call   80104ebd <release>
8010288d:	83 c4 10             	add    $0x10,%esp
    return;
80102890:	e9 9a 00 00 00       	jmp    8010292f <ideintr+0xd3>
  }
  idequeue = b->qnext;
80102895:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102898:	8b 40 58             	mov    0x58(%eax),%eax
8010289b:	a3 f4 70 11 80       	mov    %eax,0x801170f4

  // Read data if needed.
  if(!(b->flags & B_DIRTY) && idewait(1) >= 0)
801028a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801028a3:	8b 00                	mov    (%eax),%eax
801028a5:	83 e0 04             	and    $0x4,%eax
801028a8:	85 c0                	test   %eax,%eax
801028aa:	75 2d                	jne    801028d9 <ideintr+0x7d>
801028ac:	83 ec 0c             	sub    $0xc,%esp
801028af:	6a 01                	push   $0x1
801028b1:	e8 2e fd ff ff       	call   801025e4 <idewait>
801028b6:	83 c4 10             	add    $0x10,%esp
801028b9:	85 c0                	test   %eax,%eax
801028bb:	78 1c                	js     801028d9 <ideintr+0x7d>
    insl(0x1f0, b->data, BSIZE/4);
801028bd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801028c0:	83 c0 5c             	add    $0x5c,%eax
801028c3:	83 ec 04             	sub    $0x4,%esp
801028c6:	68 80 00 00 00       	push   $0x80
801028cb:	50                   	push   %eax
801028cc:	68 f0 01 00 00       	push   $0x1f0
801028d1:	e8 a3 fc ff ff       	call   80102579 <insl>
801028d6:	83 c4 10             	add    $0x10,%esp

  // Wake process waiting for this buf.
  b->flags |= B_VALID;
801028d9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801028dc:	8b 00                	mov    (%eax),%eax
801028de:	83 c8 02             	or     $0x2,%eax
801028e1:	89 c2                	mov    %eax,%edx
801028e3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801028e6:	89 10                	mov    %edx,(%eax)
  b->flags &= ~B_DIRTY;
801028e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801028eb:	8b 00                	mov    (%eax),%eax
801028ed:	83 e0 fb             	and    $0xfffffffb,%eax
801028f0:	89 c2                	mov    %eax,%edx
801028f2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801028f5:	89 10                	mov    %edx,(%eax)
  wakeup(b);
801028f7:	83 ec 0c             	sub    $0xc,%esp
801028fa:	ff 75 f4             	push   -0xc(%ebp)
801028fd:	e8 13 22 00 00       	call   80104b15 <wakeup>
80102902:	83 c4 10             	add    $0x10,%esp

  // Start disk on next buf in queue.
  if(idequeue != 0)
80102905:	a1 f4 70 11 80       	mov    0x801170f4,%eax
8010290a:	85 c0                	test   %eax,%eax
8010290c:	74 11                	je     8010291f <ideintr+0xc3>
    idestart(idequeue);
8010290e:	a1 f4 70 11 80       	mov    0x801170f4,%eax
80102913:	83 ec 0c             	sub    $0xc,%esp
80102916:	50                   	push   %eax
80102917:	e8 ae fd ff ff       	call   801026ca <idestart>
8010291c:	83 c4 10             	add    $0x10,%esp

  release(&idelock);
8010291f:	83 ec 0c             	sub    $0xc,%esp
80102922:	68 c0 70 11 80       	push   $0x801170c0
80102927:	e8 91 25 00 00       	call   80104ebd <release>
8010292c:	83 c4 10             	add    $0x10,%esp
}
8010292f:	c9                   	leave
80102930:	c3                   	ret

80102931 <iderw>:
// Sync buf with disk.
// If B_DIRTY is set, write buf to disk, clear B_DIRTY, set B_VALID.
// Else if B_VALID is not set, read buf from disk, set B_VALID.
void
iderw(struct buf *b)
{
80102931:	55                   	push   %ebp
80102932:	89 e5                	mov    %esp,%ebp
80102934:	83 ec 18             	sub    $0x18,%esp
  struct buf **pp;
#if IDE_DEBUG
  cprintf("b->dev: %x havedisk1: %x\n",b->dev,havedisk1);
80102937:	8b 15 f8 70 11 80    	mov    0x801170f8,%edx
8010293d:	8b 45 08             	mov    0x8(%ebp),%eax
80102940:	8b 40 04             	mov    0x4(%eax),%eax
80102943:	83 ec 04             	sub    $0x4,%esp
80102946:	52                   	push   %edx
80102947:	50                   	push   %eax
80102948:	68 b2 a8 10 80       	push   $0x8010a8b2
8010294d:	e8 a2 da ff ff       	call   801003f4 <cprintf>
80102952:	83 c4 10             	add    $0x10,%esp
#endif
  if(!holdingsleep(&b->lock))
80102955:	8b 45 08             	mov    0x8(%ebp),%eax
80102958:	83 c0 0c             	add    $0xc,%eax
8010295b:	83 ec 0c             	sub    $0xc,%esp
8010295e:	50                   	push   %eax
8010295f:	e8 5a 24 00 00       	call   80104dbe <holdingsleep>
80102964:	83 c4 10             	add    $0x10,%esp
80102967:	85 c0                	test   %eax,%eax
80102969:	75 0d                	jne    80102978 <iderw+0x47>
    panic("iderw: buf not locked");
8010296b:	83 ec 0c             	sub    $0xc,%esp
8010296e:	68 cc a8 10 80       	push   $0x8010a8cc
80102973:	e8 31 dc ff ff       	call   801005a9 <panic>
  if((b->flags & (B_VALID|B_DIRTY)) == B_VALID)
80102978:	8b 45 08             	mov    0x8(%ebp),%eax
8010297b:	8b 00                	mov    (%eax),%eax
8010297d:	83 e0 06             	and    $0x6,%eax
80102980:	83 f8 02             	cmp    $0x2,%eax
80102983:	75 0d                	jne    80102992 <iderw+0x61>
    panic("iderw: nothing to do");
80102985:	83 ec 0c             	sub    $0xc,%esp
80102988:	68 e2 a8 10 80       	push   $0x8010a8e2
8010298d:	e8 17 dc ff ff       	call   801005a9 <panic>
  if(b->dev != 0 && !havedisk1)
80102992:	8b 45 08             	mov    0x8(%ebp),%eax
80102995:	8b 40 04             	mov    0x4(%eax),%eax
80102998:	85 c0                	test   %eax,%eax
8010299a:	74 16                	je     801029b2 <iderw+0x81>
8010299c:	a1 f8 70 11 80       	mov    0x801170f8,%eax
801029a1:	85 c0                	test   %eax,%eax
801029a3:	75 0d                	jne    801029b2 <iderw+0x81>
    panic("iderw: ide disk 1 not present");
801029a5:	83 ec 0c             	sub    $0xc,%esp
801029a8:	68 f7 a8 10 80       	push   $0x8010a8f7
801029ad:	e8 f7 db ff ff       	call   801005a9 <panic>

  acquire(&idelock);  //DOC:acquire-lock
801029b2:	83 ec 0c             	sub    $0xc,%esp
801029b5:	68 c0 70 11 80       	push   $0x801170c0
801029ba:	e8 90 24 00 00       	call   80104e4f <acquire>
801029bf:	83 c4 10             	add    $0x10,%esp

  // Append b to idequeue.
  b->qnext = 0;
801029c2:	8b 45 08             	mov    0x8(%ebp),%eax
801029c5:	c7 40 58 00 00 00 00 	movl   $0x0,0x58(%eax)
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
801029cc:	c7 45 f4 f4 70 11 80 	movl   $0x801170f4,-0xc(%ebp)
801029d3:	eb 0b                	jmp    801029e0 <iderw+0xaf>
801029d5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029d8:	8b 00                	mov    (%eax),%eax
801029da:	83 c0 58             	add    $0x58,%eax
801029dd:	89 45 f4             	mov    %eax,-0xc(%ebp)
801029e0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029e3:	8b 00                	mov    (%eax),%eax
801029e5:	85 c0                	test   %eax,%eax
801029e7:	75 ec                	jne    801029d5 <iderw+0xa4>
    ;
  *pp = b;
801029e9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029ec:	8b 55 08             	mov    0x8(%ebp),%edx
801029ef:	89 10                	mov    %edx,(%eax)

  // Start disk if necessary.
  if(idequeue == b)
801029f1:	a1 f4 70 11 80       	mov    0x801170f4,%eax
801029f6:	39 45 08             	cmp    %eax,0x8(%ebp)
801029f9:	75 23                	jne    80102a1e <iderw+0xed>
    idestart(b);
801029fb:	83 ec 0c             	sub    $0xc,%esp
801029fe:	ff 75 08             	push   0x8(%ebp)
80102a01:	e8 c4 fc ff ff       	call   801026ca <idestart>
80102a06:	83 c4 10             	add    $0x10,%esp

  // Wait for request to finish.
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
80102a09:	eb 13                	jmp    80102a1e <iderw+0xed>
    sleep(b, &idelock);
80102a0b:	83 ec 08             	sub    $0x8,%esp
80102a0e:	68 c0 70 11 80       	push   $0x801170c0
80102a13:	ff 75 08             	push   0x8(%ebp)
80102a16:	e8 10 20 00 00       	call   80104a2b <sleep>
80102a1b:	83 c4 10             	add    $0x10,%esp
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
80102a1e:	8b 45 08             	mov    0x8(%ebp),%eax
80102a21:	8b 00                	mov    (%eax),%eax
80102a23:	83 e0 06             	and    $0x6,%eax
80102a26:	83 f8 02             	cmp    $0x2,%eax
80102a29:	75 e0                	jne    80102a0b <iderw+0xda>
  }


  release(&idelock);
80102a2b:	83 ec 0c             	sub    $0xc,%esp
80102a2e:	68 c0 70 11 80       	push   $0x801170c0
80102a33:	e8 85 24 00 00       	call   80104ebd <release>
80102a38:	83 c4 10             	add    $0x10,%esp
}
80102a3b:	90                   	nop
80102a3c:	c9                   	leave
80102a3d:	c3                   	ret

80102a3e <ioapicread>:
  uint data;
};

static uint
ioapicread(int reg)
{
80102a3e:	55                   	push   %ebp
80102a3f:	89 e5                	mov    %esp,%ebp
  ioapic->reg = reg;
80102a41:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a46:	8b 55 08             	mov    0x8(%ebp),%edx
80102a49:	89 10                	mov    %edx,(%eax)
  return ioapic->data;
80102a4b:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a50:	8b 40 10             	mov    0x10(%eax),%eax
}
80102a53:	5d                   	pop    %ebp
80102a54:	c3                   	ret

80102a55 <ioapicwrite>:

static void
ioapicwrite(int reg, uint data)
{
80102a55:	55                   	push   %ebp
80102a56:	89 e5                	mov    %esp,%ebp
  ioapic->reg = reg;
80102a58:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a5d:	8b 55 08             	mov    0x8(%ebp),%edx
80102a60:	89 10                	mov    %edx,(%eax)
  ioapic->data = data;
80102a62:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a67:	8b 55 0c             	mov    0xc(%ebp),%edx
80102a6a:	89 50 10             	mov    %edx,0x10(%eax)
}
80102a6d:	90                   	nop
80102a6e:	5d                   	pop    %ebp
80102a6f:	c3                   	ret

80102a70 <ioapicinit>:

void
ioapicinit(void)
{
80102a70:	55                   	push   %ebp
80102a71:	89 e5                	mov    %esp,%ebp
80102a73:	83 ec 18             	sub    $0x18,%esp
  int i, id, maxintr;

  ioapic = (volatile struct ioapic*)IOAPIC;
80102a76:	c7 05 fc 70 11 80 00 	movl   $0xfec00000,0x801170fc
80102a7d:	00 c0 fe 
  maxintr = (ioapicread(REG_VER) >> 16) & 0xFF;
80102a80:	6a 01                	push   $0x1
80102a82:	e8 b7 ff ff ff       	call   80102a3e <ioapicread>
80102a87:	83 c4 04             	add    $0x4,%esp
80102a8a:	c1 e8 10             	shr    $0x10,%eax
80102a8d:	25 ff 00 00 00       	and    $0xff,%eax
80102a92:	89 45 f0             	mov    %eax,-0x10(%ebp)
  id = ioapicread(REG_ID) >> 24;
80102a95:	6a 00                	push   $0x0
80102a97:	e8 a2 ff ff ff       	call   80102a3e <ioapicread>
80102a9c:	83 c4 04             	add    $0x4,%esp
80102a9f:	c1 e8 18             	shr    $0x18,%eax
80102aa2:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if(id != ioapicid)
80102aa5:	0f b6 05 84 9f 11 80 	movzbl 0x80119f84,%eax
80102aac:	0f b6 c0             	movzbl %al,%eax
80102aaf:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80102ab2:	74 10                	je     80102ac4 <ioapicinit+0x54>
    cprintf("ioapicinit: id isn't equal to ioapicid; not a MP\n");
80102ab4:	83 ec 0c             	sub    $0xc,%esp
80102ab7:	68 18 a9 10 80       	push   $0x8010a918
80102abc:	e8 33 d9 ff ff       	call   801003f4 <cprintf>
80102ac1:	83 c4 10             	add    $0x10,%esp

  // Mark all interrupts edge-triggered, active high, disabled,
  // and not routed to any CPUs.
  for(i = 0; i <= maxintr; i++){
80102ac4:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80102acb:	eb 3f                	jmp    80102b0c <ioapicinit+0x9c>
    ioapicwrite(REG_TABLE+2*i, INT_DISABLED | (T_IRQ0 + i));
80102acd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102ad0:	83 c0 20             	add    $0x20,%eax
80102ad3:	0d 00 00 01 00       	or     $0x10000,%eax
80102ad8:	89 c2                	mov    %eax,%edx
80102ada:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102add:	83 c0 08             	add    $0x8,%eax
80102ae0:	01 c0                	add    %eax,%eax
80102ae2:	83 ec 08             	sub    $0x8,%esp
80102ae5:	52                   	push   %edx
80102ae6:	50                   	push   %eax
80102ae7:	e8 69 ff ff ff       	call   80102a55 <ioapicwrite>
80102aec:	83 c4 10             	add    $0x10,%esp
    ioapicwrite(REG_TABLE+2*i+1, 0);
80102aef:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102af2:	83 c0 08             	add    $0x8,%eax
80102af5:	01 c0                	add    %eax,%eax
80102af7:	83 c0 01             	add    $0x1,%eax
80102afa:	83 ec 08             	sub    $0x8,%esp
80102afd:	6a 00                	push   $0x0
80102aff:	50                   	push   %eax
80102b00:	e8 50 ff ff ff       	call   80102a55 <ioapicwrite>
80102b05:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i <= maxintr; i++){
80102b08:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80102b0c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102b0f:	3b 45 f0             	cmp    -0x10(%ebp),%eax
80102b12:	7e b9                	jle    80102acd <ioapicinit+0x5d>
  }
}
80102b14:	90                   	nop
80102b15:	90                   	nop
80102b16:	c9                   	leave
80102b17:	c3                   	ret

80102b18 <ioapicenable>:

void
ioapicenable(int irq, int cpunum)
{
80102b18:	55                   	push   %ebp
80102b19:	89 e5                	mov    %esp,%ebp
  // Mark interrupt edge-triggered, active high,
  // enabled, and routed to the given cpunum,
  // which happens to be that cpu's APIC ID.
  ioapicwrite(REG_TABLE+2*irq, T_IRQ0 + irq);
80102b1b:	8b 45 08             	mov    0x8(%ebp),%eax
80102b1e:	83 c0 20             	add    $0x20,%eax
80102b21:	89 c2                	mov    %eax,%edx
80102b23:	8b 45 08             	mov    0x8(%ebp),%eax
80102b26:	83 c0 08             	add    $0x8,%eax
80102b29:	01 c0                	add    %eax,%eax
80102b2b:	52                   	push   %edx
80102b2c:	50                   	push   %eax
80102b2d:	e8 23 ff ff ff       	call   80102a55 <ioapicwrite>
80102b32:	83 c4 08             	add    $0x8,%esp
  ioapicwrite(REG_TABLE+2*irq+1, cpunum << 24);
80102b35:	8b 45 0c             	mov    0xc(%ebp),%eax
80102b38:	c1 e0 18             	shl    $0x18,%eax
80102b3b:	89 c2                	mov    %eax,%edx
80102b3d:	8b 45 08             	mov    0x8(%ebp),%eax
80102b40:	83 c0 08             	add    $0x8,%eax
80102b43:	01 c0                	add    %eax,%eax
80102b45:	83 c0 01             	add    $0x1,%eax
80102b48:	52                   	push   %edx
80102b49:	50                   	push   %eax
80102b4a:	e8 06 ff ff ff       	call   80102a55 <ioapicwrite>
80102b4f:	83 c4 08             	add    $0x8,%esp
}
80102b52:	90                   	nop
80102b53:	c9                   	leave
80102b54:	c3                   	ret

80102b55 <kinit1>:
// the pages mapped by entrypgdir on free list.
// 2. main() calls kinit2() with the rest of the physical pages
// after installing a full page table that maps them on all cores.
void
kinit1(void *vstart, void *vend)
{
80102b55:	55                   	push   %ebp
80102b56:	89 e5                	mov    %esp,%ebp
80102b58:	83 ec 08             	sub    $0x8,%esp
  initlock(&kmem.lock, "kmem");
80102b5b:	83 ec 08             	sub    $0x8,%esp
80102b5e:	68 4a a9 10 80       	push   $0x8010a94a
80102b63:	68 00 71 11 80       	push   $0x80117100
80102b68:	e8 c0 22 00 00       	call   80104e2d <initlock>
80102b6d:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 0;
80102b70:	c7 05 34 71 11 80 00 	movl   $0x0,0x80117134
80102b77:	00 00 00 
  freerange(vstart, vend);
80102b7a:	83 ec 08             	sub    $0x8,%esp
80102b7d:	ff 75 0c             	push   0xc(%ebp)
80102b80:	ff 75 08             	push   0x8(%ebp)
80102b83:	e8 2a 00 00 00       	call   80102bb2 <freerange>
80102b88:	83 c4 10             	add    $0x10,%esp
}
80102b8b:	90                   	nop
80102b8c:	c9                   	leave
80102b8d:	c3                   	ret

80102b8e <kinit2>:

void
kinit2(void *vstart, void *vend)
{
80102b8e:	55                   	push   %ebp
80102b8f:	89 e5                	mov    %esp,%ebp
80102b91:	83 ec 08             	sub    $0x8,%esp
  freerange(vstart, vend);
80102b94:	83 ec 08             	sub    $0x8,%esp
80102b97:	ff 75 0c             	push   0xc(%ebp)
80102b9a:	ff 75 08             	push   0x8(%ebp)
80102b9d:	e8 10 00 00 00       	call   80102bb2 <freerange>
80102ba2:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 1;
80102ba5:	c7 05 34 71 11 80 01 	movl   $0x1,0x80117134
80102bac:	00 00 00 
}
80102baf:	90                   	nop
80102bb0:	c9                   	leave
80102bb1:	c3                   	ret

80102bb2 <freerange>:

void
freerange(void *vstart, void *vend)
{
80102bb2:	55                   	push   %ebp
80102bb3:	89 e5                	mov    %esp,%ebp
80102bb5:	83 ec 18             	sub    $0x18,%esp
  char *p;
  p = (char*)PGROUNDUP((uint)vstart);
80102bb8:	8b 45 08             	mov    0x8(%ebp),%eax
80102bbb:	05 ff 0f 00 00       	add    $0xfff,%eax
80102bc0:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80102bc5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80102bc8:	eb 15                	jmp    80102bdf <freerange+0x2d>
    kfree(p);
80102bca:	83 ec 0c             	sub    $0xc,%esp
80102bcd:	ff 75 f4             	push   -0xc(%ebp)
80102bd0:	e8 1b 00 00 00       	call   80102bf0 <kfree>
80102bd5:	83 c4 10             	add    $0x10,%esp
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80102bd8:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80102bdf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102be2:	05 00 10 00 00       	add    $0x1000,%eax
80102be7:	39 45 0c             	cmp    %eax,0xc(%ebp)
80102bea:	73 de                	jae    80102bca <freerange+0x18>
}
80102bec:	90                   	nop
80102bed:	90                   	nop
80102bee:	c9                   	leave
80102bef:	c3                   	ret

80102bf0 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(char *v)
{
80102bf0:	55                   	push   %ebp
80102bf1:	89 e5                	mov    %esp,%ebp
80102bf3:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if((uint)v % PGSIZE || v < end || V2P(v) >= PHYSTOP)
80102bf6:	8b 45 08             	mov    0x8(%ebp),%eax
80102bf9:	25 ff 0f 00 00       	and    $0xfff,%eax
80102bfe:	85 c0                	test   %eax,%eax
80102c00:	75 18                	jne    80102c1a <kfree+0x2a>
80102c02:	81 7d 08 00 c0 11 80 	cmpl   $0x8011c000,0x8(%ebp)
80102c09:	72 0f                	jb     80102c1a <kfree+0x2a>
80102c0b:	8b 45 08             	mov    0x8(%ebp),%eax
80102c0e:	05 00 00 00 80       	add    $0x80000000,%eax
80102c13:	3d ff ff ff 1f       	cmp    $0x1fffffff,%eax
80102c18:	76 0d                	jbe    80102c27 <kfree+0x37>
    panic("kfree");
80102c1a:	83 ec 0c             	sub    $0xc,%esp
80102c1d:	68 4f a9 10 80       	push   $0x8010a94f
80102c22:	e8 82 d9 ff ff       	call   801005a9 <panic>

  // Fill with junk to catch dangling refs.
  memset(v, 1, PGSIZE);
80102c27:	83 ec 04             	sub    $0x4,%esp
80102c2a:	68 00 10 00 00       	push   $0x1000
80102c2f:	6a 01                	push   $0x1
80102c31:	ff 75 08             	push   0x8(%ebp)
80102c34:	e8 8c 24 00 00       	call   801050c5 <memset>
80102c39:	83 c4 10             	add    $0x10,%esp

  if(kmem.use_lock)
80102c3c:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c41:	85 c0                	test   %eax,%eax
80102c43:	74 10                	je     80102c55 <kfree+0x65>
    acquire(&kmem.lock);
80102c45:	83 ec 0c             	sub    $0xc,%esp
80102c48:	68 00 71 11 80       	push   $0x80117100
80102c4d:	e8 fd 21 00 00       	call   80104e4f <acquire>
80102c52:	83 c4 10             	add    $0x10,%esp
  r = (struct run*)v;
80102c55:	8b 45 08             	mov    0x8(%ebp),%eax
80102c58:	89 45 f4             	mov    %eax,-0xc(%ebp)
  r->next = kmem.freelist;
80102c5b:	8b 15 38 71 11 80    	mov    0x80117138,%edx
80102c61:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102c64:	89 10                	mov    %edx,(%eax)
  kmem.freelist = r;
80102c66:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102c69:	a3 38 71 11 80       	mov    %eax,0x80117138
  if(kmem.use_lock)
80102c6e:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c73:	85 c0                	test   %eax,%eax
80102c75:	74 10                	je     80102c87 <kfree+0x97>
    release(&kmem.lock);
80102c77:	83 ec 0c             	sub    $0xc,%esp
80102c7a:	68 00 71 11 80       	push   $0x80117100
80102c7f:	e8 39 22 00 00       	call   80104ebd <release>
80102c84:	83 c4 10             	add    $0x10,%esp
}
80102c87:	90                   	nop
80102c88:	c9                   	leave
80102c89:	c3                   	ret

80102c8a <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
char*
kalloc(void)
{
80102c8a:	55                   	push   %ebp
80102c8b:	89 e5                	mov    %esp,%ebp
80102c8d:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if(kmem.use_lock)
80102c90:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c95:	85 c0                	test   %eax,%eax
80102c97:	74 10                	je     80102ca9 <kalloc+0x1f>
    acquire(&kmem.lock);
80102c99:	83 ec 0c             	sub    $0xc,%esp
80102c9c:	68 00 71 11 80       	push   $0x80117100
80102ca1:	e8 a9 21 00 00       	call   80104e4f <acquire>
80102ca6:	83 c4 10             	add    $0x10,%esp
  r = kmem.freelist;
80102ca9:	a1 38 71 11 80       	mov    0x80117138,%eax
80102cae:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(r)
80102cb1:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80102cb5:	74 0a                	je     80102cc1 <kalloc+0x37>
    kmem.freelist = r->next;
80102cb7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102cba:	8b 00                	mov    (%eax),%eax
80102cbc:	a3 38 71 11 80       	mov    %eax,0x80117138
  if(kmem.use_lock)
80102cc1:	a1 34 71 11 80       	mov    0x80117134,%eax
80102cc6:	85 c0                	test   %eax,%eax
80102cc8:	74 10                	je     80102cda <kalloc+0x50>
    release(&kmem.lock);
80102cca:	83 ec 0c             	sub    $0xc,%esp
80102ccd:	68 00 71 11 80       	push   $0x80117100
80102cd2:	e8 e6 21 00 00       	call   80104ebd <release>
80102cd7:	83 c4 10             	add    $0x10,%esp
  return (char*)r;
80102cda:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80102cdd:	c9                   	leave
80102cde:	c3                   	ret

80102cdf <inb>:
{
80102cdf:	55                   	push   %ebp
80102ce0:	89 e5                	mov    %esp,%ebp
80102ce2:	83 ec 14             	sub    $0x14,%esp
80102ce5:	8b 45 08             	mov    0x8(%ebp),%eax
80102ce8:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102cec:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102cf0:	89 c2                	mov    %eax,%edx
80102cf2:	ec                   	in     (%dx),%al
80102cf3:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102cf6:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102cfa:	c9                   	leave
80102cfb:	c3                   	ret

80102cfc <kbdgetc>:
#include "defs.h"
#include "kbd.h"

int
kbdgetc(void)
{
80102cfc:	55                   	push   %ebp
80102cfd:	89 e5                	mov    %esp,%ebp
80102cff:	83 ec 10             	sub    $0x10,%esp
  static uchar *charcode[4] = {
    normalmap, shiftmap, ctlmap, ctlmap
  };
  uint st, data, c;

  st = inb(KBSTATP);
80102d02:	6a 64                	push   $0x64
80102d04:	e8 d6 ff ff ff       	call   80102cdf <inb>
80102d09:	83 c4 04             	add    $0x4,%esp
80102d0c:	0f b6 c0             	movzbl %al,%eax
80102d0f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((st & KBS_DIB) == 0)
80102d12:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102d15:	83 e0 01             	and    $0x1,%eax
80102d18:	85 c0                	test   %eax,%eax
80102d1a:	75 0a                	jne    80102d26 <kbdgetc+0x2a>
    return -1;
80102d1c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102d21:	e9 23 01 00 00       	jmp    80102e49 <kbdgetc+0x14d>
  data = inb(KBDATAP);
80102d26:	6a 60                	push   $0x60
80102d28:	e8 b2 ff ff ff       	call   80102cdf <inb>
80102d2d:	83 c4 04             	add    $0x4,%esp
80102d30:	0f b6 c0             	movzbl %al,%eax
80102d33:	89 45 fc             	mov    %eax,-0x4(%ebp)

  if(data == 0xE0){
80102d36:	81 7d fc e0 00 00 00 	cmpl   $0xe0,-0x4(%ebp)
80102d3d:	75 17                	jne    80102d56 <kbdgetc+0x5a>
    shift |= E0ESC;
80102d3f:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d44:	83 c8 40             	or     $0x40,%eax
80102d47:	a3 3c 71 11 80       	mov    %eax,0x8011713c
    return 0;
80102d4c:	b8 00 00 00 00       	mov    $0x0,%eax
80102d51:	e9 f3 00 00 00       	jmp    80102e49 <kbdgetc+0x14d>
  } else if(data & 0x80){
80102d56:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d59:	25 80 00 00 00       	and    $0x80,%eax
80102d5e:	85 c0                	test   %eax,%eax
80102d60:	74 45                	je     80102da7 <kbdgetc+0xab>
    // Key released
    data = (shift & E0ESC ? data : data & 0x7F);
80102d62:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d67:	83 e0 40             	and    $0x40,%eax
80102d6a:	85 c0                	test   %eax,%eax
80102d6c:	75 08                	jne    80102d76 <kbdgetc+0x7a>
80102d6e:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d71:	83 e0 7f             	and    $0x7f,%eax
80102d74:	eb 03                	jmp    80102d79 <kbdgetc+0x7d>
80102d76:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d79:	89 45 fc             	mov    %eax,-0x4(%ebp)
    shift &= ~(shiftcode[data] | E0ESC);
80102d7c:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d7f:	05 20 d0 10 80       	add    $0x8010d020,%eax
80102d84:	0f b6 00             	movzbl (%eax),%eax
80102d87:	83 c8 40             	or     $0x40,%eax
80102d8a:	0f b6 c0             	movzbl %al,%eax
80102d8d:	f7 d0                	not    %eax
80102d8f:	89 c2                	mov    %eax,%edx
80102d91:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d96:	21 d0                	and    %edx,%eax
80102d98:	a3 3c 71 11 80       	mov    %eax,0x8011713c
    return 0;
80102d9d:	b8 00 00 00 00       	mov    $0x0,%eax
80102da2:	e9 a2 00 00 00       	jmp    80102e49 <kbdgetc+0x14d>
  } else if(shift & E0ESC){
80102da7:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102dac:	83 e0 40             	and    $0x40,%eax
80102daf:	85 c0                	test   %eax,%eax
80102db1:	74 14                	je     80102dc7 <kbdgetc+0xcb>
    // Last character was an E0 escape; or with 0x80
    data |= 0x80;
80102db3:	81 4d fc 80 00 00 00 	orl    $0x80,-0x4(%ebp)
    shift &= ~E0ESC;
80102dba:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102dbf:	83 e0 bf             	and    $0xffffffbf,%eax
80102dc2:	a3 3c 71 11 80       	mov    %eax,0x8011713c
  }

  shift |= shiftcode[data];
80102dc7:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102dca:	05 20 d0 10 80       	add    $0x8010d020,%eax
80102dcf:	0f b6 00             	movzbl (%eax),%eax
80102dd2:	0f b6 d0             	movzbl %al,%edx
80102dd5:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102dda:	09 d0                	or     %edx,%eax
80102ddc:	a3 3c 71 11 80       	mov    %eax,0x8011713c
  shift ^= togglecode[data];
80102de1:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102de4:	05 20 d1 10 80       	add    $0x8010d120,%eax
80102de9:	0f b6 00             	movzbl (%eax),%eax
80102dec:	0f b6 d0             	movzbl %al,%edx
80102def:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102df4:	31 d0                	xor    %edx,%eax
80102df6:	a3 3c 71 11 80       	mov    %eax,0x8011713c
  c = charcode[shift & (CTL | SHIFT)][data];
80102dfb:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102e00:	83 e0 03             	and    $0x3,%eax
80102e03:	8b 14 85 20 d5 10 80 	mov    -0x7fef2ae0(,%eax,4),%edx
80102e0a:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e0d:	01 d0                	add    %edx,%eax
80102e0f:	0f b6 00             	movzbl (%eax),%eax
80102e12:	0f b6 c0             	movzbl %al,%eax
80102e15:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(shift & CAPSLOCK){
80102e18:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102e1d:	83 e0 08             	and    $0x8,%eax
80102e20:	85 c0                	test   %eax,%eax
80102e22:	74 22                	je     80102e46 <kbdgetc+0x14a>
    if('a' <= c && c <= 'z')
80102e24:	83 7d f8 60          	cmpl   $0x60,-0x8(%ebp)
80102e28:	76 0c                	jbe    80102e36 <kbdgetc+0x13a>
80102e2a:	83 7d f8 7a          	cmpl   $0x7a,-0x8(%ebp)
80102e2e:	77 06                	ja     80102e36 <kbdgetc+0x13a>
      c += 'A' - 'a';
80102e30:	83 6d f8 20          	subl   $0x20,-0x8(%ebp)
80102e34:	eb 10                	jmp    80102e46 <kbdgetc+0x14a>
    else if('A' <= c && c <= 'Z')
80102e36:	83 7d f8 40          	cmpl   $0x40,-0x8(%ebp)
80102e3a:	76 0a                	jbe    80102e46 <kbdgetc+0x14a>
80102e3c:	83 7d f8 5a          	cmpl   $0x5a,-0x8(%ebp)
80102e40:	77 04                	ja     80102e46 <kbdgetc+0x14a>
      c += 'a' - 'A';
80102e42:	83 45 f8 20          	addl   $0x20,-0x8(%ebp)
  }
  return c;
80102e46:	8b 45 f8             	mov    -0x8(%ebp),%eax
}
80102e49:	c9                   	leave
80102e4a:	c3                   	ret

80102e4b <kbdintr>:

void
kbdintr(void)
{
80102e4b:	55                   	push   %ebp
80102e4c:	89 e5                	mov    %esp,%ebp
80102e4e:	83 ec 08             	sub    $0x8,%esp
  consoleintr(kbdgetc);
80102e51:	83 ec 0c             	sub    $0xc,%esp
80102e54:	68 fc 2c 10 80       	push   $0x80102cfc
80102e59:	e8 78 d9 ff ff       	call   801007d6 <consoleintr>
80102e5e:	83 c4 10             	add    $0x10,%esp
}
80102e61:	90                   	nop
80102e62:	c9                   	leave
80102e63:	c3                   	ret

80102e64 <inb>:
{
80102e64:	55                   	push   %ebp
80102e65:	89 e5                	mov    %esp,%ebp
80102e67:	83 ec 14             	sub    $0x14,%esp
80102e6a:	8b 45 08             	mov    0x8(%ebp),%eax
80102e6d:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102e71:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102e75:	89 c2                	mov    %eax,%edx
80102e77:	ec                   	in     (%dx),%al
80102e78:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102e7b:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102e7f:	c9                   	leave
80102e80:	c3                   	ret

80102e81 <outb>:
{
80102e81:	55                   	push   %ebp
80102e82:	89 e5                	mov    %esp,%ebp
80102e84:	83 ec 08             	sub    $0x8,%esp
80102e87:	8b 55 08             	mov    0x8(%ebp),%edx
80102e8a:	8b 45 0c             	mov    0xc(%ebp),%eax
80102e8d:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
80102e91:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80102e94:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80102e98:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80102e9c:	ee                   	out    %al,(%dx)
}
80102e9d:	90                   	nop
80102e9e:	c9                   	leave
80102e9f:	c3                   	ret

80102ea0 <lapicw>:
volatile uint *lapic;  // Initialized in mp.c

//PAGEBREAK!
static void
lapicw(int index, int value)
{
80102ea0:	55                   	push   %ebp
80102ea1:	89 e5                	mov    %esp,%ebp
  lapic[index] = value;
80102ea3:	a1 40 71 11 80       	mov    0x80117140,%eax
80102ea8:	8b 55 08             	mov    0x8(%ebp),%edx
80102eab:	c1 e2 02             	shl    $0x2,%edx
80102eae:	01 c2                	add    %eax,%edx
80102eb0:	8b 45 0c             	mov    0xc(%ebp),%eax
80102eb3:	89 02                	mov    %eax,(%edx)
  lapic[ID];  // wait for write to finish, by reading
80102eb5:	a1 40 71 11 80       	mov    0x80117140,%eax
80102eba:	83 c0 20             	add    $0x20,%eax
80102ebd:	8b 00                	mov    (%eax),%eax
}
80102ebf:	90                   	nop
80102ec0:	5d                   	pop    %ebp
80102ec1:	c3                   	ret

80102ec2 <lapicinit>:

void
lapicinit(void)
{
80102ec2:	55                   	push   %ebp
80102ec3:	89 e5                	mov    %esp,%ebp
  if(!lapic)
80102ec5:	a1 40 71 11 80       	mov    0x80117140,%eax
80102eca:	85 c0                	test   %eax,%eax
80102ecc:	0f 84 09 01 00 00    	je     80102fdb <lapicinit+0x119>
    return;

  // Enable local APIC; set spurious interrupt vector.
  lapicw(SVR, ENABLE | (T_IRQ0 + IRQ_SPURIOUS));
80102ed2:	68 3f 01 00 00       	push   $0x13f
80102ed7:	6a 3c                	push   $0x3c
80102ed9:	e8 c2 ff ff ff       	call   80102ea0 <lapicw>
80102ede:	83 c4 08             	add    $0x8,%esp

  // The timer repeatedly counts down at bus frequency
  // from lapic[TICR] and then issues an interrupt.
  // If xv6 cared more about precise timekeeping,
  // TICR would be calibrated using an external time source.
  lapicw(TDCR, X1);
80102ee1:	6a 0b                	push   $0xb
80102ee3:	68 f8 00 00 00       	push   $0xf8
80102ee8:	e8 b3 ff ff ff       	call   80102ea0 <lapicw>
80102eed:	83 c4 08             	add    $0x8,%esp
  lapicw(TIMER, PERIODIC | (T_IRQ0 + IRQ_TIMER));
80102ef0:	68 20 00 02 00       	push   $0x20020
80102ef5:	68 c8 00 00 00       	push   $0xc8
80102efa:	e8 a1 ff ff ff       	call   80102ea0 <lapicw>
80102eff:	83 c4 08             	add    $0x8,%esp
  lapicw(TICR, 10000000);
80102f02:	68 80 96 98 00       	push   $0x989680
80102f07:	68 e0 00 00 00       	push   $0xe0
80102f0c:	e8 8f ff ff ff       	call   80102ea0 <lapicw>
80102f11:	83 c4 08             	add    $0x8,%esp

  // Disable logical interrupt lines.
  lapicw(LINT0, MASKED);
80102f14:	68 00 00 01 00       	push   $0x10000
80102f19:	68 d4 00 00 00       	push   $0xd4
80102f1e:	e8 7d ff ff ff       	call   80102ea0 <lapicw>
80102f23:	83 c4 08             	add    $0x8,%esp
  lapicw(LINT1, MASKED);
80102f26:	68 00 00 01 00       	push   $0x10000
80102f2b:	68 d8 00 00 00       	push   $0xd8
80102f30:	e8 6b ff ff ff       	call   80102ea0 <lapicw>
80102f35:	83 c4 08             	add    $0x8,%esp

  // Disable performance counter overflow interrupts
  // on machines that provide that interrupt entry.
  if(((lapic[VER]>>16) & 0xFF) >= 4)
80102f38:	a1 40 71 11 80       	mov    0x80117140,%eax
80102f3d:	83 c0 30             	add    $0x30,%eax
80102f40:	8b 00                	mov    (%eax),%eax
80102f42:	25 00 00 fc 00       	and    $0xfc0000,%eax
80102f47:	85 c0                	test   %eax,%eax
80102f49:	74 12                	je     80102f5d <lapicinit+0x9b>
    lapicw(PCINT, MASKED);
80102f4b:	68 00 00 01 00       	push   $0x10000
80102f50:	68 d0 00 00 00       	push   $0xd0
80102f55:	e8 46 ff ff ff       	call   80102ea0 <lapicw>
80102f5a:	83 c4 08             	add    $0x8,%esp

  // Map error interrupt to IRQ_ERROR.
  lapicw(ERROR, T_IRQ0 + IRQ_ERROR);
80102f5d:	6a 33                	push   $0x33
80102f5f:	68 dc 00 00 00       	push   $0xdc
80102f64:	e8 37 ff ff ff       	call   80102ea0 <lapicw>
80102f69:	83 c4 08             	add    $0x8,%esp

  // Clear error status register (requires back-to-back writes).
  lapicw(ESR, 0);
80102f6c:	6a 00                	push   $0x0
80102f6e:	68 a0 00 00 00       	push   $0xa0
80102f73:	e8 28 ff ff ff       	call   80102ea0 <lapicw>
80102f78:	83 c4 08             	add    $0x8,%esp
  lapicw(ESR, 0);
80102f7b:	6a 00                	push   $0x0
80102f7d:	68 a0 00 00 00       	push   $0xa0
80102f82:	e8 19 ff ff ff       	call   80102ea0 <lapicw>
80102f87:	83 c4 08             	add    $0x8,%esp

  // Ack any outstanding interrupts.
  lapicw(EOI, 0);
80102f8a:	6a 00                	push   $0x0
80102f8c:	6a 2c                	push   $0x2c
80102f8e:	e8 0d ff ff ff       	call   80102ea0 <lapicw>
80102f93:	83 c4 08             	add    $0x8,%esp

  // Send an Init Level De-Assert to synchronise arbitration ID's.
  lapicw(ICRHI, 0);
80102f96:	6a 00                	push   $0x0
80102f98:	68 c4 00 00 00       	push   $0xc4
80102f9d:	e8 fe fe ff ff       	call   80102ea0 <lapicw>
80102fa2:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, BCAST | INIT | LEVEL);
80102fa5:	68 00 85 08 00       	push   $0x88500
80102faa:	68 c0 00 00 00       	push   $0xc0
80102faf:	e8 ec fe ff ff       	call   80102ea0 <lapicw>
80102fb4:	83 c4 08             	add    $0x8,%esp
  while(lapic[ICRLO] & DELIVS)
80102fb7:	90                   	nop
80102fb8:	a1 40 71 11 80       	mov    0x80117140,%eax
80102fbd:	05 00 03 00 00       	add    $0x300,%eax
80102fc2:	8b 00                	mov    (%eax),%eax
80102fc4:	25 00 10 00 00       	and    $0x1000,%eax
80102fc9:	85 c0                	test   %eax,%eax
80102fcb:	75 eb                	jne    80102fb8 <lapicinit+0xf6>
    ;

  // Enable interrupts on the APIC (but not on the processor).
  lapicw(TPR, 0);
80102fcd:	6a 00                	push   $0x0
80102fcf:	6a 20                	push   $0x20
80102fd1:	e8 ca fe ff ff       	call   80102ea0 <lapicw>
80102fd6:	83 c4 08             	add    $0x8,%esp
80102fd9:	eb 01                	jmp    80102fdc <lapicinit+0x11a>
    return;
80102fdb:	90                   	nop
}
80102fdc:	c9                   	leave
80102fdd:	c3                   	ret

80102fde <lapicid>:

int
lapicid(void)
{
80102fde:	55                   	push   %ebp
80102fdf:	89 e5                	mov    %esp,%ebp

  if (!lapic){
80102fe1:	a1 40 71 11 80       	mov    0x80117140,%eax
80102fe6:	85 c0                	test   %eax,%eax
80102fe8:	75 07                	jne    80102ff1 <lapicid+0x13>
    return 0;
80102fea:	b8 00 00 00 00       	mov    $0x0,%eax
80102fef:	eb 0d                	jmp    80102ffe <lapicid+0x20>
  }
  return lapic[ID] >> 24;
80102ff1:	a1 40 71 11 80       	mov    0x80117140,%eax
80102ff6:	83 c0 20             	add    $0x20,%eax
80102ff9:	8b 00                	mov    (%eax),%eax
80102ffb:	c1 e8 18             	shr    $0x18,%eax
}
80102ffe:	5d                   	pop    %ebp
80102fff:	c3                   	ret

80103000 <lapiceoi>:

// Acknowledge interrupt.
void
lapiceoi(void)
{
80103000:	55                   	push   %ebp
80103001:	89 e5                	mov    %esp,%ebp
  if(lapic)
80103003:	a1 40 71 11 80       	mov    0x80117140,%eax
80103008:	85 c0                	test   %eax,%eax
8010300a:	74 0c                	je     80103018 <lapiceoi+0x18>
    lapicw(EOI, 0);
8010300c:	6a 00                	push   $0x0
8010300e:	6a 2c                	push   $0x2c
80103010:	e8 8b fe ff ff       	call   80102ea0 <lapicw>
80103015:	83 c4 08             	add    $0x8,%esp
}
80103018:	90                   	nop
80103019:	c9                   	leave
8010301a:	c3                   	ret

8010301b <microdelay>:

// Spin for a given number of microseconds.
// On real hardware would want to tune this dynamically.
void
microdelay(int us)
{
8010301b:	55                   	push   %ebp
8010301c:	89 e5                	mov    %esp,%ebp
}
8010301e:	90                   	nop
8010301f:	5d                   	pop    %ebp
80103020:	c3                   	ret

80103021 <lapicstartap>:

// Start additional processor running entry code at addr.
// See Appendix B of MultiProcessor Specification.
void
lapicstartap(uchar apicid, uint addr)
{
80103021:	55                   	push   %ebp
80103022:	89 e5                	mov    %esp,%ebp
80103024:	83 ec 14             	sub    $0x14,%esp
80103027:	8b 45 08             	mov    0x8(%ebp),%eax
8010302a:	88 45 ec             	mov    %al,-0x14(%ebp)
  ushort *wrv;

  // "The BSP must initialize CMOS shutdown code to 0AH
  // and the warm reset vector (DWORD based at 40:67) to point at
  // the AP startup code prior to the [universal startup algorithm]."
  outb(CMOS_PORT, 0xF);  // offset 0xF is shutdown code
8010302d:	6a 0f                	push   $0xf
8010302f:	6a 70                	push   $0x70
80103031:	e8 4b fe ff ff       	call   80102e81 <outb>
80103036:	83 c4 08             	add    $0x8,%esp
  outb(CMOS_PORT+1, 0x0A);
80103039:	6a 0a                	push   $0xa
8010303b:	6a 71                	push   $0x71
8010303d:	e8 3f fe ff ff       	call   80102e81 <outb>
80103042:	83 c4 08             	add    $0x8,%esp
  wrv = (ushort*)P2V((0x40<<4 | 0x67));  // Warm reset vector
80103045:	c7 45 f8 67 04 00 80 	movl   $0x80000467,-0x8(%ebp)
  wrv[0] = 0;
8010304c:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010304f:	66 c7 00 00 00       	movw   $0x0,(%eax)
  wrv[1] = addr >> 4;
80103054:	8b 45 0c             	mov    0xc(%ebp),%eax
80103057:	c1 e8 04             	shr    $0x4,%eax
8010305a:	89 c2                	mov    %eax,%edx
8010305c:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010305f:	83 c0 02             	add    $0x2,%eax
80103062:	66 89 10             	mov    %dx,(%eax)

  // "Universal startup algorithm."
  // Send INIT (level-triggered) interrupt to reset other CPU.
  lapicw(ICRHI, apicid<<24);
80103065:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
80103069:	c1 e0 18             	shl    $0x18,%eax
8010306c:	50                   	push   %eax
8010306d:	68 c4 00 00 00       	push   $0xc4
80103072:	e8 29 fe ff ff       	call   80102ea0 <lapicw>
80103077:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, INIT | LEVEL | ASSERT);
8010307a:	68 00 c5 00 00       	push   $0xc500
8010307f:	68 c0 00 00 00       	push   $0xc0
80103084:	e8 17 fe ff ff       	call   80102ea0 <lapicw>
80103089:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
8010308c:	68 c8 00 00 00       	push   $0xc8
80103091:	e8 85 ff ff ff       	call   8010301b <microdelay>
80103096:	83 c4 04             	add    $0x4,%esp
  lapicw(ICRLO, INIT | LEVEL);
80103099:	68 00 85 00 00       	push   $0x8500
8010309e:	68 c0 00 00 00       	push   $0xc0
801030a3:	e8 f8 fd ff ff       	call   80102ea0 <lapicw>
801030a8:	83 c4 08             	add    $0x8,%esp
  microdelay(100);    // should be 10ms, but too slow in Bochs!
801030ab:	6a 64                	push   $0x64
801030ad:	e8 69 ff ff ff       	call   8010301b <microdelay>
801030b2:	83 c4 04             	add    $0x4,%esp
  // Send startup IPI (twice!) to enter code.
  // Regular hardware is supposed to only accept a STARTUP
  // when it is in the halted state due to an INIT.  So the second
  // should be ignored, but it is part of the official Intel algorithm.
  // Bochs complains about the second one.  Too bad for Bochs.
  for(i = 0; i < 2; i++){
801030b5:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
801030bc:	eb 3d                	jmp    801030fb <lapicstartap+0xda>
    lapicw(ICRHI, apicid<<24);
801030be:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
801030c2:	c1 e0 18             	shl    $0x18,%eax
801030c5:	50                   	push   %eax
801030c6:	68 c4 00 00 00       	push   $0xc4
801030cb:	e8 d0 fd ff ff       	call   80102ea0 <lapicw>
801030d0:	83 c4 08             	add    $0x8,%esp
    lapicw(ICRLO, STARTUP | (addr>>12));
801030d3:	8b 45 0c             	mov    0xc(%ebp),%eax
801030d6:	c1 e8 0c             	shr    $0xc,%eax
801030d9:	80 cc 06             	or     $0x6,%ah
801030dc:	50                   	push   %eax
801030dd:	68 c0 00 00 00       	push   $0xc0
801030e2:	e8 b9 fd ff ff       	call   80102ea0 <lapicw>
801030e7:	83 c4 08             	add    $0x8,%esp
    microdelay(200);
801030ea:	68 c8 00 00 00       	push   $0xc8
801030ef:	e8 27 ff ff ff       	call   8010301b <microdelay>
801030f4:	83 c4 04             	add    $0x4,%esp
  for(i = 0; i < 2; i++){
801030f7:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
801030fb:	83 7d fc 01          	cmpl   $0x1,-0x4(%ebp)
801030ff:	7e bd                	jle    801030be <lapicstartap+0x9d>
  }
}
80103101:	90                   	nop
80103102:	90                   	nop
80103103:	c9                   	leave
80103104:	c3                   	ret

80103105 <cmos_read>:
#define DAY     0x07
#define MONTH   0x08
#define YEAR    0x09

static uint cmos_read(uint reg)
{
80103105:	55                   	push   %ebp
80103106:	89 e5                	mov    %esp,%ebp
  outb(CMOS_PORT,  reg);
80103108:	8b 45 08             	mov    0x8(%ebp),%eax
8010310b:	0f b6 c0             	movzbl %al,%eax
8010310e:	50                   	push   %eax
8010310f:	6a 70                	push   $0x70
80103111:	e8 6b fd ff ff       	call   80102e81 <outb>
80103116:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
80103119:	68 c8 00 00 00       	push   $0xc8
8010311e:	e8 f8 fe ff ff       	call   8010301b <microdelay>
80103123:	83 c4 04             	add    $0x4,%esp

  return inb(CMOS_RETURN);
80103126:	6a 71                	push   $0x71
80103128:	e8 37 fd ff ff       	call   80102e64 <inb>
8010312d:	83 c4 04             	add    $0x4,%esp
80103130:	0f b6 c0             	movzbl %al,%eax
}
80103133:	c9                   	leave
80103134:	c3                   	ret

80103135 <fill_rtcdate>:

static void fill_rtcdate(struct rtcdate *r)
{
80103135:	55                   	push   %ebp
80103136:	89 e5                	mov    %esp,%ebp
  r->second = cmos_read(SECS);
80103138:	6a 00                	push   $0x0
8010313a:	e8 c6 ff ff ff       	call   80103105 <cmos_read>
8010313f:	83 c4 04             	add    $0x4,%esp
80103142:	8b 55 08             	mov    0x8(%ebp),%edx
80103145:	89 02                	mov    %eax,(%edx)
  r->minute = cmos_read(MINS);
80103147:	6a 02                	push   $0x2
80103149:	e8 b7 ff ff ff       	call   80103105 <cmos_read>
8010314e:	83 c4 04             	add    $0x4,%esp
80103151:	8b 55 08             	mov    0x8(%ebp),%edx
80103154:	89 42 04             	mov    %eax,0x4(%edx)
  r->hour   = cmos_read(HOURS);
80103157:	6a 04                	push   $0x4
80103159:	e8 a7 ff ff ff       	call   80103105 <cmos_read>
8010315e:	83 c4 04             	add    $0x4,%esp
80103161:	8b 55 08             	mov    0x8(%ebp),%edx
80103164:	89 42 08             	mov    %eax,0x8(%edx)
  r->day    = cmos_read(DAY);
80103167:	6a 07                	push   $0x7
80103169:	e8 97 ff ff ff       	call   80103105 <cmos_read>
8010316e:	83 c4 04             	add    $0x4,%esp
80103171:	8b 55 08             	mov    0x8(%ebp),%edx
80103174:	89 42 0c             	mov    %eax,0xc(%edx)
  r->month  = cmos_read(MONTH);
80103177:	6a 08                	push   $0x8
80103179:	e8 87 ff ff ff       	call   80103105 <cmos_read>
8010317e:	83 c4 04             	add    $0x4,%esp
80103181:	8b 55 08             	mov    0x8(%ebp),%edx
80103184:	89 42 10             	mov    %eax,0x10(%edx)
  r->year   = cmos_read(YEAR);
80103187:	6a 09                	push   $0x9
80103189:	e8 77 ff ff ff       	call   80103105 <cmos_read>
8010318e:	83 c4 04             	add    $0x4,%esp
80103191:	8b 55 08             	mov    0x8(%ebp),%edx
80103194:	89 42 14             	mov    %eax,0x14(%edx)
}
80103197:	90                   	nop
80103198:	c9                   	leave
80103199:	c3                   	ret

8010319a <cmostime>:

// qemu seems to use 24-hour GWT and the values are BCD encoded
void cmostime(struct rtcdate *r)
{
8010319a:	55                   	push   %ebp
8010319b:	89 e5                	mov    %esp,%ebp
8010319d:	83 ec 48             	sub    $0x48,%esp
  struct rtcdate t1, t2;
  int sb, bcd;

  sb = cmos_read(CMOS_STATB);
801031a0:	6a 0b                	push   $0xb
801031a2:	e8 5e ff ff ff       	call   80103105 <cmos_read>
801031a7:	83 c4 04             	add    $0x4,%esp
801031aa:	89 45 f4             	mov    %eax,-0xc(%ebp)

  bcd = (sb & (1 << 2)) == 0;
801031ad:	8b 45 f4             	mov    -0xc(%ebp),%eax
801031b0:	83 e0 04             	and    $0x4,%eax
801031b3:	85 c0                	test   %eax,%eax
801031b5:	0f 94 c0             	sete   %al
801031b8:	0f b6 c0             	movzbl %al,%eax
801031bb:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // make sure CMOS doesn't modify time while we read it
  for(;;) {
    fill_rtcdate(&t1);
801031be:	8d 45 d8             	lea    -0x28(%ebp),%eax
801031c1:	50                   	push   %eax
801031c2:	e8 6e ff ff ff       	call   80103135 <fill_rtcdate>
801031c7:	83 c4 04             	add    $0x4,%esp
    if(cmos_read(CMOS_STATA) & CMOS_UIP)
801031ca:	6a 0a                	push   $0xa
801031cc:	e8 34 ff ff ff       	call   80103105 <cmos_read>
801031d1:	83 c4 04             	add    $0x4,%esp
801031d4:	25 80 00 00 00       	and    $0x80,%eax
801031d9:	85 c0                	test   %eax,%eax
801031db:	75 27                	jne    80103204 <cmostime+0x6a>
        continue;
    fill_rtcdate(&t2);
801031dd:	8d 45 c0             	lea    -0x40(%ebp),%eax
801031e0:	50                   	push   %eax
801031e1:	e8 4f ff ff ff       	call   80103135 <fill_rtcdate>
801031e6:	83 c4 04             	add    $0x4,%esp
    if(memcmp(&t1, &t2, sizeof(t1)) == 0)
801031e9:	83 ec 04             	sub    $0x4,%esp
801031ec:	6a 18                	push   $0x18
801031ee:	8d 45 c0             	lea    -0x40(%ebp),%eax
801031f1:	50                   	push   %eax
801031f2:	8d 45 d8             	lea    -0x28(%ebp),%eax
801031f5:	50                   	push   %eax
801031f6:	e8 31 1f 00 00       	call   8010512c <memcmp>
801031fb:	83 c4 10             	add    $0x10,%esp
801031fe:	85 c0                	test   %eax,%eax
80103200:	74 05                	je     80103207 <cmostime+0x6d>
80103202:	eb ba                	jmp    801031be <cmostime+0x24>
        continue;
80103204:	90                   	nop
    fill_rtcdate(&t1);
80103205:	eb b7                	jmp    801031be <cmostime+0x24>
      break;
80103207:	90                   	nop
  }

  // convert
  if(bcd) {
80103208:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010320c:	0f 84 b4 00 00 00    	je     801032c6 <cmostime+0x12c>
#define    CONV(x)     (t1.x = ((t1.x >> 4) * 10) + (t1.x & 0xf))
    CONV(second);
80103212:	8b 45 d8             	mov    -0x28(%ebp),%eax
80103215:	c1 e8 04             	shr    $0x4,%eax
80103218:	89 c2                	mov    %eax,%edx
8010321a:	89 d0                	mov    %edx,%eax
8010321c:	c1 e0 02             	shl    $0x2,%eax
8010321f:	01 d0                	add    %edx,%eax
80103221:	01 c0                	add    %eax,%eax
80103223:	89 c2                	mov    %eax,%edx
80103225:	8b 45 d8             	mov    -0x28(%ebp),%eax
80103228:	83 e0 0f             	and    $0xf,%eax
8010322b:	01 d0                	add    %edx,%eax
8010322d:	89 45 d8             	mov    %eax,-0x28(%ebp)
    CONV(minute);
80103230:	8b 45 dc             	mov    -0x24(%ebp),%eax
80103233:	c1 e8 04             	shr    $0x4,%eax
80103236:	89 c2                	mov    %eax,%edx
80103238:	89 d0                	mov    %edx,%eax
8010323a:	c1 e0 02             	shl    $0x2,%eax
8010323d:	01 d0                	add    %edx,%eax
8010323f:	01 c0                	add    %eax,%eax
80103241:	89 c2                	mov    %eax,%edx
80103243:	8b 45 dc             	mov    -0x24(%ebp),%eax
80103246:	83 e0 0f             	and    $0xf,%eax
80103249:	01 d0                	add    %edx,%eax
8010324b:	89 45 dc             	mov    %eax,-0x24(%ebp)
    CONV(hour  );
8010324e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80103251:	c1 e8 04             	shr    $0x4,%eax
80103254:	89 c2                	mov    %eax,%edx
80103256:	89 d0                	mov    %edx,%eax
80103258:	c1 e0 02             	shl    $0x2,%eax
8010325b:	01 d0                	add    %edx,%eax
8010325d:	01 c0                	add    %eax,%eax
8010325f:	89 c2                	mov    %eax,%edx
80103261:	8b 45 e0             	mov    -0x20(%ebp),%eax
80103264:	83 e0 0f             	and    $0xf,%eax
80103267:	01 d0                	add    %edx,%eax
80103269:	89 45 e0             	mov    %eax,-0x20(%ebp)
    CONV(day   );
8010326c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010326f:	c1 e8 04             	shr    $0x4,%eax
80103272:	89 c2                	mov    %eax,%edx
80103274:	89 d0                	mov    %edx,%eax
80103276:	c1 e0 02             	shl    $0x2,%eax
80103279:	01 d0                	add    %edx,%eax
8010327b:	01 c0                	add    %eax,%eax
8010327d:	89 c2                	mov    %eax,%edx
8010327f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103282:	83 e0 0f             	and    $0xf,%eax
80103285:	01 d0                	add    %edx,%eax
80103287:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    CONV(month );
8010328a:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010328d:	c1 e8 04             	shr    $0x4,%eax
80103290:	89 c2                	mov    %eax,%edx
80103292:	89 d0                	mov    %edx,%eax
80103294:	c1 e0 02             	shl    $0x2,%eax
80103297:	01 d0                	add    %edx,%eax
80103299:	01 c0                	add    %eax,%eax
8010329b:	89 c2                	mov    %eax,%edx
8010329d:	8b 45 e8             	mov    -0x18(%ebp),%eax
801032a0:	83 e0 0f             	and    $0xf,%eax
801032a3:	01 d0                	add    %edx,%eax
801032a5:	89 45 e8             	mov    %eax,-0x18(%ebp)
    CONV(year  );
801032a8:	8b 45 ec             	mov    -0x14(%ebp),%eax
801032ab:	c1 e8 04             	shr    $0x4,%eax
801032ae:	89 c2                	mov    %eax,%edx
801032b0:	89 d0                	mov    %edx,%eax
801032b2:	c1 e0 02             	shl    $0x2,%eax
801032b5:	01 d0                	add    %edx,%eax
801032b7:	01 c0                	add    %eax,%eax
801032b9:	89 c2                	mov    %eax,%edx
801032bb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801032be:	83 e0 0f             	and    $0xf,%eax
801032c1:	01 d0                	add    %edx,%eax
801032c3:	89 45 ec             	mov    %eax,-0x14(%ebp)
#undef     CONV
  }

  *r = t1;
801032c6:	8b 45 08             	mov    0x8(%ebp),%eax
801032c9:	8b 55 d8             	mov    -0x28(%ebp),%edx
801032cc:	89 10                	mov    %edx,(%eax)
801032ce:	8b 55 dc             	mov    -0x24(%ebp),%edx
801032d1:	89 50 04             	mov    %edx,0x4(%eax)
801032d4:	8b 55 e0             	mov    -0x20(%ebp),%edx
801032d7:	89 50 08             	mov    %edx,0x8(%eax)
801032da:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801032dd:	89 50 0c             	mov    %edx,0xc(%eax)
801032e0:	8b 55 e8             	mov    -0x18(%ebp),%edx
801032e3:	89 50 10             	mov    %edx,0x10(%eax)
801032e6:	8b 55 ec             	mov    -0x14(%ebp),%edx
801032e9:	89 50 14             	mov    %edx,0x14(%eax)
  r->year += 2000;
801032ec:	8b 45 08             	mov    0x8(%ebp),%eax
801032ef:	8b 40 14             	mov    0x14(%eax),%eax
801032f2:	8d 90 d0 07 00 00    	lea    0x7d0(%eax),%edx
801032f8:	8b 45 08             	mov    0x8(%ebp),%eax
801032fb:	89 50 14             	mov    %edx,0x14(%eax)
}
801032fe:	90                   	nop
801032ff:	c9                   	leave
80103300:	c3                   	ret

80103301 <initlog>:
static void recover_from_log(void);
static void commit();

void
initlog(int dev)
{
80103301:	55                   	push   %ebp
80103302:	89 e5                	mov    %esp,%ebp
80103304:	83 ec 28             	sub    $0x28,%esp
  if (sizeof(struct logheader) >= BSIZE)
    panic("initlog: too big logheader");

  struct superblock sb;
  initlock(&log.lock, "log");
80103307:	83 ec 08             	sub    $0x8,%esp
8010330a:	68 55 a9 10 80       	push   $0x8010a955
8010330f:	68 60 71 11 80       	push   $0x80117160
80103314:	e8 14 1b 00 00       	call   80104e2d <initlock>
80103319:	83 c4 10             	add    $0x10,%esp
  readsb(dev, &sb);
8010331c:	83 ec 08             	sub    $0x8,%esp
8010331f:	8d 45 dc             	lea    -0x24(%ebp),%eax
80103322:	50                   	push   %eax
80103323:	ff 75 08             	push   0x8(%ebp)
80103326:	e8 ad e0 ff ff       	call   801013d8 <readsb>
8010332b:	83 c4 10             	add    $0x10,%esp
  log.start = sb.logstart;
8010332e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103331:	a3 94 71 11 80       	mov    %eax,0x80117194
  log.size = sb.nlog;
80103336:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103339:	a3 98 71 11 80       	mov    %eax,0x80117198
  log.dev = dev;
8010333e:	8b 45 08             	mov    0x8(%ebp),%eax
80103341:	a3 a4 71 11 80       	mov    %eax,0x801171a4
  recover_from_log();
80103346:	e8 b3 01 00 00       	call   801034fe <recover_from_log>
}
8010334b:	90                   	nop
8010334c:	c9                   	leave
8010334d:	c3                   	ret

8010334e <install_trans>:

// Copy committed blocks from log to their home location
static void
install_trans(void)
{
8010334e:	55                   	push   %ebp
8010334f:	89 e5                	mov    %esp,%ebp
80103351:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
80103354:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010335b:	e9 95 00 00 00       	jmp    801033f5 <install_trans+0xa7>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
80103360:	8b 15 94 71 11 80    	mov    0x80117194,%edx
80103366:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103369:	01 d0                	add    %edx,%eax
8010336b:	83 c0 01             	add    $0x1,%eax
8010336e:	89 c2                	mov    %eax,%edx
80103370:	a1 a4 71 11 80       	mov    0x801171a4,%eax
80103375:	83 ec 08             	sub    $0x8,%esp
80103378:	52                   	push   %edx
80103379:	50                   	push   %eax
8010337a:	e8 82 ce ff ff       	call   80100201 <bread>
8010337f:	83 c4 10             	add    $0x10,%esp
80103382:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
80103385:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103388:	83 c0 10             	add    $0x10,%eax
8010338b:	8b 04 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%eax
80103392:	89 c2                	mov    %eax,%edx
80103394:	a1 a4 71 11 80       	mov    0x801171a4,%eax
80103399:	83 ec 08             	sub    $0x8,%esp
8010339c:	52                   	push   %edx
8010339d:	50                   	push   %eax
8010339e:	e8 5e ce ff ff       	call   80100201 <bread>
801033a3:	83 c4 10             	add    $0x10,%esp
801033a6:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
801033a9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801033ac:	8d 50 5c             	lea    0x5c(%eax),%edx
801033af:	8b 45 ec             	mov    -0x14(%ebp),%eax
801033b2:	83 c0 5c             	add    $0x5c,%eax
801033b5:	83 ec 04             	sub    $0x4,%esp
801033b8:	68 00 02 00 00       	push   $0x200
801033bd:	52                   	push   %edx
801033be:	50                   	push   %eax
801033bf:	e8 c0 1d 00 00       	call   80105184 <memmove>
801033c4:	83 c4 10             	add    $0x10,%esp
    bwrite(dbuf);  // write dst to disk
801033c7:	83 ec 0c             	sub    $0xc,%esp
801033ca:	ff 75 ec             	push   -0x14(%ebp)
801033cd:	e8 68 ce ff ff       	call   8010023a <bwrite>
801033d2:	83 c4 10             	add    $0x10,%esp
    brelse(lbuf);
801033d5:	83 ec 0c             	sub    $0xc,%esp
801033d8:	ff 75 f0             	push   -0x10(%ebp)
801033db:	e8 a3 ce ff ff       	call   80100283 <brelse>
801033e0:	83 c4 10             	add    $0x10,%esp
    brelse(dbuf);
801033e3:	83 ec 0c             	sub    $0xc,%esp
801033e6:	ff 75 ec             	push   -0x14(%ebp)
801033e9:	e8 95 ce ff ff       	call   80100283 <brelse>
801033ee:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
801033f1:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801033f5:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801033fa:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801033fd:	0f 8c 5d ff ff ff    	jl     80103360 <install_trans+0x12>
  }
}
80103403:	90                   	nop
80103404:	90                   	nop
80103405:	c9                   	leave
80103406:	c3                   	ret

80103407 <read_head>:

// Read the log header from disk into the in-memory log header
static void
read_head(void)
{
80103407:	55                   	push   %ebp
80103408:	89 e5                	mov    %esp,%ebp
8010340a:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
8010340d:	a1 94 71 11 80       	mov    0x80117194,%eax
80103412:	89 c2                	mov    %eax,%edx
80103414:	a1 a4 71 11 80       	mov    0x801171a4,%eax
80103419:	83 ec 08             	sub    $0x8,%esp
8010341c:	52                   	push   %edx
8010341d:	50                   	push   %eax
8010341e:	e8 de cd ff ff       	call   80100201 <bread>
80103423:	83 c4 10             	add    $0x10,%esp
80103426:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *lh = (struct logheader *) (buf->data);
80103429:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010342c:	83 c0 5c             	add    $0x5c,%eax
8010342f:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  log.lh.n = lh->n;
80103432:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103435:	8b 00                	mov    (%eax),%eax
80103437:	a3 a8 71 11 80       	mov    %eax,0x801171a8
  for (i = 0; i < log.lh.n; i++) {
8010343c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103443:	eb 1b                	jmp    80103460 <read_head+0x59>
    log.lh.block[i] = lh->block[i];
80103445:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103448:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010344b:	8b 44 90 04          	mov    0x4(%eax,%edx,4),%eax
8010344f:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103452:	83 c2 10             	add    $0x10,%edx
80103455:	89 04 95 6c 71 11 80 	mov    %eax,-0x7fee8e94(,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
8010345c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103460:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103465:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103468:	7c db                	jl     80103445 <read_head+0x3e>
  }
  brelse(buf);
8010346a:	83 ec 0c             	sub    $0xc,%esp
8010346d:	ff 75 f0             	push   -0x10(%ebp)
80103470:	e8 0e ce ff ff       	call   80100283 <brelse>
80103475:	83 c4 10             	add    $0x10,%esp
}
80103478:	90                   	nop
80103479:	c9                   	leave
8010347a:	c3                   	ret

8010347b <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
8010347b:	55                   	push   %ebp
8010347c:	89 e5                	mov    %esp,%ebp
8010347e:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
80103481:	a1 94 71 11 80       	mov    0x80117194,%eax
80103486:	89 c2                	mov    %eax,%edx
80103488:	a1 a4 71 11 80       	mov    0x801171a4,%eax
8010348d:	83 ec 08             	sub    $0x8,%esp
80103490:	52                   	push   %edx
80103491:	50                   	push   %eax
80103492:	e8 6a cd ff ff       	call   80100201 <bread>
80103497:	83 c4 10             	add    $0x10,%esp
8010349a:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *hb = (struct logheader *) (buf->data);
8010349d:	8b 45 f0             	mov    -0x10(%ebp),%eax
801034a0:	83 c0 5c             	add    $0x5c,%eax
801034a3:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  hb->n = log.lh.n;
801034a6:	8b 15 a8 71 11 80    	mov    0x801171a8,%edx
801034ac:	8b 45 ec             	mov    -0x14(%ebp),%eax
801034af:	89 10                	mov    %edx,(%eax)
  for (i = 0; i < log.lh.n; i++) {
801034b1:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801034b8:	eb 1b                	jmp    801034d5 <write_head+0x5a>
    hb->block[i] = log.lh.block[i];
801034ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801034bd:	83 c0 10             	add    $0x10,%eax
801034c0:	8b 0c 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%ecx
801034c7:	8b 45 ec             	mov    -0x14(%ebp),%eax
801034ca:	8b 55 f4             	mov    -0xc(%ebp),%edx
801034cd:	89 4c 90 04          	mov    %ecx,0x4(%eax,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
801034d1:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801034d5:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801034da:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801034dd:	7c db                	jl     801034ba <write_head+0x3f>
  }
  bwrite(buf);
801034df:	83 ec 0c             	sub    $0xc,%esp
801034e2:	ff 75 f0             	push   -0x10(%ebp)
801034e5:	e8 50 cd ff ff       	call   8010023a <bwrite>
801034ea:	83 c4 10             	add    $0x10,%esp
  brelse(buf);
801034ed:	83 ec 0c             	sub    $0xc,%esp
801034f0:	ff 75 f0             	push   -0x10(%ebp)
801034f3:	e8 8b cd ff ff       	call   80100283 <brelse>
801034f8:	83 c4 10             	add    $0x10,%esp
}
801034fb:	90                   	nop
801034fc:	c9                   	leave
801034fd:	c3                   	ret

801034fe <recover_from_log>:

static void
recover_from_log(void)
{
801034fe:	55                   	push   %ebp
801034ff:	89 e5                	mov    %esp,%ebp
80103501:	83 ec 08             	sub    $0x8,%esp
  read_head();
80103504:	e8 fe fe ff ff       	call   80103407 <read_head>
  install_trans(); // if committed, copy from log to disk
80103509:	e8 40 fe ff ff       	call   8010334e <install_trans>
  log.lh.n = 0;
8010350e:	c7 05 a8 71 11 80 00 	movl   $0x0,0x801171a8
80103515:	00 00 00 
  write_head(); // clear the log
80103518:	e8 5e ff ff ff       	call   8010347b <write_head>
}
8010351d:	90                   	nop
8010351e:	c9                   	leave
8010351f:	c3                   	ret

80103520 <begin_op>:

// called at the start of each FS system call.
void
begin_op(void)
{
80103520:	55                   	push   %ebp
80103521:	89 e5                	mov    %esp,%ebp
80103523:	83 ec 08             	sub    $0x8,%esp
  acquire(&log.lock);
80103526:	83 ec 0c             	sub    $0xc,%esp
80103529:	68 60 71 11 80       	push   $0x80117160
8010352e:	e8 1c 19 00 00       	call   80104e4f <acquire>
80103533:	83 c4 10             	add    $0x10,%esp
  while(1){
    if(log.committing){
80103536:	a1 a0 71 11 80       	mov    0x801171a0,%eax
8010353b:	85 c0                	test   %eax,%eax
8010353d:	74 17                	je     80103556 <begin_op+0x36>
      sleep(&log, &log.lock);
8010353f:	83 ec 08             	sub    $0x8,%esp
80103542:	68 60 71 11 80       	push   $0x80117160
80103547:	68 60 71 11 80       	push   $0x80117160
8010354c:	e8 da 14 00 00       	call   80104a2b <sleep>
80103551:	83 c4 10             	add    $0x10,%esp
80103554:	eb e0                	jmp    80103536 <begin_op+0x16>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
80103556:	8b 0d a8 71 11 80    	mov    0x801171a8,%ecx
8010355c:	a1 9c 71 11 80       	mov    0x8011719c,%eax
80103561:	8d 50 01             	lea    0x1(%eax),%edx
80103564:	89 d0                	mov    %edx,%eax
80103566:	c1 e0 02             	shl    $0x2,%eax
80103569:	01 d0                	add    %edx,%eax
8010356b:	01 c0                	add    %eax,%eax
8010356d:	01 c8                	add    %ecx,%eax
8010356f:	83 f8 1e             	cmp    $0x1e,%eax
80103572:	7e 17                	jle    8010358b <begin_op+0x6b>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
80103574:	83 ec 08             	sub    $0x8,%esp
80103577:	68 60 71 11 80       	push   $0x80117160
8010357c:	68 60 71 11 80       	push   $0x80117160
80103581:	e8 a5 14 00 00       	call   80104a2b <sleep>
80103586:	83 c4 10             	add    $0x10,%esp
80103589:	eb ab                	jmp    80103536 <begin_op+0x16>
    } else {
      log.outstanding += 1;
8010358b:	a1 9c 71 11 80       	mov    0x8011719c,%eax
80103590:	83 c0 01             	add    $0x1,%eax
80103593:	a3 9c 71 11 80       	mov    %eax,0x8011719c
      release(&log.lock);
80103598:	83 ec 0c             	sub    $0xc,%esp
8010359b:	68 60 71 11 80       	push   $0x80117160
801035a0:	e8 18 19 00 00       	call   80104ebd <release>
801035a5:	83 c4 10             	add    $0x10,%esp
      break;
801035a8:	90                   	nop
    }
  }
}
801035a9:	90                   	nop
801035aa:	c9                   	leave
801035ab:	c3                   	ret

801035ac <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
801035ac:	55                   	push   %ebp
801035ad:	89 e5                	mov    %esp,%ebp
801035af:	83 ec 18             	sub    $0x18,%esp
  int do_commit = 0;
801035b2:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)

  acquire(&log.lock);
801035b9:	83 ec 0c             	sub    $0xc,%esp
801035bc:	68 60 71 11 80       	push   $0x80117160
801035c1:	e8 89 18 00 00       	call   80104e4f <acquire>
801035c6:	83 c4 10             	add    $0x10,%esp
  log.outstanding -= 1;
801035c9:	a1 9c 71 11 80       	mov    0x8011719c,%eax
801035ce:	83 e8 01             	sub    $0x1,%eax
801035d1:	a3 9c 71 11 80       	mov    %eax,0x8011719c
  if(log.committing)
801035d6:	a1 a0 71 11 80       	mov    0x801171a0,%eax
801035db:	85 c0                	test   %eax,%eax
801035dd:	74 0d                	je     801035ec <end_op+0x40>
    panic("log.committing");
801035df:	83 ec 0c             	sub    $0xc,%esp
801035e2:	68 59 a9 10 80       	push   $0x8010a959
801035e7:	e8 bd cf ff ff       	call   801005a9 <panic>
  if(log.outstanding == 0){
801035ec:	a1 9c 71 11 80       	mov    0x8011719c,%eax
801035f1:	85 c0                	test   %eax,%eax
801035f3:	75 13                	jne    80103608 <end_op+0x5c>
    do_commit = 1;
801035f5:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
    log.committing = 1;
801035fc:	c7 05 a0 71 11 80 01 	movl   $0x1,0x801171a0
80103603:	00 00 00 
80103606:	eb 10                	jmp    80103618 <end_op+0x6c>
  } else {
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
80103608:	83 ec 0c             	sub    $0xc,%esp
8010360b:	68 60 71 11 80       	push   $0x80117160
80103610:	e8 00 15 00 00       	call   80104b15 <wakeup>
80103615:	83 c4 10             	add    $0x10,%esp
  }
  release(&log.lock);
80103618:	83 ec 0c             	sub    $0xc,%esp
8010361b:	68 60 71 11 80       	push   $0x80117160
80103620:	e8 98 18 00 00       	call   80104ebd <release>
80103625:	83 c4 10             	add    $0x10,%esp

  if(do_commit){
80103628:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010362c:	74 3f                	je     8010366d <end_op+0xc1>
    // call commit w/o holding locks, since not allowed
    // to sleep with locks.
    commit();
8010362e:	e8 f6 00 00 00       	call   80103729 <commit>
    acquire(&log.lock);
80103633:	83 ec 0c             	sub    $0xc,%esp
80103636:	68 60 71 11 80       	push   $0x80117160
8010363b:	e8 0f 18 00 00       	call   80104e4f <acquire>
80103640:	83 c4 10             	add    $0x10,%esp
    log.committing = 0;
80103643:	c7 05 a0 71 11 80 00 	movl   $0x0,0x801171a0
8010364a:	00 00 00 
    wakeup(&log);
8010364d:	83 ec 0c             	sub    $0xc,%esp
80103650:	68 60 71 11 80       	push   $0x80117160
80103655:	e8 bb 14 00 00       	call   80104b15 <wakeup>
8010365a:	83 c4 10             	add    $0x10,%esp
    release(&log.lock);
8010365d:	83 ec 0c             	sub    $0xc,%esp
80103660:	68 60 71 11 80       	push   $0x80117160
80103665:	e8 53 18 00 00       	call   80104ebd <release>
8010366a:	83 c4 10             	add    $0x10,%esp
  }
}
8010366d:	90                   	nop
8010366e:	c9                   	leave
8010366f:	c3                   	ret

80103670 <write_log>:

// Copy modified blocks from cache to log.
static void
write_log(void)
{
80103670:	55                   	push   %ebp
80103671:	89 e5                	mov    %esp,%ebp
80103673:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
80103676:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010367d:	e9 95 00 00 00       	jmp    80103717 <write_log+0xa7>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
80103682:	8b 15 94 71 11 80    	mov    0x80117194,%edx
80103688:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010368b:	01 d0                	add    %edx,%eax
8010368d:	83 c0 01             	add    $0x1,%eax
80103690:	89 c2                	mov    %eax,%edx
80103692:	a1 a4 71 11 80       	mov    0x801171a4,%eax
80103697:	83 ec 08             	sub    $0x8,%esp
8010369a:	52                   	push   %edx
8010369b:	50                   	push   %eax
8010369c:	e8 60 cb ff ff       	call   80100201 <bread>
801036a1:	83 c4 10             	add    $0x10,%esp
801036a4:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
801036a7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801036aa:	83 c0 10             	add    $0x10,%eax
801036ad:	8b 04 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%eax
801036b4:	89 c2                	mov    %eax,%edx
801036b6:	a1 a4 71 11 80       	mov    0x801171a4,%eax
801036bb:	83 ec 08             	sub    $0x8,%esp
801036be:	52                   	push   %edx
801036bf:	50                   	push   %eax
801036c0:	e8 3c cb ff ff       	call   80100201 <bread>
801036c5:	83 c4 10             	add    $0x10,%esp
801036c8:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(to->data, from->data, BSIZE);
801036cb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801036ce:	8d 50 5c             	lea    0x5c(%eax),%edx
801036d1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801036d4:	83 c0 5c             	add    $0x5c,%eax
801036d7:	83 ec 04             	sub    $0x4,%esp
801036da:	68 00 02 00 00       	push   $0x200
801036df:	52                   	push   %edx
801036e0:	50                   	push   %eax
801036e1:	e8 9e 1a 00 00       	call   80105184 <memmove>
801036e6:	83 c4 10             	add    $0x10,%esp
    bwrite(to);  // write the log
801036e9:	83 ec 0c             	sub    $0xc,%esp
801036ec:	ff 75 f0             	push   -0x10(%ebp)
801036ef:	e8 46 cb ff ff       	call   8010023a <bwrite>
801036f4:	83 c4 10             	add    $0x10,%esp
    brelse(from);
801036f7:	83 ec 0c             	sub    $0xc,%esp
801036fa:	ff 75 ec             	push   -0x14(%ebp)
801036fd:	e8 81 cb ff ff       	call   80100283 <brelse>
80103702:	83 c4 10             	add    $0x10,%esp
    brelse(to);
80103705:	83 ec 0c             	sub    $0xc,%esp
80103708:	ff 75 f0             	push   -0x10(%ebp)
8010370b:	e8 73 cb ff ff       	call   80100283 <brelse>
80103710:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
80103713:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103717:	a1 a8 71 11 80       	mov    0x801171a8,%eax
8010371c:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010371f:	0f 8c 5d ff ff ff    	jl     80103682 <write_log+0x12>
  }
}
80103725:	90                   	nop
80103726:	90                   	nop
80103727:	c9                   	leave
80103728:	c3                   	ret

80103729 <commit>:

static void
commit()
{
80103729:	55                   	push   %ebp
8010372a:	89 e5                	mov    %esp,%ebp
8010372c:	83 ec 08             	sub    $0x8,%esp
  if (log.lh.n > 0) {
8010372f:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103734:	85 c0                	test   %eax,%eax
80103736:	7e 1e                	jle    80103756 <commit+0x2d>
    write_log();     // Write modified blocks from cache to log
80103738:	e8 33 ff ff ff       	call   80103670 <write_log>
    write_head();    // Write header to disk -- the real commit
8010373d:	e8 39 fd ff ff       	call   8010347b <write_head>
    install_trans(); // Now install writes to home locations
80103742:	e8 07 fc ff ff       	call   8010334e <install_trans>
    log.lh.n = 0;
80103747:	c7 05 a8 71 11 80 00 	movl   $0x0,0x801171a8
8010374e:	00 00 00 
    write_head();    // Erase the transaction from the log
80103751:	e8 25 fd ff ff       	call   8010347b <write_head>
  }
}
80103756:	90                   	nop
80103757:	c9                   	leave
80103758:	c3                   	ret

80103759 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
80103759:	55                   	push   %ebp
8010375a:	89 e5                	mov    %esp,%ebp
8010375c:	83 ec 18             	sub    $0x18,%esp
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
8010375f:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103764:	83 f8 1d             	cmp    $0x1d,%eax
80103767:	7f 12                	jg     8010377b <log_write+0x22>
80103769:	8b 15 a8 71 11 80    	mov    0x801171a8,%edx
8010376f:	a1 98 71 11 80       	mov    0x80117198,%eax
80103774:	83 e8 01             	sub    $0x1,%eax
80103777:	39 c2                	cmp    %eax,%edx
80103779:	7c 0d                	jl     80103788 <log_write+0x2f>
    panic("too big a transaction");
8010377b:	83 ec 0c             	sub    $0xc,%esp
8010377e:	68 68 a9 10 80       	push   $0x8010a968
80103783:	e8 21 ce ff ff       	call   801005a9 <panic>
  if (log.outstanding < 1)
80103788:	a1 9c 71 11 80       	mov    0x8011719c,%eax
8010378d:	85 c0                	test   %eax,%eax
8010378f:	7f 0d                	jg     8010379e <log_write+0x45>
    panic("log_write outside of trans");
80103791:	83 ec 0c             	sub    $0xc,%esp
80103794:	68 7e a9 10 80       	push   $0x8010a97e
80103799:	e8 0b ce ff ff       	call   801005a9 <panic>

  acquire(&log.lock);
8010379e:	83 ec 0c             	sub    $0xc,%esp
801037a1:	68 60 71 11 80       	push   $0x80117160
801037a6:	e8 a4 16 00 00       	call   80104e4f <acquire>
801037ab:	83 c4 10             	add    $0x10,%esp
  for (i = 0; i < log.lh.n; i++) {
801037ae:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801037b5:	eb 1d                	jmp    801037d4 <log_write+0x7b>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
801037b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801037ba:	83 c0 10             	add    $0x10,%eax
801037bd:	8b 04 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%eax
801037c4:	89 c2                	mov    %eax,%edx
801037c6:	8b 45 08             	mov    0x8(%ebp),%eax
801037c9:	8b 40 08             	mov    0x8(%eax),%eax
801037cc:	39 c2                	cmp    %eax,%edx
801037ce:	74 10                	je     801037e0 <log_write+0x87>
  for (i = 0; i < log.lh.n; i++) {
801037d0:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801037d4:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801037d9:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801037dc:	7c d9                	jl     801037b7 <log_write+0x5e>
801037de:	eb 01                	jmp    801037e1 <log_write+0x88>
      break;
801037e0:	90                   	nop
  }
  log.lh.block[i] = b->blockno;
801037e1:	8b 45 08             	mov    0x8(%ebp),%eax
801037e4:	8b 40 08             	mov    0x8(%eax),%eax
801037e7:	89 c2                	mov    %eax,%edx
801037e9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801037ec:	83 c0 10             	add    $0x10,%eax
801037ef:	89 14 85 6c 71 11 80 	mov    %edx,-0x7fee8e94(,%eax,4)
  if (i == log.lh.n)
801037f6:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801037fb:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801037fe:	75 0d                	jne    8010380d <log_write+0xb4>
    log.lh.n++;
80103800:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103805:	83 c0 01             	add    $0x1,%eax
80103808:	a3 a8 71 11 80       	mov    %eax,0x801171a8
  b->flags |= B_DIRTY; // prevent eviction
8010380d:	8b 45 08             	mov    0x8(%ebp),%eax
80103810:	8b 00                	mov    (%eax),%eax
80103812:	83 c8 04             	or     $0x4,%eax
80103815:	89 c2                	mov    %eax,%edx
80103817:	8b 45 08             	mov    0x8(%ebp),%eax
8010381a:	89 10                	mov    %edx,(%eax)
  release(&log.lock);
8010381c:	83 ec 0c             	sub    $0xc,%esp
8010381f:	68 60 71 11 80       	push   $0x80117160
80103824:	e8 94 16 00 00       	call   80104ebd <release>
80103829:	83 c4 10             	add    $0x10,%esp
}
8010382c:	90                   	nop
8010382d:	c9                   	leave
8010382e:	c3                   	ret

8010382f <xchg>:
  asm volatile("sti");
}

static inline uint
xchg(volatile uint *addr, uint newval)
{
8010382f:	55                   	push   %ebp
80103830:	89 e5                	mov    %esp,%ebp
80103832:	83 ec 10             	sub    $0x10,%esp
  uint result;

  // The + in "+m" denotes a read-modify-write operand.
  asm volatile("lock; xchgl %0, %1" :
80103835:	8b 55 08             	mov    0x8(%ebp),%edx
80103838:	8b 45 0c             	mov    0xc(%ebp),%eax
8010383b:	8b 4d 08             	mov    0x8(%ebp),%ecx
8010383e:	f0 87 02             	lock xchg %eax,(%edx)
80103841:	89 45 fc             	mov    %eax,-0x4(%ebp)
               "+m" (*addr), "=a" (result) :
               "1" (newval) :
               "cc");
  return result;
80103844:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80103847:	c9                   	leave
80103848:	c3                   	ret

80103849 <main>:
// Bootstrap processor starts running C code here.
// Allocate a real stack and switch to it, first
// doing some setup required for memory allocator to work.
int
main(void)
{
80103849:	8d 4c 24 04          	lea    0x4(%esp),%ecx
8010384d:	83 e4 f0             	and    $0xfffffff0,%esp
80103850:	ff 71 fc             	push   -0x4(%ecx)
80103853:	55                   	push   %ebp
80103854:	89 e5                	mov    %esp,%ebp
80103856:	51                   	push   %ecx
80103857:	83 ec 04             	sub    $0x4,%esp
  graphic_init();
8010385a:	e8 18 4d 00 00       	call   80108577 <graphic_init>
  kinit1(end, P2V(4*1024*1024)); // phys page allocator
8010385f:	83 ec 08             	sub    $0x8,%esp
80103862:	68 00 00 40 80       	push   $0x80400000
80103867:	68 00 c0 11 80       	push   $0x8011c000
8010386c:	e8 e4 f2 ff ff       	call   80102b55 <kinit1>
80103871:	83 c4 10             	add    $0x10,%esp
  kvmalloc();      // kernel page table
80103874:	e8 1b 43 00 00       	call   80107b94 <kvmalloc>
  mpinit_uefi();
80103879:	e8 c2 4a 00 00       	call   80108340 <mpinit_uefi>
  lapicinit();     // interrupt controller
8010387e:	e8 3f f6 ff ff       	call   80102ec2 <lapicinit>
  seginit();       // segment descriptors
80103883:	e8 a3 3d 00 00       	call   8010762b <seginit>
  picinit();    // disable pic
80103888:	e8 9b 01 00 00       	call   80103a28 <picinit>
  ioapicinit();    // another interrupt controller
8010388d:	e8 de f1 ff ff       	call   80102a70 <ioapicinit>
  consoleinit();   // console hardware
80103892:	e8 72 d2 ff ff       	call   80100b09 <consoleinit>
  uartinit();      // serial port
80103897:	e8 28 31 00 00       	call   801069c4 <uartinit>
  pinit();         // process table
8010389c:	e8 c0 05 00 00       	call   80103e61 <pinit>
  tvinit();        // trap vectors
801038a1:	e8 98 2c 00 00       	call   8010653e <tvinit>
  binit();         // buffer cache
801038a6:	e8 bb c7 ff ff       	call   80100066 <binit>
  fileinit();      // file table
801038ab:	e8 19 d7 ff ff       	call   80100fc9 <fileinit>
  ideinit();       // disk 
801038b0:	e8 74 ed ff ff       	call   80102629 <ideinit>
  startothers();   // start other processors
801038b5:	e8 8a 00 00 00       	call   80103944 <startothers>
  kinit2(P2V(4*1024*1024), P2V(PHYSTOP)); // must come after startothers()
801038ba:	83 ec 08             	sub    $0x8,%esp
801038bd:	68 00 00 00 a0       	push   $0xa0000000
801038c2:	68 00 00 40 80       	push   $0x80400000
801038c7:	e8 c2 f2 ff ff       	call   80102b8e <kinit2>
801038cc:	83 c4 10             	add    $0x10,%esp
  pci_init();
801038cf:	e8 fe 4e 00 00       	call   801087d2 <pci_init>
  arp_scan();
801038d4:	e8 33 5c 00 00       	call   8010950c <arp_scan>
  //i8254_recv();
  userinit();      // first user process
801038d9:	e8 64 07 00 00       	call   80104042 <userinit>

  mpmain();        // finish this processor's setup
801038de:	e8 1a 00 00 00       	call   801038fd <mpmain>

801038e3 <mpenter>:
}

// Other CPUs jump here from entryother.S.
static void
mpenter(void)
{
801038e3:	55                   	push   %ebp
801038e4:	89 e5                	mov    %esp,%ebp
801038e6:	83 ec 08             	sub    $0x8,%esp
  switchkvm();
801038e9:	e8 be 42 00 00       	call   80107bac <switchkvm>
  seginit();
801038ee:	e8 38 3d 00 00       	call   8010762b <seginit>
  lapicinit();
801038f3:	e8 ca f5 ff ff       	call   80102ec2 <lapicinit>
  mpmain();
801038f8:	e8 00 00 00 00       	call   801038fd <mpmain>

801038fd <mpmain>:
}

// Common CPU setup code.
static void
mpmain(void)
{
801038fd:	55                   	push   %ebp
801038fe:	89 e5                	mov    %esp,%ebp
80103900:	53                   	push   %ebx
80103901:	83 ec 04             	sub    $0x4,%esp
  cprintf("cpu%d: starting %d\n", cpuid(), cpuid());
80103904:	e8 76 05 00 00       	call   80103e7f <cpuid>
80103909:	89 c3                	mov    %eax,%ebx
8010390b:	e8 6f 05 00 00       	call   80103e7f <cpuid>
80103910:	83 ec 04             	sub    $0x4,%esp
80103913:	53                   	push   %ebx
80103914:	50                   	push   %eax
80103915:	68 99 a9 10 80       	push   $0x8010a999
8010391a:	e8 d5 ca ff ff       	call   801003f4 <cprintf>
8010391f:	83 c4 10             	add    $0x10,%esp
  idtinit();       // load idt register
80103922:	e8 8d 2d 00 00       	call   801066b4 <idtinit>
  xchg(&(mycpu()->started), 1); // tell startothers() we're up
80103927:	e8 6e 05 00 00       	call   80103e9a <mycpu>
8010392c:	05 a0 00 00 00       	add    $0xa0,%eax
80103931:	83 ec 08             	sub    $0x8,%esp
80103934:	6a 01                	push   $0x1
80103936:	50                   	push   %eax
80103937:	e8 f3 fe ff ff       	call   8010382f <xchg>
8010393c:	83 c4 10             	add    $0x10,%esp
  scheduler();     // start running processes
8010393f:	e8 f3 0e 00 00       	call   80104837 <scheduler>

80103944 <startothers>:
pde_t entrypgdir[];  // For entry.S

// Start the non-boot (AP) processors.
static void
startothers(void)
{
80103944:	55                   	push   %ebp
80103945:	89 e5                	mov    %esp,%ebp
80103947:	83 ec 18             	sub    $0x18,%esp
  char *stack;

  // Write entry code to unused memory at 0x7000.
  // The linker has placed the image of entryother.S in
  // _binary_entryother_start.
  code = P2V(0x7000);
8010394a:	c7 45 f0 00 70 00 80 	movl   $0x80007000,-0x10(%ebp)
  memmove(code, _binary_entryother_start, (uint)_binary_entryother_size);
80103951:	b8 8a 00 00 00       	mov    $0x8a,%eax
80103956:	83 ec 04             	sub    $0x4,%esp
80103959:	50                   	push   %eax
8010395a:	68 38 f5 10 80       	push   $0x8010f538
8010395f:	ff 75 f0             	push   -0x10(%ebp)
80103962:	e8 1d 18 00 00       	call   80105184 <memmove>
80103967:	83 c4 10             	add    $0x10,%esp

  for(c = cpus; c < cpus+ncpu; c++){
8010396a:	c7 45 f4 c0 9c 11 80 	movl   $0x80119cc0,-0xc(%ebp)
80103971:	eb 79                	jmp    801039ec <startothers+0xa8>
    if(c == mycpu()){  // We've started already.
80103973:	e8 22 05 00 00       	call   80103e9a <mycpu>
80103978:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010397b:	74 67                	je     801039e4 <startothers+0xa0>
      continue;
    }
    // Tell entryother.S what stack to use, where to enter, and what
    // pgdir to use. We cannot use kpgdir yet, because the AP processor
    // is running in low  memory, so we use entrypgdir for the APs too.
    stack = kalloc();
8010397d:	e8 08 f3 ff ff       	call   80102c8a <kalloc>
80103982:	89 45 ec             	mov    %eax,-0x14(%ebp)
    *(void**)(code-4) = stack + KSTACKSIZE;
80103985:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103988:	83 e8 04             	sub    $0x4,%eax
8010398b:	8b 55 ec             	mov    -0x14(%ebp),%edx
8010398e:	81 c2 00 10 00 00    	add    $0x1000,%edx
80103994:	89 10                	mov    %edx,(%eax)
    *(void**)(code-8) = mpenter;
80103996:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103999:	83 e8 08             	sub    $0x8,%eax
8010399c:	c7 00 e3 38 10 80    	movl   $0x801038e3,(%eax)
    *(int**)(code-12) = (void *) V2P(entrypgdir);
801039a2:	b8 00 e0 10 80       	mov    $0x8010e000,%eax
801039a7:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
801039ad:	8b 45 f0             	mov    -0x10(%ebp),%eax
801039b0:	83 e8 0c             	sub    $0xc,%eax
801039b3:	89 10                	mov    %edx,(%eax)

    lapicstartap(c->apicid, V2P(code));
801039b5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801039b8:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
801039be:	8b 45 f4             	mov    -0xc(%ebp),%eax
801039c1:	0f b6 00             	movzbl (%eax),%eax
801039c4:	0f b6 c0             	movzbl %al,%eax
801039c7:	83 ec 08             	sub    $0x8,%esp
801039ca:	52                   	push   %edx
801039cb:	50                   	push   %eax
801039cc:	e8 50 f6 ff ff       	call   80103021 <lapicstartap>
801039d1:	83 c4 10             	add    $0x10,%esp

    // wait for cpu to finish mpmain()
    while(c->started == 0)
801039d4:	90                   	nop
801039d5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801039d8:	8b 80 a0 00 00 00    	mov    0xa0(%eax),%eax
801039de:	85 c0                	test   %eax,%eax
801039e0:	74 f3                	je     801039d5 <startothers+0x91>
801039e2:	eb 01                	jmp    801039e5 <startothers+0xa1>
      continue;
801039e4:	90                   	nop
  for(c = cpus; c < cpus+ncpu; c++){
801039e5:	81 45 f4 b0 00 00 00 	addl   $0xb0,-0xc(%ebp)
801039ec:	a1 80 9f 11 80       	mov    0x80119f80,%eax
801039f1:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
801039f7:	05 c0 9c 11 80       	add    $0x80119cc0,%eax
801039fc:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801039ff:	0f 82 6e ff ff ff    	jb     80103973 <startothers+0x2f>
      ;
  }
}
80103a05:	90                   	nop
80103a06:	90                   	nop
80103a07:	c9                   	leave
80103a08:	c3                   	ret

80103a09 <outb>:
{
80103a09:	55                   	push   %ebp
80103a0a:	89 e5                	mov    %esp,%ebp
80103a0c:	83 ec 08             	sub    $0x8,%esp
80103a0f:	8b 55 08             	mov    0x8(%ebp),%edx
80103a12:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a15:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
80103a19:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80103a1c:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80103a20:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80103a24:	ee                   	out    %al,(%dx)
}
80103a25:	90                   	nop
80103a26:	c9                   	leave
80103a27:	c3                   	ret

80103a28 <picinit>:
#define IO_PIC2         0xA0    // Slave (IRQs 8-15)

// Don't use the 8259A interrupt controllers.  Xv6 assumes SMP hardware.
void
picinit(void)
{
80103a28:	55                   	push   %ebp
80103a29:	89 e5                	mov    %esp,%ebp
  // mask all interrupts
  outb(IO_PIC1+1, 0xFF);
80103a2b:	68 ff 00 00 00       	push   $0xff
80103a30:	6a 21                	push   $0x21
80103a32:	e8 d2 ff ff ff       	call   80103a09 <outb>
80103a37:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, 0xFF);
80103a3a:	68 ff 00 00 00       	push   $0xff
80103a3f:	68 a1 00 00 00       	push   $0xa1
80103a44:	e8 c0 ff ff ff       	call   80103a09 <outb>
80103a49:	83 c4 08             	add    $0x8,%esp
}
80103a4c:	90                   	nop
80103a4d:	c9                   	leave
80103a4e:	c3                   	ret

80103a4f <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
80103a4f:	55                   	push   %ebp
80103a50:	89 e5                	mov    %esp,%ebp
80103a52:	83 ec 18             	sub    $0x18,%esp
  struct pipe *p;

  p = 0;
80103a55:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  *f0 = *f1 = 0;
80103a5c:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a5f:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
80103a65:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a68:	8b 10                	mov    (%eax),%edx
80103a6a:	8b 45 08             	mov    0x8(%ebp),%eax
80103a6d:	89 10                	mov    %edx,(%eax)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
80103a6f:	e8 73 d5 ff ff       	call   80100fe7 <filealloc>
80103a74:	8b 55 08             	mov    0x8(%ebp),%edx
80103a77:	89 02                	mov    %eax,(%edx)
80103a79:	8b 45 08             	mov    0x8(%ebp),%eax
80103a7c:	8b 00                	mov    (%eax),%eax
80103a7e:	85 c0                	test   %eax,%eax
80103a80:	0f 84 c8 00 00 00    	je     80103b4e <pipealloc+0xff>
80103a86:	e8 5c d5 ff ff       	call   80100fe7 <filealloc>
80103a8b:	8b 55 0c             	mov    0xc(%ebp),%edx
80103a8e:	89 02                	mov    %eax,(%edx)
80103a90:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a93:	8b 00                	mov    (%eax),%eax
80103a95:	85 c0                	test   %eax,%eax
80103a97:	0f 84 b1 00 00 00    	je     80103b4e <pipealloc+0xff>
    goto bad;
  if((p = (struct pipe*)kalloc()) == 0)
80103a9d:	e8 e8 f1 ff ff       	call   80102c8a <kalloc>
80103aa2:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103aa5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80103aa9:	0f 84 a2 00 00 00    	je     80103b51 <pipealloc+0x102>
    goto bad;
  p->readopen = 1;
80103aaf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ab2:	c7 80 3c 02 00 00 01 	movl   $0x1,0x23c(%eax)
80103ab9:	00 00 00 
  p->writeopen = 1;
80103abc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103abf:	c7 80 40 02 00 00 01 	movl   $0x1,0x240(%eax)
80103ac6:	00 00 00 
  p->nwrite = 0;
80103ac9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103acc:	c7 80 38 02 00 00 00 	movl   $0x0,0x238(%eax)
80103ad3:	00 00 00 
  p->nread = 0;
80103ad6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ad9:	c7 80 34 02 00 00 00 	movl   $0x0,0x234(%eax)
80103ae0:	00 00 00 
  initlock(&p->lock, "pipe");
80103ae3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ae6:	83 ec 08             	sub    $0x8,%esp
80103ae9:	68 ad a9 10 80       	push   $0x8010a9ad
80103aee:	50                   	push   %eax
80103aef:	e8 39 13 00 00       	call   80104e2d <initlock>
80103af4:	83 c4 10             	add    $0x10,%esp
  (*f0)->type = FD_PIPE;
80103af7:	8b 45 08             	mov    0x8(%ebp),%eax
80103afa:	8b 00                	mov    (%eax),%eax
80103afc:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f0)->readable = 1;
80103b02:	8b 45 08             	mov    0x8(%ebp),%eax
80103b05:	8b 00                	mov    (%eax),%eax
80103b07:	c6 40 08 01          	movb   $0x1,0x8(%eax)
  (*f0)->writable = 0;
80103b0b:	8b 45 08             	mov    0x8(%ebp),%eax
80103b0e:	8b 00                	mov    (%eax),%eax
80103b10:	c6 40 09 00          	movb   $0x0,0x9(%eax)
  (*f0)->pipe = p;
80103b14:	8b 45 08             	mov    0x8(%ebp),%eax
80103b17:	8b 00                	mov    (%eax),%eax
80103b19:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103b1c:	89 50 0c             	mov    %edx,0xc(%eax)
  (*f1)->type = FD_PIPE;
80103b1f:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b22:	8b 00                	mov    (%eax),%eax
80103b24:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f1)->readable = 0;
80103b2a:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b2d:	8b 00                	mov    (%eax),%eax
80103b2f:	c6 40 08 00          	movb   $0x0,0x8(%eax)
  (*f1)->writable = 1;
80103b33:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b36:	8b 00                	mov    (%eax),%eax
80103b38:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  (*f1)->pipe = p;
80103b3c:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b3f:	8b 00                	mov    (%eax),%eax
80103b41:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103b44:	89 50 0c             	mov    %edx,0xc(%eax)
  return 0;
80103b47:	b8 00 00 00 00       	mov    $0x0,%eax
80103b4c:	eb 51                	jmp    80103b9f <pipealloc+0x150>
    goto bad;
80103b4e:	90                   	nop
80103b4f:	eb 01                	jmp    80103b52 <pipealloc+0x103>
    goto bad;
80103b51:	90                   	nop

//PAGEBREAK: 20
 bad:
  if(p)
80103b52:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80103b56:	74 0e                	je     80103b66 <pipealloc+0x117>
    kfree((char*)p);
80103b58:	83 ec 0c             	sub    $0xc,%esp
80103b5b:	ff 75 f4             	push   -0xc(%ebp)
80103b5e:	e8 8d f0 ff ff       	call   80102bf0 <kfree>
80103b63:	83 c4 10             	add    $0x10,%esp
  if(*f0)
80103b66:	8b 45 08             	mov    0x8(%ebp),%eax
80103b69:	8b 00                	mov    (%eax),%eax
80103b6b:	85 c0                	test   %eax,%eax
80103b6d:	74 11                	je     80103b80 <pipealloc+0x131>
    fileclose(*f0);
80103b6f:	8b 45 08             	mov    0x8(%ebp),%eax
80103b72:	8b 00                	mov    (%eax),%eax
80103b74:	83 ec 0c             	sub    $0xc,%esp
80103b77:	50                   	push   %eax
80103b78:	e8 28 d5 ff ff       	call   801010a5 <fileclose>
80103b7d:	83 c4 10             	add    $0x10,%esp
  if(*f1)
80103b80:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b83:	8b 00                	mov    (%eax),%eax
80103b85:	85 c0                	test   %eax,%eax
80103b87:	74 11                	je     80103b9a <pipealloc+0x14b>
    fileclose(*f1);
80103b89:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b8c:	8b 00                	mov    (%eax),%eax
80103b8e:	83 ec 0c             	sub    $0xc,%esp
80103b91:	50                   	push   %eax
80103b92:	e8 0e d5 ff ff       	call   801010a5 <fileclose>
80103b97:	83 c4 10             	add    $0x10,%esp
  return -1;
80103b9a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80103b9f:	c9                   	leave
80103ba0:	c3                   	ret

80103ba1 <pipeclose>:

void
pipeclose(struct pipe *p, int writable)
{
80103ba1:	55                   	push   %ebp
80103ba2:	89 e5                	mov    %esp,%ebp
80103ba4:	83 ec 08             	sub    $0x8,%esp
  acquire(&p->lock);
80103ba7:	8b 45 08             	mov    0x8(%ebp),%eax
80103baa:	83 ec 0c             	sub    $0xc,%esp
80103bad:	50                   	push   %eax
80103bae:	e8 9c 12 00 00       	call   80104e4f <acquire>
80103bb3:	83 c4 10             	add    $0x10,%esp
  if(writable){
80103bb6:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80103bba:	74 23                	je     80103bdf <pipeclose+0x3e>
    p->writeopen = 0;
80103bbc:	8b 45 08             	mov    0x8(%ebp),%eax
80103bbf:	c7 80 40 02 00 00 00 	movl   $0x0,0x240(%eax)
80103bc6:	00 00 00 
    wakeup(&p->nread);
80103bc9:	8b 45 08             	mov    0x8(%ebp),%eax
80103bcc:	05 34 02 00 00       	add    $0x234,%eax
80103bd1:	83 ec 0c             	sub    $0xc,%esp
80103bd4:	50                   	push   %eax
80103bd5:	e8 3b 0f 00 00       	call   80104b15 <wakeup>
80103bda:	83 c4 10             	add    $0x10,%esp
80103bdd:	eb 21                	jmp    80103c00 <pipeclose+0x5f>
  } else {
    p->readopen = 0;
80103bdf:	8b 45 08             	mov    0x8(%ebp),%eax
80103be2:	c7 80 3c 02 00 00 00 	movl   $0x0,0x23c(%eax)
80103be9:	00 00 00 
    wakeup(&p->nwrite);
80103bec:	8b 45 08             	mov    0x8(%ebp),%eax
80103bef:	05 38 02 00 00       	add    $0x238,%eax
80103bf4:	83 ec 0c             	sub    $0xc,%esp
80103bf7:	50                   	push   %eax
80103bf8:	e8 18 0f 00 00       	call   80104b15 <wakeup>
80103bfd:	83 c4 10             	add    $0x10,%esp
  }
  if(p->readopen == 0 && p->writeopen == 0){
80103c00:	8b 45 08             	mov    0x8(%ebp),%eax
80103c03:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
80103c09:	85 c0                	test   %eax,%eax
80103c0b:	75 2c                	jne    80103c39 <pipeclose+0x98>
80103c0d:	8b 45 08             	mov    0x8(%ebp),%eax
80103c10:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
80103c16:	85 c0                	test   %eax,%eax
80103c18:	75 1f                	jne    80103c39 <pipeclose+0x98>
    release(&p->lock);
80103c1a:	8b 45 08             	mov    0x8(%ebp),%eax
80103c1d:	83 ec 0c             	sub    $0xc,%esp
80103c20:	50                   	push   %eax
80103c21:	e8 97 12 00 00       	call   80104ebd <release>
80103c26:	83 c4 10             	add    $0x10,%esp
    kfree((char*)p);
80103c29:	83 ec 0c             	sub    $0xc,%esp
80103c2c:	ff 75 08             	push   0x8(%ebp)
80103c2f:	e8 bc ef ff ff       	call   80102bf0 <kfree>
80103c34:	83 c4 10             	add    $0x10,%esp
80103c37:	eb 10                	jmp    80103c49 <pipeclose+0xa8>
  } else
    release(&p->lock);
80103c39:	8b 45 08             	mov    0x8(%ebp),%eax
80103c3c:	83 ec 0c             	sub    $0xc,%esp
80103c3f:	50                   	push   %eax
80103c40:	e8 78 12 00 00       	call   80104ebd <release>
80103c45:	83 c4 10             	add    $0x10,%esp
}
80103c48:	90                   	nop
80103c49:	90                   	nop
80103c4a:	c9                   	leave
80103c4b:	c3                   	ret

80103c4c <pipewrite>:

//PAGEBREAK: 40
int
pipewrite(struct pipe *p, char *addr, int n)
{
80103c4c:	55                   	push   %ebp
80103c4d:	89 e5                	mov    %esp,%ebp
80103c4f:	53                   	push   %ebx
80103c50:	83 ec 14             	sub    $0x14,%esp
  int i;

  acquire(&p->lock);
80103c53:	8b 45 08             	mov    0x8(%ebp),%eax
80103c56:	83 ec 0c             	sub    $0xc,%esp
80103c59:	50                   	push   %eax
80103c5a:	e8 f0 11 00 00       	call   80104e4f <acquire>
80103c5f:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++){
80103c62:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103c69:	e9 ad 00 00 00       	jmp    80103d1b <pipewrite+0xcf>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
      if(p->readopen == 0 || myproc()->killed){
80103c6e:	8b 45 08             	mov    0x8(%ebp),%eax
80103c71:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
80103c77:	85 c0                	test   %eax,%eax
80103c79:	74 0c                	je     80103c87 <pipewrite+0x3b>
80103c7b:	e8 92 02 00 00       	call   80103f12 <myproc>
80103c80:	8b 40 24             	mov    0x24(%eax),%eax
80103c83:	85 c0                	test   %eax,%eax
80103c85:	74 19                	je     80103ca0 <pipewrite+0x54>
        release(&p->lock);
80103c87:	8b 45 08             	mov    0x8(%ebp),%eax
80103c8a:	83 ec 0c             	sub    $0xc,%esp
80103c8d:	50                   	push   %eax
80103c8e:	e8 2a 12 00 00       	call   80104ebd <release>
80103c93:	83 c4 10             	add    $0x10,%esp
        return -1;
80103c96:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103c9b:	e9 a9 00 00 00       	jmp    80103d49 <pipewrite+0xfd>
      }
      wakeup(&p->nread);
80103ca0:	8b 45 08             	mov    0x8(%ebp),%eax
80103ca3:	05 34 02 00 00       	add    $0x234,%eax
80103ca8:	83 ec 0c             	sub    $0xc,%esp
80103cab:	50                   	push   %eax
80103cac:	e8 64 0e 00 00       	call   80104b15 <wakeup>
80103cb1:	83 c4 10             	add    $0x10,%esp
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80103cb4:	8b 45 08             	mov    0x8(%ebp),%eax
80103cb7:	8b 55 08             	mov    0x8(%ebp),%edx
80103cba:	81 c2 38 02 00 00    	add    $0x238,%edx
80103cc0:	83 ec 08             	sub    $0x8,%esp
80103cc3:	50                   	push   %eax
80103cc4:	52                   	push   %edx
80103cc5:	e8 61 0d 00 00       	call   80104a2b <sleep>
80103cca:	83 c4 10             	add    $0x10,%esp
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
80103ccd:	8b 45 08             	mov    0x8(%ebp),%eax
80103cd0:	8b 90 38 02 00 00    	mov    0x238(%eax),%edx
80103cd6:	8b 45 08             	mov    0x8(%ebp),%eax
80103cd9:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
80103cdf:	05 00 02 00 00       	add    $0x200,%eax
80103ce4:	39 c2                	cmp    %eax,%edx
80103ce6:	74 86                	je     80103c6e <pipewrite+0x22>
    }
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
80103ce8:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103ceb:	8b 45 0c             	mov    0xc(%ebp),%eax
80103cee:	8d 1c 02             	lea    (%edx,%eax,1),%ebx
80103cf1:	8b 45 08             	mov    0x8(%ebp),%eax
80103cf4:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80103cfa:	8d 48 01             	lea    0x1(%eax),%ecx
80103cfd:	8b 55 08             	mov    0x8(%ebp),%edx
80103d00:	89 8a 38 02 00 00    	mov    %ecx,0x238(%edx)
80103d06:	25 ff 01 00 00       	and    $0x1ff,%eax
80103d0b:	89 c1                	mov    %eax,%ecx
80103d0d:	0f b6 13             	movzbl (%ebx),%edx
80103d10:	8b 45 08             	mov    0x8(%ebp),%eax
80103d13:	88 54 08 34          	mov    %dl,0x34(%eax,%ecx,1)
  for(i = 0; i < n; i++){
80103d17:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103d1b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d1e:	3b 45 10             	cmp    0x10(%ebp),%eax
80103d21:	7c aa                	jl     80103ccd <pipewrite+0x81>
  }
  wakeup(&p->nread);  //DOC: pipewrite-wakeup1
80103d23:	8b 45 08             	mov    0x8(%ebp),%eax
80103d26:	05 34 02 00 00       	add    $0x234,%eax
80103d2b:	83 ec 0c             	sub    $0xc,%esp
80103d2e:	50                   	push   %eax
80103d2f:	e8 e1 0d 00 00       	call   80104b15 <wakeup>
80103d34:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80103d37:	8b 45 08             	mov    0x8(%ebp),%eax
80103d3a:	83 ec 0c             	sub    $0xc,%esp
80103d3d:	50                   	push   %eax
80103d3e:	e8 7a 11 00 00       	call   80104ebd <release>
80103d43:	83 c4 10             	add    $0x10,%esp
  return n;
80103d46:	8b 45 10             	mov    0x10(%ebp),%eax
}
80103d49:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80103d4c:	c9                   	leave
80103d4d:	c3                   	ret

80103d4e <piperead>:

int
piperead(struct pipe *p, char *addr, int n)
{
80103d4e:	55                   	push   %ebp
80103d4f:	89 e5                	mov    %esp,%ebp
80103d51:	83 ec 18             	sub    $0x18,%esp
  int i;

  acquire(&p->lock);
80103d54:	8b 45 08             	mov    0x8(%ebp),%eax
80103d57:	83 ec 0c             	sub    $0xc,%esp
80103d5a:	50                   	push   %eax
80103d5b:	e8 ef 10 00 00       	call   80104e4f <acquire>
80103d60:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80103d63:	eb 3e                	jmp    80103da3 <piperead+0x55>
    if(myproc()->killed){
80103d65:	e8 a8 01 00 00       	call   80103f12 <myproc>
80103d6a:	8b 40 24             	mov    0x24(%eax),%eax
80103d6d:	85 c0                	test   %eax,%eax
80103d6f:	74 19                	je     80103d8a <piperead+0x3c>
      release(&p->lock);
80103d71:	8b 45 08             	mov    0x8(%ebp),%eax
80103d74:	83 ec 0c             	sub    $0xc,%esp
80103d77:	50                   	push   %eax
80103d78:	e8 40 11 00 00       	call   80104ebd <release>
80103d7d:	83 c4 10             	add    $0x10,%esp
      return -1;
80103d80:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103d85:	e9 be 00 00 00       	jmp    80103e48 <piperead+0xfa>
    }
    sleep(&p->nread, &p->lock); //DOC: piperead-sleep
80103d8a:	8b 45 08             	mov    0x8(%ebp),%eax
80103d8d:	8b 55 08             	mov    0x8(%ebp),%edx
80103d90:	81 c2 34 02 00 00    	add    $0x234,%edx
80103d96:	83 ec 08             	sub    $0x8,%esp
80103d99:	50                   	push   %eax
80103d9a:	52                   	push   %edx
80103d9b:	e8 8b 0c 00 00       	call   80104a2b <sleep>
80103da0:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80103da3:	8b 45 08             	mov    0x8(%ebp),%eax
80103da6:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
80103dac:	8b 45 08             	mov    0x8(%ebp),%eax
80103daf:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80103db5:	39 c2                	cmp    %eax,%edx
80103db7:	75 0d                	jne    80103dc6 <piperead+0x78>
80103db9:	8b 45 08             	mov    0x8(%ebp),%eax
80103dbc:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
80103dc2:	85 c0                	test   %eax,%eax
80103dc4:	75 9f                	jne    80103d65 <piperead+0x17>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
80103dc6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103dcd:	eb 48                	jmp    80103e17 <piperead+0xc9>
    if(p->nread == p->nwrite)
80103dcf:	8b 45 08             	mov    0x8(%ebp),%eax
80103dd2:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
80103dd8:	8b 45 08             	mov    0x8(%ebp),%eax
80103ddb:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80103de1:	39 c2                	cmp    %eax,%edx
80103de3:	74 3c                	je     80103e21 <piperead+0xd3>
      break;
    addr[i] = p->data[p->nread++ % PIPESIZE];
80103de5:	8b 45 08             	mov    0x8(%ebp),%eax
80103de8:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
80103dee:	8d 48 01             	lea    0x1(%eax),%ecx
80103df1:	8b 55 08             	mov    0x8(%ebp),%edx
80103df4:	89 8a 34 02 00 00    	mov    %ecx,0x234(%edx)
80103dfa:	25 ff 01 00 00       	and    $0x1ff,%eax
80103dff:	89 c1                	mov    %eax,%ecx
80103e01:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103e04:	8b 45 0c             	mov    0xc(%ebp),%eax
80103e07:	01 c2                	add    %eax,%edx
80103e09:	8b 45 08             	mov    0x8(%ebp),%eax
80103e0c:	0f b6 44 08 34       	movzbl 0x34(%eax,%ecx,1),%eax
80103e11:	88 02                	mov    %al,(%edx)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
80103e13:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103e17:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103e1a:	3b 45 10             	cmp    0x10(%ebp),%eax
80103e1d:	7c b0                	jl     80103dcf <piperead+0x81>
80103e1f:	eb 01                	jmp    80103e22 <piperead+0xd4>
      break;
80103e21:	90                   	nop
  }
  wakeup(&p->nwrite);  //DOC: piperead-wakeup
80103e22:	8b 45 08             	mov    0x8(%ebp),%eax
80103e25:	05 38 02 00 00       	add    $0x238,%eax
80103e2a:	83 ec 0c             	sub    $0xc,%esp
80103e2d:	50                   	push   %eax
80103e2e:	e8 e2 0c 00 00       	call   80104b15 <wakeup>
80103e33:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80103e36:	8b 45 08             	mov    0x8(%ebp),%eax
80103e39:	83 ec 0c             	sub    $0xc,%esp
80103e3c:	50                   	push   %eax
80103e3d:	e8 7b 10 00 00       	call   80104ebd <release>
80103e42:	83 c4 10             	add    $0x10,%esp
  return i;
80103e45:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80103e48:	c9                   	leave
80103e49:	c3                   	ret

80103e4a <readeflags>:
{
80103e4a:	55                   	push   %ebp
80103e4b:	89 e5                	mov    %esp,%ebp
80103e4d:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80103e50:	9c                   	pushf
80103e51:	58                   	pop    %eax
80103e52:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80103e55:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80103e58:	c9                   	leave
80103e59:	c3                   	ret

80103e5a <sti>:
{
80103e5a:	55                   	push   %ebp
80103e5b:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80103e5d:	fb                   	sti
}
80103e5e:	90                   	nop
80103e5f:	5d                   	pop    %ebp
80103e60:	c3                   	ret

80103e61 <pinit>:

static void wakeup1(void *chan);

void
pinit(void)
{
80103e61:	55                   	push   %ebp
80103e62:	89 e5                	mov    %esp,%ebp
80103e64:	83 ec 08             	sub    $0x8,%esp
  initlock(&ptable.lock, "ptable");
80103e67:	83 ec 08             	sub    $0x8,%esp
80103e6a:	68 b4 a9 10 80       	push   $0x8010a9b4
80103e6f:	68 40 72 11 80       	push   $0x80117240
80103e74:	e8 b4 0f 00 00       	call   80104e2d <initlock>
80103e79:	83 c4 10             	add    $0x10,%esp
}
80103e7c:	90                   	nop
80103e7d:	c9                   	leave
80103e7e:	c3                   	ret

80103e7f <cpuid>:

// Must be called with interrupts disabled
int
cpuid() {
80103e7f:	55                   	push   %ebp
80103e80:	89 e5                	mov    %esp,%ebp
80103e82:	83 ec 08             	sub    $0x8,%esp
  return mycpu()-cpus;
80103e85:	e8 10 00 00 00       	call   80103e9a <mycpu>
80103e8a:	2d c0 9c 11 80       	sub    $0x80119cc0,%eax
80103e8f:	c1 f8 04             	sar    $0x4,%eax
80103e92:	69 c0 a3 8b 2e ba    	imul   $0xba2e8ba3,%eax,%eax
}
80103e98:	c9                   	leave
80103e99:	c3                   	ret

80103e9a <mycpu>:

// Must be called with interrupts disabled to avoid the caller being
// rescheduled between reading lapicid and running through the loop.
struct cpu*
mycpu(void)
{
80103e9a:	55                   	push   %ebp
80103e9b:	89 e5                	mov    %esp,%ebp
80103e9d:	83 ec 18             	sub    $0x18,%esp
  int apicid, i;
  
  if(readeflags()&FL_IF){
80103ea0:	e8 a5 ff ff ff       	call   80103e4a <readeflags>
80103ea5:	25 00 02 00 00       	and    $0x200,%eax
80103eaa:	85 c0                	test   %eax,%eax
80103eac:	74 0d                	je     80103ebb <mycpu+0x21>
    panic("mycpu called with interrupts enabled\n");
80103eae:	83 ec 0c             	sub    $0xc,%esp
80103eb1:	68 bc a9 10 80       	push   $0x8010a9bc
80103eb6:	e8 ee c6 ff ff       	call   801005a9 <panic>
  }

  apicid = lapicid();
80103ebb:	e8 1e f1 ff ff       	call   80102fde <lapicid>
80103ec0:	89 45 f0             	mov    %eax,-0x10(%ebp)
  // APIC IDs are not guaranteed to be contiguous. Maybe we should have
  // a reverse map, or reserve a register to store &cpus[i].
  for (i = 0; i < ncpu; ++i) {
80103ec3:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103eca:	eb 2d                	jmp    80103ef9 <mycpu+0x5f>
    if (cpus[i].apicid == apicid){
80103ecc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ecf:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
80103ed5:	05 c0 9c 11 80       	add    $0x80119cc0,%eax
80103eda:	0f b6 00             	movzbl (%eax),%eax
80103edd:	0f b6 c0             	movzbl %al,%eax
80103ee0:	39 45 f0             	cmp    %eax,-0x10(%ebp)
80103ee3:	75 10                	jne    80103ef5 <mycpu+0x5b>
      return &cpus[i];
80103ee5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ee8:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
80103eee:	05 c0 9c 11 80       	add    $0x80119cc0,%eax
80103ef3:	eb 1b                	jmp    80103f10 <mycpu+0x76>
  for (i = 0; i < ncpu; ++i) {
80103ef5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103ef9:	a1 80 9f 11 80       	mov    0x80119f80,%eax
80103efe:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103f01:	7c c9                	jl     80103ecc <mycpu+0x32>
    }
  }
  panic("unknown apicid\n");
80103f03:	83 ec 0c             	sub    $0xc,%esp
80103f06:	68 e2 a9 10 80       	push   $0x8010a9e2
80103f0b:	e8 99 c6 ff ff       	call   801005a9 <panic>
}
80103f10:	c9                   	leave
80103f11:	c3                   	ret

80103f12 <myproc>:

// Disable interrupts so that we are not rescheduled
// while reading proc from the cpu structure
struct proc*
myproc(void) {
80103f12:	55                   	push   %ebp
80103f13:	89 e5                	mov    %esp,%ebp
80103f15:	83 ec 18             	sub    $0x18,%esp
  struct cpu *c;
  struct proc *p;
  pushcli();
80103f18:	e8 9d 10 00 00       	call   80104fba <pushcli>
  c = mycpu();
80103f1d:	e8 78 ff ff ff       	call   80103e9a <mycpu>
80103f22:	89 45 f4             	mov    %eax,-0xc(%ebp)
  p = c->proc;
80103f25:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f28:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80103f2e:	89 45 f0             	mov    %eax,-0x10(%ebp)
  popcli();
80103f31:	e8 d1 10 00 00       	call   80105007 <popcli>
  return p;
80103f36:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80103f39:	c9                   	leave
80103f3a:	c3                   	ret

80103f3b <allocproc>:
// If found, change state to EMBRYO and initialize
// state required to run in the kernel.
// Otherwise return 0.
static struct proc*
allocproc(void)
{
80103f3b:	55                   	push   %ebp
80103f3c:	89 e5                	mov    %esp,%ebp
80103f3e:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  char *sp;

  acquire(&ptable.lock);
80103f41:	83 ec 0c             	sub    $0xc,%esp
80103f44:	68 40 72 11 80       	push   $0x80117240
80103f49:	e8 01 0f 00 00       	call   80104e4f <acquire>
80103f4e:	83 c4 10             	add    $0x10,%esp

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80103f51:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80103f58:	eb 11                	jmp    80103f6b <allocproc+0x30>
    if(p->state == UNUSED){
80103f5a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f5d:	8b 40 0c             	mov    0xc(%eax),%eax
80103f60:	85 c0                	test   %eax,%eax
80103f62:	74 2a                	je     80103f8e <allocproc+0x53>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80103f64:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
80103f6b:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
80103f72:	72 e6                	jb     80103f5a <allocproc+0x1f>
      goto found;
    }

  release(&ptable.lock);
80103f74:	83 ec 0c             	sub    $0xc,%esp
80103f77:	68 40 72 11 80       	push   $0x80117240
80103f7c:	e8 3c 0f 00 00       	call   80104ebd <release>
80103f81:	83 c4 10             	add    $0x10,%esp
  return 0;
80103f84:	b8 00 00 00 00       	mov    $0x0,%eax
80103f89:	e9 b2 00 00 00       	jmp    80104040 <allocproc+0x105>
      goto found;
80103f8e:	90                   	nop

found:
  p->state = EMBRYO;
80103f8f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f92:	c7 40 0c 01 00 00 00 	movl   $0x1,0xc(%eax)
  p->pid = nextpid++;
80103f99:	a1 00 f0 10 80       	mov    0x8010f000,%eax
80103f9e:	8d 50 01             	lea    0x1(%eax),%edx
80103fa1:	89 15 00 f0 10 80    	mov    %edx,0x8010f000
80103fa7:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103faa:	89 42 10             	mov    %eax,0x10(%edx)

  release(&ptable.lock);
80103fad:	83 ec 0c             	sub    $0xc,%esp
80103fb0:	68 40 72 11 80       	push   $0x80117240
80103fb5:	e8 03 0f 00 00       	call   80104ebd <release>
80103fba:	83 c4 10             	add    $0x10,%esp


  // Allocate kernel stack.
  if((p->kstack = kalloc()) == 0){
80103fbd:	e8 c8 ec ff ff       	call   80102c8a <kalloc>
80103fc2:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103fc5:	89 42 08             	mov    %eax,0x8(%edx)
80103fc8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fcb:	8b 40 08             	mov    0x8(%eax),%eax
80103fce:	85 c0                	test   %eax,%eax
80103fd0:	75 11                	jne    80103fe3 <allocproc+0xa8>
    p->state = UNUSED;
80103fd2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fd5:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return 0;
80103fdc:	b8 00 00 00 00       	mov    $0x0,%eax
80103fe1:	eb 5d                	jmp    80104040 <allocproc+0x105>
  }
  sp = p->kstack + KSTACKSIZE;
80103fe3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fe6:	8b 40 08             	mov    0x8(%eax),%eax
80103fe9:	05 00 10 00 00       	add    $0x1000,%eax
80103fee:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // Leave room for trap frame.
  sp -= sizeof *p->tf;
80103ff1:	83 6d f0 4c          	subl   $0x4c,-0x10(%ebp)
  p->tf = (struct trapframe*)sp;
80103ff5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ff8:	8b 55 f0             	mov    -0x10(%ebp),%edx
80103ffb:	89 50 18             	mov    %edx,0x18(%eax)

  // Set up new context to start executing at forkret,
  // which returns to trapret.
  sp -= 4;
80103ffe:	83 6d f0 04          	subl   $0x4,-0x10(%ebp)
  *(uint*)sp = (uint)trapret;
80104002:	ba f8 64 10 80       	mov    $0x801064f8,%edx
80104007:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010400a:	89 10                	mov    %edx,(%eax)

  sp -= sizeof *p->context;
8010400c:	83 6d f0 14          	subl   $0x14,-0x10(%ebp)
  p->context = (struct context*)sp;
80104010:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104013:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104016:	89 50 1c             	mov    %edx,0x1c(%eax)
  memset(p->context, 0, sizeof *p->context);
80104019:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010401c:	8b 40 1c             	mov    0x1c(%eax),%eax
8010401f:	83 ec 04             	sub    $0x4,%esp
80104022:	6a 14                	push   $0x14
80104024:	6a 00                	push   $0x0
80104026:	50                   	push   %eax
80104027:	e8 99 10 00 00       	call   801050c5 <memset>
8010402c:	83 c4 10             	add    $0x10,%esp
  p->context->eip = (uint)forkret;
8010402f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104032:	8b 40 1c             	mov    0x1c(%eax),%eax
80104035:	ba e5 49 10 80       	mov    $0x801049e5,%edx
8010403a:	89 50 10             	mov    %edx,0x10(%eax)

  return p;
8010403d:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80104040:	c9                   	leave
80104041:	c3                   	ret

80104042 <userinit>:

//PAGEBREAK: 32
// Set up first user process.
void
userinit(void)
{
80104042:	55                   	push   %ebp
80104043:	89 e5                	mov    %esp,%ebp
80104045:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  extern char _binary_initcode_start[], _binary_initcode_size[];

  p = allocproc();
80104048:	e8 ee fe ff ff       	call   80103f3b <allocproc>
8010404d:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  initproc = p;
80104050:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104053:	a3 74 94 11 80       	mov    %eax,0x80119474
  if((p->pgdir = setupkvm()) == 0){
80104058:	e8 4a 3a 00 00       	call   80107aa7 <setupkvm>
8010405d:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104060:	89 42 04             	mov    %eax,0x4(%edx)
80104063:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104066:	8b 40 04             	mov    0x4(%eax),%eax
80104069:	85 c0                	test   %eax,%eax
8010406b:	75 0d                	jne    8010407a <userinit+0x38>
    panic("userinit: out of memory?");
8010406d:	83 ec 0c             	sub    $0xc,%esp
80104070:	68 f2 a9 10 80       	push   $0x8010a9f2
80104075:	e8 2f c5 ff ff       	call   801005a9 <panic>
  }
  inituvm(p->pgdir, _binary_initcode_start, (int)_binary_initcode_size);
8010407a:	ba 2c 00 00 00       	mov    $0x2c,%edx
8010407f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104082:	8b 40 04             	mov    0x4(%eax),%eax
80104085:	83 ec 04             	sub    $0x4,%esp
80104088:	52                   	push   %edx
80104089:	68 0c f5 10 80       	push   $0x8010f50c
8010408e:	50                   	push   %eax
8010408f:	e8 d0 3c 00 00       	call   80107d64 <inituvm>
80104094:	83 c4 10             	add    $0x10,%esp
  p->sz = PGSIZE;
80104097:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010409a:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  memset(p->tf, 0, sizeof(*p->tf));
801040a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040a3:	8b 40 18             	mov    0x18(%eax),%eax
801040a6:	83 ec 04             	sub    $0x4,%esp
801040a9:	6a 4c                	push   $0x4c
801040ab:	6a 00                	push   $0x0
801040ad:	50                   	push   %eax
801040ae:	e8 12 10 00 00       	call   801050c5 <memset>
801040b3:	83 c4 10             	add    $0x10,%esp
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
801040b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040b9:	8b 40 18             	mov    0x18(%eax),%eax
801040bc:	66 c7 40 3c 1b 00    	movw   $0x1b,0x3c(%eax)
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801040c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040c5:	8b 40 18             	mov    0x18(%eax),%eax
801040c8:	66 c7 40 2c 23 00    	movw   $0x23,0x2c(%eax)
  p->tf->es = p->tf->ds;
801040ce:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040d1:	8b 50 18             	mov    0x18(%eax),%edx
801040d4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040d7:	8b 40 18             	mov    0x18(%eax),%eax
801040da:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
801040de:	66 89 50 28          	mov    %dx,0x28(%eax)
  p->tf->ss = p->tf->ds;
801040e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040e5:	8b 50 18             	mov    0x18(%eax),%edx
801040e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040eb:	8b 40 18             	mov    0x18(%eax),%eax
801040ee:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
801040f2:	66 89 50 48          	mov    %dx,0x48(%eax)
  p->tf->eflags = FL_IF;
801040f6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040f9:	8b 40 18             	mov    0x18(%eax),%eax
801040fc:	c7 40 40 00 02 00 00 	movl   $0x200,0x40(%eax)
  p->tf->esp = PGSIZE;
80104103:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104106:	8b 40 18             	mov    0x18(%eax),%eax
80104109:	c7 40 44 00 10 00 00 	movl   $0x1000,0x44(%eax)
  p->tf->eip = 0;  // beginning of initcode.S
80104110:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104113:	8b 40 18             	mov    0x18(%eax),%eax
80104116:	c7 40 38 00 00 00 00 	movl   $0x0,0x38(%eax)

  safestrcpy(p->name, "initcode", sizeof(p->name));
8010411d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104120:	83 c0 6c             	add    $0x6c,%eax
80104123:	83 ec 04             	sub    $0x4,%esp
80104126:	6a 10                	push   $0x10
80104128:	68 0b aa 10 80       	push   $0x8010aa0b
8010412d:	50                   	push   %eax
8010412e:	e8 95 11 00 00       	call   801052c8 <safestrcpy>
80104133:	83 c4 10             	add    $0x10,%esp
  p->cwd = namei("/");
80104136:	83 ec 0c             	sub    $0xc,%esp
80104139:	68 14 aa 10 80       	push   $0x8010aa14
8010413e:	e8 e2 e3 ff ff       	call   80102525 <namei>
80104143:	83 c4 10             	add    $0x10,%esp
80104146:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104149:	89 42 68             	mov    %eax,0x68(%edx)

  // this assignment to p->state lets other cores
  // run this process. the acquire forces the above
  // writes to be visible, and the lock is also needed
  // because the assignment might not be atomic.
  acquire(&ptable.lock);
8010414c:	83 ec 0c             	sub    $0xc,%esp
8010414f:	68 40 72 11 80       	push   $0x80117240
80104154:	e8 f6 0c 00 00       	call   80104e4f <acquire>
80104159:	83 c4 10             	add    $0x10,%esp

  p->state = RUNNABLE;
8010415c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010415f:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)

  release(&ptable.lock);
80104166:	83 ec 0c             	sub    $0xc,%esp
80104169:	68 40 72 11 80       	push   $0x80117240
8010416e:	e8 4a 0d 00 00       	call   80104ebd <release>
80104173:	83 c4 10             	add    $0x10,%esp
}
80104176:	90                   	nop
80104177:	c9                   	leave
80104178:	c3                   	ret

80104179 <growproc>:

// Grow current process's memory by n bytes.
// Return 0 on success, -1 on failure.
int
growproc(int n)
{
80104179:	55                   	push   %ebp
8010417a:	89 e5                	mov    %esp,%ebp
8010417c:	83 ec 18             	sub    $0x18,%esp
  uint sz;
  struct proc *curproc = myproc();
8010417f:	e8 8e fd ff ff       	call   80103f12 <myproc>
80104184:	89 45 f0             	mov    %eax,-0x10(%ebp)

  sz = curproc->sz;
80104187:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010418a:	8b 00                	mov    (%eax),%eax
8010418c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(n > 0){
8010418f:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80104193:	7e 2e                	jle    801041c3 <growproc+0x4a>
    if((sz = allocuvm(curproc->pgdir, sz, sz + n)) == 0)
80104195:	8b 55 08             	mov    0x8(%ebp),%edx
80104198:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010419b:	01 c2                	add    %eax,%edx
8010419d:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041a0:	8b 40 04             	mov    0x4(%eax),%eax
801041a3:	83 ec 04             	sub    $0x4,%esp
801041a6:	52                   	push   %edx
801041a7:	ff 75 f4             	push   -0xc(%ebp)
801041aa:	50                   	push   %eax
801041ab:	e8 f1 3c 00 00       	call   80107ea1 <allocuvm>
801041b0:	83 c4 10             	add    $0x10,%esp
801041b3:	89 45 f4             	mov    %eax,-0xc(%ebp)
801041b6:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801041ba:	75 3b                	jne    801041f7 <growproc+0x7e>
      return -1;
801041bc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801041c1:	eb 4f                	jmp    80104212 <growproc+0x99>
  } else if(n < 0){
801041c3:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801041c7:	79 2e                	jns    801041f7 <growproc+0x7e>
    if((sz = deallocuvm(curproc->pgdir, sz, sz + n)) == 0)
801041c9:	8b 55 08             	mov    0x8(%ebp),%edx
801041cc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801041cf:	01 c2                	add    %eax,%edx
801041d1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041d4:	8b 40 04             	mov    0x4(%eax),%eax
801041d7:	83 ec 04             	sub    $0x4,%esp
801041da:	52                   	push   %edx
801041db:	ff 75 f4             	push   -0xc(%ebp)
801041de:	50                   	push   %eax
801041df:	e8 c2 3d 00 00       	call   80107fa6 <deallocuvm>
801041e4:	83 c4 10             	add    $0x10,%esp
801041e7:	89 45 f4             	mov    %eax,-0xc(%ebp)
801041ea:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801041ee:	75 07                	jne    801041f7 <growproc+0x7e>
      return -1;
801041f0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801041f5:	eb 1b                	jmp    80104212 <growproc+0x99>
  }
  curproc->sz = sz;
801041f7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041fa:	8b 55 f4             	mov    -0xc(%ebp),%edx
801041fd:	89 10                	mov    %edx,(%eax)
  switchuvm(curproc);
801041ff:	83 ec 0c             	sub    $0xc,%esp
80104202:	ff 75 f0             	push   -0x10(%ebp)
80104205:	e8 bb 39 00 00       	call   80107bc5 <switchuvm>
8010420a:	83 c4 10             	add    $0x10,%esp
  return 0;
8010420d:	b8 00 00 00 00       	mov    $0x0,%eax
}
80104212:	c9                   	leave
80104213:	c3                   	ret

80104214 <fork>:
// Create a new process copying p as the parent.
// Sets up stack to return as if from system call.
// Caller must set state of returned proc to RUNNABLE.
int
fork(void)
{
80104214:	55                   	push   %ebp
80104215:	89 e5                	mov    %esp,%ebp
80104217:	57                   	push   %edi
80104218:	56                   	push   %esi
80104219:	53                   	push   %ebx
8010421a:	83 ec 1c             	sub    $0x1c,%esp
  int i, pid;
  struct proc *np;
  struct proc *curproc = myproc();
8010421d:	e8 f0 fc ff ff       	call   80103f12 <myproc>
80104222:	89 45 e0             	mov    %eax,-0x20(%ebp)

  // Allocate process.
  if((np = allocproc()) == 0){
80104225:	e8 11 fd ff ff       	call   80103f3b <allocproc>
8010422a:	89 45 dc             	mov    %eax,-0x24(%ebp)
8010422d:	83 7d dc 00          	cmpl   $0x0,-0x24(%ebp)
80104231:	75 0a                	jne    8010423d <fork+0x29>
    return -1;
80104233:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104238:	e9 48 01 00 00       	jmp    80104385 <fork+0x171>
  }

  // Copy process state from proc.
  if((np->pgdir = copyuvm(curproc->pgdir, curproc->sz)) == 0){
8010423d:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104240:	8b 10                	mov    (%eax),%edx
80104242:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104245:	8b 40 04             	mov    0x4(%eax),%eax
80104248:	83 ec 08             	sub    $0x8,%esp
8010424b:	52                   	push   %edx
8010424c:	50                   	push   %eax
8010424d:	e8 f2 3e 00 00       	call   80108144 <copyuvm>
80104252:	83 c4 10             	add    $0x10,%esp
80104255:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104258:	89 42 04             	mov    %eax,0x4(%edx)
8010425b:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010425e:	8b 40 04             	mov    0x4(%eax),%eax
80104261:	85 c0                	test   %eax,%eax
80104263:	75 30                	jne    80104295 <fork+0x81>
    kfree(np->kstack);
80104265:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104268:	8b 40 08             	mov    0x8(%eax),%eax
8010426b:	83 ec 0c             	sub    $0xc,%esp
8010426e:	50                   	push   %eax
8010426f:	e8 7c e9 ff ff       	call   80102bf0 <kfree>
80104274:	83 c4 10             	add    $0x10,%esp
    np->kstack = 0;
80104277:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010427a:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
    np->state = UNUSED;
80104281:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104284:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return -1;
8010428b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104290:	e9 f0 00 00 00       	jmp    80104385 <fork+0x171>
  }
  np->sz = curproc->sz;
80104295:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104298:	8b 10                	mov    (%eax),%edx
8010429a:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010429d:	89 10                	mov    %edx,(%eax)
  np->parent = curproc;
8010429f:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042a2:	8b 55 e0             	mov    -0x20(%ebp),%edx
801042a5:	89 50 14             	mov    %edx,0x14(%eax)
  *np->tf = *curproc->tf;
801042a8:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042ab:	8b 48 18             	mov    0x18(%eax),%ecx
801042ae:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042b1:	8b 40 18             	mov    0x18(%eax),%eax
801042b4:	89 c2                	mov    %eax,%edx
801042b6:	89 cb                	mov    %ecx,%ebx
801042b8:	b8 13 00 00 00       	mov    $0x13,%eax
801042bd:	89 d7                	mov    %edx,%edi
801042bf:	89 de                	mov    %ebx,%esi
801042c1:	89 c1                	mov    %eax,%ecx
801042c3:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)

  // Clear %eax so that fork returns 0 in the child.
  np->tf->eax = 0;
801042c5:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042c8:	8b 40 18             	mov    0x18(%eax),%eax
801042cb:	c7 40 1c 00 00 00 00 	movl   $0x0,0x1c(%eax)

  for(i = 0; i < NOFILE; i++)
801042d2:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
801042d9:	eb 3b                	jmp    80104316 <fork+0x102>
    if(curproc->ofile[i])
801042db:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042de:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801042e1:	83 c2 08             	add    $0x8,%edx
801042e4:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801042e8:	85 c0                	test   %eax,%eax
801042ea:	74 26                	je     80104312 <fork+0xfe>
      np->ofile[i] = filedup(curproc->ofile[i]);
801042ec:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042ef:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801042f2:	83 c2 08             	add    $0x8,%edx
801042f5:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801042f9:	83 ec 0c             	sub    $0xc,%esp
801042fc:	50                   	push   %eax
801042fd:	e8 52 cd ff ff       	call   80101054 <filedup>
80104302:	83 c4 10             	add    $0x10,%esp
80104305:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104308:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
8010430b:	83 c1 08             	add    $0x8,%ecx
8010430e:	89 44 8a 08          	mov    %eax,0x8(%edx,%ecx,4)
  for(i = 0; i < NOFILE; i++)
80104312:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80104316:	83 7d e4 0f          	cmpl   $0xf,-0x1c(%ebp)
8010431a:	7e bf                	jle    801042db <fork+0xc7>
  np->cwd = idup(curproc->cwd);
8010431c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010431f:	8b 40 68             	mov    0x68(%eax),%eax
80104322:	83 ec 0c             	sub    $0xc,%esp
80104325:	50                   	push   %eax
80104326:	e8 8d d6 ff ff       	call   801019b8 <idup>
8010432b:	83 c4 10             	add    $0x10,%esp
8010432e:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104331:	89 42 68             	mov    %eax,0x68(%edx)

  safestrcpy(np->name, curproc->name, sizeof(curproc->name));
80104334:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104337:	8d 50 6c             	lea    0x6c(%eax),%edx
8010433a:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010433d:	83 c0 6c             	add    $0x6c,%eax
80104340:	83 ec 04             	sub    $0x4,%esp
80104343:	6a 10                	push   $0x10
80104345:	52                   	push   %edx
80104346:	50                   	push   %eax
80104347:	e8 7c 0f 00 00       	call   801052c8 <safestrcpy>
8010434c:	83 c4 10             	add    $0x10,%esp

  pid = np->pid;
8010434f:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104352:	8b 40 10             	mov    0x10(%eax),%eax
80104355:	89 45 d8             	mov    %eax,-0x28(%ebp)

  acquire(&ptable.lock);
80104358:	83 ec 0c             	sub    $0xc,%esp
8010435b:	68 40 72 11 80       	push   $0x80117240
80104360:	e8 ea 0a 00 00       	call   80104e4f <acquire>
80104365:	83 c4 10             	add    $0x10,%esp

  np->state = RUNNABLE;
80104368:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010436b:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)

  release(&ptable.lock);
80104372:	83 ec 0c             	sub    $0xc,%esp
80104375:	68 40 72 11 80       	push   $0x80117240
8010437a:	e8 3e 0b 00 00       	call   80104ebd <release>
8010437f:	83 c4 10             	add    $0x10,%esp

  return pid;
80104382:	8b 45 d8             	mov    -0x28(%ebp),%eax
}
80104385:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104388:	5b                   	pop    %ebx
80104389:	5e                   	pop    %esi
8010438a:	5f                   	pop    %edi
8010438b:	5d                   	pop    %ebp
8010438c:	c3                   	ret

8010438d <exit>:
// Exit the current process.  Does not return.
// An exited process remains in the zombie state
// until its parent calls wait() to find out it exited.
void
exit(void)
{
8010438d:	55                   	push   %ebp
8010438e:	89 e5                	mov    %esp,%ebp
80104390:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
80104393:	e8 7a fb ff ff       	call   80103f12 <myproc>
80104398:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct proc *p;
  int fd;

  if(curproc == initproc)
8010439b:	a1 74 94 11 80       	mov    0x80119474,%eax
801043a0:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801043a3:	75 0d                	jne    801043b2 <exit+0x25>
    panic("init exiting");
801043a5:	83 ec 0c             	sub    $0xc,%esp
801043a8:	68 16 aa 10 80       	push   $0x8010aa16
801043ad:	e8 f7 c1 ff ff       	call   801005a9 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
801043b2:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801043b9:	eb 3f                	jmp    801043fa <exit+0x6d>
    if(curproc->ofile[fd]){
801043bb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043be:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043c1:	83 c2 08             	add    $0x8,%edx
801043c4:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801043c8:	85 c0                	test   %eax,%eax
801043ca:	74 2a                	je     801043f6 <exit+0x69>
      fileclose(curproc->ofile[fd]);
801043cc:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043cf:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043d2:	83 c2 08             	add    $0x8,%edx
801043d5:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801043d9:	83 ec 0c             	sub    $0xc,%esp
801043dc:	50                   	push   %eax
801043dd:	e8 c3 cc ff ff       	call   801010a5 <fileclose>
801043e2:	83 c4 10             	add    $0x10,%esp
      curproc->ofile[fd] = 0;
801043e5:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043e8:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043eb:	83 c2 08             	add    $0x8,%edx
801043ee:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
801043f5:	00 
  for(fd = 0; fd < NOFILE; fd++){
801043f6:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
801043fa:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
801043fe:	7e bb                	jle    801043bb <exit+0x2e>
    }
  }

  begin_op();
80104400:	e8 1b f1 ff ff       	call   80103520 <begin_op>
  iput(curproc->cwd);
80104405:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104408:	8b 40 68             	mov    0x68(%eax),%eax
8010440b:	83 ec 0c             	sub    $0xc,%esp
8010440e:	50                   	push   %eax
8010440f:	e8 3f d7 ff ff       	call   80101b53 <iput>
80104414:	83 c4 10             	add    $0x10,%esp
  end_op();
80104417:	e8 90 f1 ff ff       	call   801035ac <end_op>
  curproc->cwd = 0;
8010441c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010441f:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
80104426:	83 ec 0c             	sub    $0xc,%esp
80104429:	68 40 72 11 80       	push   $0x80117240
8010442e:	e8 1c 0a 00 00       	call   80104e4f <acquire>
80104433:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(curproc->parent);
80104436:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104439:	8b 40 14             	mov    0x14(%eax),%eax
8010443c:	83 ec 0c             	sub    $0xc,%esp
8010443f:	50                   	push   %eax
80104440:	e8 8d 06 00 00       	call   80104ad2 <wakeup1>
80104445:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104448:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
8010444f:	eb 3a                	jmp    8010448b <exit+0xfe>
    if(p->parent == curproc){
80104451:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104454:	8b 40 14             	mov    0x14(%eax),%eax
80104457:	39 45 ec             	cmp    %eax,-0x14(%ebp)
8010445a:	75 28                	jne    80104484 <exit+0xf7>
      p->parent = initproc;
8010445c:	8b 15 74 94 11 80    	mov    0x80119474,%edx
80104462:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104465:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
80104468:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010446b:	8b 40 0c             	mov    0xc(%eax),%eax
8010446e:	83 f8 05             	cmp    $0x5,%eax
80104471:	75 11                	jne    80104484 <exit+0xf7>
        wakeup1(initproc);
80104473:	a1 74 94 11 80       	mov    0x80119474,%eax
80104478:	83 ec 0c             	sub    $0xc,%esp
8010447b:	50                   	push   %eax
8010447c:	e8 51 06 00 00       	call   80104ad2 <wakeup1>
80104481:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104484:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
8010448b:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
80104492:	72 bd                	jb     80104451 <exit+0xc4>
    }
  }

  // Jump into the scheduler, never to return.
  curproc->state = ZOMBIE;
80104494:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104497:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
8010449e:	e8 4f 04 00 00       	call   801048f2 <sched>
  panic("zombie exit");
801044a3:	83 ec 0c             	sub    $0xc,%esp
801044a6:	68 23 aa 10 80       	push   $0x8010aa23
801044ab:	e8 f9 c0 ff ff       	call   801005a9 <panic>

801044b0 <wait>:

// Wait for a child process to exit and return its pid.
// Return -1 if this process has no children.
int
wait(void)
{
801044b0:	55                   	push   %ebp
801044b1:	89 e5                	mov    %esp,%ebp
801044b3:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;
  struct proc *curproc = myproc();
801044b6:	e8 57 fa ff ff       	call   80103f12 <myproc>
801044bb:	89 45 ec             	mov    %eax,-0x14(%ebp)
  
  acquire(&ptable.lock);
801044be:	83 ec 0c             	sub    $0xc,%esp
801044c1:	68 40 72 11 80       	push   $0x80117240
801044c6:	e8 84 09 00 00       	call   80104e4f <acquire>
801044cb:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for exited children.
    havekids = 0;
801044ce:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801044d5:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
801044dc:	e9 a4 00 00 00       	jmp    80104585 <wait+0xd5>
      if(p->parent != curproc)
801044e1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044e4:	8b 40 14             	mov    0x14(%eax),%eax
801044e7:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801044ea:	0f 85 8d 00 00 00    	jne    8010457d <wait+0xcd>
        continue;
      havekids = 1;
801044f0:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
801044f7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044fa:	8b 40 0c             	mov    0xc(%eax),%eax
801044fd:	83 f8 05             	cmp    $0x5,%eax
80104500:	75 7c                	jne    8010457e <wait+0xce>
        // Found one.
        pid = p->pid;
80104502:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104505:	8b 40 10             	mov    0x10(%eax),%eax
80104508:	89 45 e8             	mov    %eax,-0x18(%ebp)
        kfree(p->kstack);
8010450b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010450e:	8b 40 08             	mov    0x8(%eax),%eax
80104511:	83 ec 0c             	sub    $0xc,%esp
80104514:	50                   	push   %eax
80104515:	e8 d6 e6 ff ff       	call   80102bf0 <kfree>
8010451a:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
8010451d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104520:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        freevm(p->pgdir);
80104527:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010452a:	8b 40 04             	mov    0x4(%eax),%eax
8010452d:	83 ec 0c             	sub    $0xc,%esp
80104530:	50                   	push   %eax
80104531:	e8 34 3b 00 00       	call   8010806a <freevm>
80104536:	83 c4 10             	add    $0x10,%esp
        p->pid = 0;
80104539:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010453c:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
80104543:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104546:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
8010454d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104550:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
80104554:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104557:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        p->state = UNUSED;
8010455e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104561:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        release(&ptable.lock);
80104568:	83 ec 0c             	sub    $0xc,%esp
8010456b:	68 40 72 11 80       	push   $0x80117240
80104570:	e8 48 09 00 00       	call   80104ebd <release>
80104575:	83 c4 10             	add    $0x10,%esp
        return pid;
80104578:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010457b:	eb 54                	jmp    801045d1 <wait+0x121>
        continue;
8010457d:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
8010457e:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
80104585:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
8010458c:	0f 82 4f ff ff ff    	jb     801044e1 <wait+0x31>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || curproc->killed){
80104592:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80104596:	74 0a                	je     801045a2 <wait+0xf2>
80104598:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010459b:	8b 40 24             	mov    0x24(%eax),%eax
8010459e:	85 c0                	test   %eax,%eax
801045a0:	74 17                	je     801045b9 <wait+0x109>
      release(&ptable.lock);
801045a2:	83 ec 0c             	sub    $0xc,%esp
801045a5:	68 40 72 11 80       	push   $0x80117240
801045aa:	e8 0e 09 00 00       	call   80104ebd <release>
801045af:	83 c4 10             	add    $0x10,%esp
      return -1;
801045b2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801045b7:	eb 18                	jmp    801045d1 <wait+0x121>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(curproc, &ptable.lock);  //DOC: wait-sleep
801045b9:	83 ec 08             	sub    $0x8,%esp
801045bc:	68 40 72 11 80       	push   $0x80117240
801045c1:	ff 75 ec             	push   -0x14(%ebp)
801045c4:	e8 62 04 00 00       	call   80104a2b <sleep>
801045c9:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
801045cc:	e9 fd fe ff ff       	jmp    801044ce <wait+0x1e>
  }
}
801045d1:	c9                   	leave
801045d2:	c3                   	ret

801045d3 <exit2>:
// Lab 1: 새롭게 추가된 exit2 와 wait2
// ==========================================

void
exit2(int status)
{
801045d3:	55                   	push   %ebp
801045d4:	89 e5                	mov    %esp,%ebp
801045d6:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
801045d9:	e8 34 f9 ff ff       	call   80103f12 <myproc>
801045de:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct proc *p;
  int fd;

  // 자식의 상태값을 내 PCB에 저장
  curproc->xstate = status;
801045e1:	8b 45 ec             	mov    -0x14(%ebp),%eax
801045e4:	8b 55 08             	mov    0x8(%ebp),%edx
801045e7:	89 50 7c             	mov    %edx,0x7c(%eax)

  if(curproc == initproc)
801045ea:	a1 74 94 11 80       	mov    0x80119474,%eax
801045ef:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801045f2:	75 0d                	jne    80104601 <exit2+0x2e>
    panic("init exiting");
801045f4:	83 ec 0c             	sub    $0xc,%esp
801045f7:	68 16 aa 10 80       	push   $0x8010aa16
801045fc:	e8 a8 bf ff ff       	call   801005a9 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
80104601:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80104608:	eb 3f                	jmp    80104649 <exit2+0x76>
    if(curproc->ofile[fd]){
8010460a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010460d:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104610:	83 c2 08             	add    $0x8,%edx
80104613:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104617:	85 c0                	test   %eax,%eax
80104619:	74 2a                	je     80104645 <exit2+0x72>
      fileclose(curproc->ofile[fd]);
8010461b:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010461e:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104621:	83 c2 08             	add    $0x8,%edx
80104624:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104628:	83 ec 0c             	sub    $0xc,%esp
8010462b:	50                   	push   %eax
8010462c:	e8 74 ca ff ff       	call   801010a5 <fileclose>
80104631:	83 c4 10             	add    $0x10,%esp
      curproc->ofile[fd] = 0;
80104634:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104637:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010463a:	83 c2 08             	add    $0x8,%edx
8010463d:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80104644:	00 
  for(fd = 0; fd < NOFILE; fd++){
80104645:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80104649:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
8010464d:	7e bb                	jle    8010460a <exit2+0x37>
    }
  }

  begin_op();
8010464f:	e8 cc ee ff ff       	call   80103520 <begin_op>
  iput(curproc->cwd);
80104654:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104657:	8b 40 68             	mov    0x68(%eax),%eax
8010465a:	83 ec 0c             	sub    $0xc,%esp
8010465d:	50                   	push   %eax
8010465e:	e8 f0 d4 ff ff       	call   80101b53 <iput>
80104663:	83 c4 10             	add    $0x10,%esp
  end_op();
80104666:	e8 41 ef ff ff       	call   801035ac <end_op>
  curproc->cwd = 0;
8010466b:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010466e:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
80104675:	83 ec 0c             	sub    $0xc,%esp
80104678:	68 40 72 11 80       	push   $0x80117240
8010467d:	e8 cd 07 00 00       	call   80104e4f <acquire>
80104682:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(curproc->parent);
80104685:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104688:	8b 40 14             	mov    0x14(%eax),%eax
8010468b:	83 ec 0c             	sub    $0xc,%esp
8010468e:	50                   	push   %eax
8010468f:	e8 3e 04 00 00       	call   80104ad2 <wakeup1>
80104694:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104697:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
8010469e:	eb 3a                	jmp    801046da <exit2+0x107>
    if(p->parent == curproc){
801046a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046a3:	8b 40 14             	mov    0x14(%eax),%eax
801046a6:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801046a9:	75 28                	jne    801046d3 <exit2+0x100>
      p->parent = initproc;
801046ab:	8b 15 74 94 11 80    	mov    0x80119474,%edx
801046b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046b4:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
801046b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046ba:	8b 40 0c             	mov    0xc(%eax),%eax
801046bd:	83 f8 05             	cmp    $0x5,%eax
801046c0:	75 11                	jne    801046d3 <exit2+0x100>
        wakeup1(initproc);
801046c2:	a1 74 94 11 80       	mov    0x80119474,%eax
801046c7:	83 ec 0c             	sub    $0xc,%esp
801046ca:	50                   	push   %eax
801046cb:	e8 02 04 00 00       	call   80104ad2 <wakeup1>
801046d0:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801046d3:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
801046da:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801046e1:	72 bd                	jb     801046a0 <exit2+0xcd>
    }
  }

  // Jump into the scheduler, never to return.
  curproc->state = ZOMBIE;
801046e3:	8b 45 ec             	mov    -0x14(%ebp),%eax
801046e6:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
801046ed:	e8 00 02 00 00       	call   801048f2 <sched>
  panic("zombie exit");
801046f2:	83 ec 0c             	sub    $0xc,%esp
801046f5:	68 23 aa 10 80       	push   $0x8010aa23
801046fa:	e8 aa be ff ff       	call   801005a9 <panic>

801046ff <wait2>:
}

int
wait2(int *status)
{
801046ff:	55                   	push   %ebp
80104700:	89 e5                	mov    %esp,%ebp
80104702:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;
  struct proc *curproc = myproc();
80104705:	e8 08 f8 ff ff       	call   80103f12 <myproc>
8010470a:	89 45 ec             	mov    %eax,-0x14(%ebp)

  acquire(&ptable.lock);
8010470d:	83 ec 0c             	sub    $0xc,%esp
80104710:	68 40 72 11 80       	push   $0x80117240
80104715:	e8 35 07 00 00       	call   80104e4f <acquire>
8010471a:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for exited children.
    havekids = 0;
8010471d:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104724:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
8010472b:	e9 b9 00 00 00       	jmp    801047e9 <wait2+0xea>
      if(p->parent != curproc)
80104730:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104733:	8b 40 14             	mov    0x14(%eax),%eax
80104736:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80104739:	0f 85 a2 00 00 00    	jne    801047e1 <wait2+0xe2>
        continue;
      havekids = 1;
8010473f:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
80104746:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104749:	8b 40 0c             	mov    0xc(%eax),%eax
8010474c:	83 f8 05             	cmp    $0x5,%eax
8010474f:	0f 85 8d 00 00 00    	jne    801047e2 <wait2+0xe3>
        // Found one.
        pid = p->pid;
80104755:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104758:	8b 40 10             	mov    0x10(%eax),%eax
8010475b:	89 45 e8             	mov    %eax,-0x18(%ebp)
        kfree(p->kstack);
8010475e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104761:	8b 40 08             	mov    0x8(%eax),%eax
80104764:	83 ec 0c             	sub    $0xc,%esp
80104767:	50                   	push   %eax
80104768:	e8 83 e4 ff ff       	call   80102bf0 <kfree>
8010476d:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
80104770:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104773:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        
        // 자식의 상태값을 부모가 준 포인터 주소에 복사!
        if(status != 0){
8010477a:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
8010477e:	74 0b                	je     8010478b <wait2+0x8c>
          *status = p->xstate; 
80104780:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104783:	8b 50 7c             	mov    0x7c(%eax),%edx
80104786:	8b 45 08             	mov    0x8(%ebp),%eax
80104789:	89 10                	mov    %edx,(%eax)
        }

        freevm(p->pgdir);
8010478b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010478e:	8b 40 04             	mov    0x4(%eax),%eax
80104791:	83 ec 0c             	sub    $0xc,%esp
80104794:	50                   	push   %eax
80104795:	e8 d0 38 00 00       	call   8010806a <freevm>
8010479a:	83 c4 10             	add    $0x10,%esp
        p->pid = 0;
8010479d:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047a0:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
801047a7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047aa:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
801047b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047b4:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
801047b8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047bb:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        p->state = UNUSED;
801047c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047c5:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        release(&ptable.lock);
801047cc:	83 ec 0c             	sub    $0xc,%esp
801047cf:	68 40 72 11 80       	push   $0x80117240
801047d4:	e8 e4 06 00 00       	call   80104ebd <release>
801047d9:	83 c4 10             	add    $0x10,%esp
        return pid;
801047dc:	8b 45 e8             	mov    -0x18(%ebp),%eax
801047df:	eb 54                	jmp    80104835 <wait2+0x136>
        continue;
801047e1:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801047e2:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
801047e9:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801047f0:	0f 82 3a ff ff ff    	jb     80104730 <wait2+0x31>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || curproc->killed){
801047f6:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801047fa:	74 0a                	je     80104806 <wait2+0x107>
801047fc:	8b 45 ec             	mov    -0x14(%ebp),%eax
801047ff:	8b 40 24             	mov    0x24(%eax),%eax
80104802:	85 c0                	test   %eax,%eax
80104804:	74 17                	je     8010481d <wait2+0x11e>
      release(&ptable.lock);
80104806:	83 ec 0c             	sub    $0xc,%esp
80104809:	68 40 72 11 80       	push   $0x80117240
8010480e:	e8 aa 06 00 00       	call   80104ebd <release>
80104813:	83 c4 10             	add    $0x10,%esp
      return -1;
80104816:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010481b:	eb 18                	jmp    80104835 <wait2+0x136>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(curproc, &ptable.lock);  //DOC: wait-sleep
8010481d:	83 ec 08             	sub    $0x8,%esp
80104820:	68 40 72 11 80       	push   $0x80117240
80104825:	ff 75 ec             	push   -0x14(%ebp)
80104828:	e8 fe 01 00 00       	call   80104a2b <sleep>
8010482d:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
80104830:	e9 e8 fe ff ff       	jmp    8010471d <wait2+0x1e>
  }
}
80104835:	c9                   	leave
80104836:	c3                   	ret

80104837 <scheduler>:
//  - swtch to start running that process
//  - eventually that process transfers control
//      via swtch back to the scheduler.
void
scheduler(void)
{
80104837:	55                   	push   %ebp
80104838:	89 e5                	mov    %esp,%ebp
8010483a:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  struct cpu *c = mycpu();
8010483d:	e8 58 f6 ff ff       	call   80103e9a <mycpu>
80104842:	89 45 f0             	mov    %eax,-0x10(%ebp)
  c->proc = 0;
80104845:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104848:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
8010484f:	00 00 00 
  
  for(;;){
    // Enable interrupts on this processor.
    sti();
80104852:	e8 03 f6 ff ff       	call   80103e5a <sti>

    // Loop over process table looking for process to run.
    acquire(&ptable.lock);
80104857:	83 ec 0c             	sub    $0xc,%esp
8010485a:	68 40 72 11 80       	push   $0x80117240
8010485f:	e8 eb 05 00 00       	call   80104e4f <acquire>
80104864:	83 c4 10             	add    $0x10,%esp
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104867:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
8010486e:	eb 64                	jmp    801048d4 <scheduler+0x9d>
      if(p->state != RUNNABLE)
80104870:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104873:	8b 40 0c             	mov    0xc(%eax),%eax
80104876:	83 f8 03             	cmp    $0x3,%eax
80104879:	75 51                	jne    801048cc <scheduler+0x95>
        continue;

      // Switch to chosen process.  It is the process's job
      // to release ptable.lock and then reacquire it
      // before jumping back to us.
      c->proc = p;
8010487b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010487e:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104881:	89 90 ac 00 00 00    	mov    %edx,0xac(%eax)
      switchuvm(p);
80104887:	83 ec 0c             	sub    $0xc,%esp
8010488a:	ff 75 f4             	push   -0xc(%ebp)
8010488d:	e8 33 33 00 00       	call   80107bc5 <switchuvm>
80104892:	83 c4 10             	add    $0x10,%esp
      p->state = RUNNING;
80104895:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104898:	c7 40 0c 04 00 00 00 	movl   $0x4,0xc(%eax)

      swtch(&(c->scheduler), p->context);
8010489f:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048a2:	8b 40 1c             	mov    0x1c(%eax),%eax
801048a5:	8b 55 f0             	mov    -0x10(%ebp),%edx
801048a8:	83 c2 04             	add    $0x4,%edx
801048ab:	83 ec 08             	sub    $0x8,%esp
801048ae:	50                   	push   %eax
801048af:	52                   	push   %edx
801048b0:	e8 85 0a 00 00       	call   8010533a <swtch>
801048b5:	83 c4 10             	add    $0x10,%esp
      switchkvm();
801048b8:	e8 ef 32 00 00       	call   80107bac <switchkvm>

      // Process is done running for now.
      // It should have changed its p->state before coming back.
      c->proc = 0;
801048bd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801048c0:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
801048c7:	00 00 00 
801048ca:	eb 01                	jmp    801048cd <scheduler+0x96>
        continue;
801048cc:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801048cd:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
801048d4:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801048db:	72 93                	jb     80104870 <scheduler+0x39>
    }
    release(&ptable.lock);
801048dd:	83 ec 0c             	sub    $0xc,%esp
801048e0:	68 40 72 11 80       	push   $0x80117240
801048e5:	e8 d3 05 00 00       	call   80104ebd <release>
801048ea:	83 c4 10             	add    $0x10,%esp
    sti();
801048ed:	e9 60 ff ff ff       	jmp    80104852 <scheduler+0x1b>

801048f2 <sched>:
// be proc->intena and proc->ncli, but that would
// break in the few places where a lock is held but
// there's no process.
void
sched(void)
{
801048f2:	55                   	push   %ebp
801048f3:	89 e5                	mov    %esp,%ebp
801048f5:	83 ec 18             	sub    $0x18,%esp
  int intena;
  struct proc *p = myproc();
801048f8:	e8 15 f6 ff ff       	call   80103f12 <myproc>
801048fd:	89 45 f4             	mov    %eax,-0xc(%ebp)

  if(!holding(&ptable.lock))
80104900:	83 ec 0c             	sub    $0xc,%esp
80104903:	68 40 72 11 80       	push   $0x80117240
80104908:	e8 7d 06 00 00       	call   80104f8a <holding>
8010490d:	83 c4 10             	add    $0x10,%esp
80104910:	85 c0                	test   %eax,%eax
80104912:	75 0d                	jne    80104921 <sched+0x2f>
    panic("sched ptable.lock");
80104914:	83 ec 0c             	sub    $0xc,%esp
80104917:	68 2f aa 10 80       	push   $0x8010aa2f
8010491c:	e8 88 bc ff ff       	call   801005a9 <panic>
  if(mycpu()->ncli != 1)
80104921:	e8 74 f5 ff ff       	call   80103e9a <mycpu>
80104926:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
8010492c:	83 f8 01             	cmp    $0x1,%eax
8010492f:	74 0d                	je     8010493e <sched+0x4c>
    panic("sched locks");
80104931:	83 ec 0c             	sub    $0xc,%esp
80104934:	68 41 aa 10 80       	push   $0x8010aa41
80104939:	e8 6b bc ff ff       	call   801005a9 <panic>
  if(p->state == RUNNING)
8010493e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104941:	8b 40 0c             	mov    0xc(%eax),%eax
80104944:	83 f8 04             	cmp    $0x4,%eax
80104947:	75 0d                	jne    80104956 <sched+0x64>
    panic("sched running");
80104949:	83 ec 0c             	sub    $0xc,%esp
8010494c:	68 4d aa 10 80       	push   $0x8010aa4d
80104951:	e8 53 bc ff ff       	call   801005a9 <panic>
  if(readeflags()&FL_IF)
80104956:	e8 ef f4 ff ff       	call   80103e4a <readeflags>
8010495b:	25 00 02 00 00       	and    $0x200,%eax
80104960:	85 c0                	test   %eax,%eax
80104962:	74 0d                	je     80104971 <sched+0x7f>
    panic("sched interruptible");
80104964:	83 ec 0c             	sub    $0xc,%esp
80104967:	68 5b aa 10 80       	push   $0x8010aa5b
8010496c:	e8 38 bc ff ff       	call   801005a9 <panic>
  intena = mycpu()->intena;
80104971:	e8 24 f5 ff ff       	call   80103e9a <mycpu>
80104976:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
8010497c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  swtch(&p->context, mycpu()->scheduler);
8010497f:	e8 16 f5 ff ff       	call   80103e9a <mycpu>
80104984:	8b 40 04             	mov    0x4(%eax),%eax
80104987:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010498a:	83 c2 1c             	add    $0x1c,%edx
8010498d:	83 ec 08             	sub    $0x8,%esp
80104990:	50                   	push   %eax
80104991:	52                   	push   %edx
80104992:	e8 a3 09 00 00       	call   8010533a <swtch>
80104997:	83 c4 10             	add    $0x10,%esp
  mycpu()->intena = intena;
8010499a:	e8 fb f4 ff ff       	call   80103e9a <mycpu>
8010499f:	8b 55 f0             	mov    -0x10(%ebp),%edx
801049a2:	89 90 a8 00 00 00    	mov    %edx,0xa8(%eax)
}
801049a8:	90                   	nop
801049a9:	c9                   	leave
801049aa:	c3                   	ret

801049ab <yield>:

// Give up the CPU for one scheduling round.
void
yield(void)
{
801049ab:	55                   	push   %ebp
801049ac:	89 e5                	mov    %esp,%ebp
801049ae:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);  //DOC: yieldlock
801049b1:	83 ec 0c             	sub    $0xc,%esp
801049b4:	68 40 72 11 80       	push   $0x80117240
801049b9:	e8 91 04 00 00       	call   80104e4f <acquire>
801049be:	83 c4 10             	add    $0x10,%esp
  myproc()->state = RUNNABLE;
801049c1:	e8 4c f5 ff ff       	call   80103f12 <myproc>
801049c6:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  sched();
801049cd:	e8 20 ff ff ff       	call   801048f2 <sched>
  release(&ptable.lock);
801049d2:	83 ec 0c             	sub    $0xc,%esp
801049d5:	68 40 72 11 80       	push   $0x80117240
801049da:	e8 de 04 00 00       	call   80104ebd <release>
801049df:	83 c4 10             	add    $0x10,%esp
}
801049e2:	90                   	nop
801049e3:	c9                   	leave
801049e4:	c3                   	ret

801049e5 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch here.  "Return" to user space.
void
forkret(void)
{
801049e5:	55                   	push   %ebp
801049e6:	89 e5                	mov    %esp,%ebp
801049e8:	83 ec 08             	sub    $0x8,%esp
  static int first = 1;
  // Still holding ptable.lock from scheduler.
  release(&ptable.lock);
801049eb:	83 ec 0c             	sub    $0xc,%esp
801049ee:	68 40 72 11 80       	push   $0x80117240
801049f3:	e8 c5 04 00 00       	call   80104ebd <release>
801049f8:	83 c4 10             	add    $0x10,%esp

  if (first) {
801049fb:	a1 04 f0 10 80       	mov    0x8010f004,%eax
80104a00:	85 c0                	test   %eax,%eax
80104a02:	74 24                	je     80104a28 <forkret+0x43>
    // Some initialization functions must be run in the context
    // of a regular process (e.g., they call sleep), and thus cannot
    // be run from main().
    first = 0;
80104a04:	c7 05 04 f0 10 80 00 	movl   $0x0,0x8010f004
80104a0b:	00 00 00 
    iinit(ROOTDEV);
80104a0e:	83 ec 0c             	sub    $0xc,%esp
80104a11:	6a 01                	push   $0x1
80104a13:	e8 69 cc ff ff       	call   80101681 <iinit>
80104a18:	83 c4 10             	add    $0x10,%esp
    initlog(ROOTDEV);
80104a1b:	83 ec 0c             	sub    $0xc,%esp
80104a1e:	6a 01                	push   $0x1
80104a20:	e8 dc e8 ff ff       	call   80103301 <initlog>
80104a25:	83 c4 10             	add    $0x10,%esp
  }

  // Return to "caller", actually trapret (see allocproc).
}
80104a28:	90                   	nop
80104a29:	c9                   	leave
80104a2a:	c3                   	ret

80104a2b <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
80104a2b:	55                   	push   %ebp
80104a2c:	89 e5                	mov    %esp,%ebp
80104a2e:	83 ec 18             	sub    $0x18,%esp
  struct proc *p = myproc();
80104a31:	e8 dc f4 ff ff       	call   80103f12 <myproc>
80104a36:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  if(p == 0)
80104a39:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80104a3d:	75 0d                	jne    80104a4c <sleep+0x21>
    panic("sleep");
80104a3f:	83 ec 0c             	sub    $0xc,%esp
80104a42:	68 6f aa 10 80       	push   $0x8010aa6f
80104a47:	e8 5d bb ff ff       	call   801005a9 <panic>

  if(lk == 0)
80104a4c:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80104a50:	75 0d                	jne    80104a5f <sleep+0x34>
    panic("sleep without lk");
80104a52:	83 ec 0c             	sub    $0xc,%esp
80104a55:	68 75 aa 10 80       	push   $0x8010aa75
80104a5a:	e8 4a bb ff ff       	call   801005a9 <panic>
  // change p->state and then call sched.
  // Once we hold ptable.lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup runs with ptable.lock locked),
  // so it's okay to release lk.
  if(lk != &ptable.lock){  //DOC: sleeplock0
80104a5f:	81 7d 0c 40 72 11 80 	cmpl   $0x80117240,0xc(%ebp)
80104a66:	74 1e                	je     80104a86 <sleep+0x5b>
    acquire(&ptable.lock);  //DOC: sleeplock1
80104a68:	83 ec 0c             	sub    $0xc,%esp
80104a6b:	68 40 72 11 80       	push   $0x80117240
80104a70:	e8 da 03 00 00       	call   80104e4f <acquire>
80104a75:	83 c4 10             	add    $0x10,%esp
    release(lk);
80104a78:	83 ec 0c             	sub    $0xc,%esp
80104a7b:	ff 75 0c             	push   0xc(%ebp)
80104a7e:	e8 3a 04 00 00       	call   80104ebd <release>
80104a83:	83 c4 10             	add    $0x10,%esp
  }
  // Go to sleep.
  p->chan = chan;
80104a86:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104a89:	8b 55 08             	mov    0x8(%ebp),%edx
80104a8c:	89 50 20             	mov    %edx,0x20(%eax)
  p->state = SLEEPING;
80104a8f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104a92:	c7 40 0c 02 00 00 00 	movl   $0x2,0xc(%eax)

  sched();
80104a99:	e8 54 fe ff ff       	call   801048f2 <sched>

  // Tidy up.
  p->chan = 0;
80104a9e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104aa1:	c7 40 20 00 00 00 00 	movl   $0x0,0x20(%eax)

  // Reacquire original lock.
  if(lk != &ptable.lock){  //DOC: sleeplock2
80104aa8:	81 7d 0c 40 72 11 80 	cmpl   $0x80117240,0xc(%ebp)
80104aaf:	74 1e                	je     80104acf <sleep+0xa4>
    release(&ptable.lock);
80104ab1:	83 ec 0c             	sub    $0xc,%esp
80104ab4:	68 40 72 11 80       	push   $0x80117240
80104ab9:	e8 ff 03 00 00       	call   80104ebd <release>
80104abe:	83 c4 10             	add    $0x10,%esp
    acquire(lk);
80104ac1:	83 ec 0c             	sub    $0xc,%esp
80104ac4:	ff 75 0c             	push   0xc(%ebp)
80104ac7:	e8 83 03 00 00       	call   80104e4f <acquire>
80104acc:	83 c4 10             	add    $0x10,%esp
  }
}
80104acf:	90                   	nop
80104ad0:	c9                   	leave
80104ad1:	c3                   	ret

80104ad2 <wakeup1>:
//PAGEBREAK!
// Wake up all processes sleeping on chan.
// The ptable lock must be held.
static void
wakeup1(void *chan)
{
80104ad2:	55                   	push   %ebp
80104ad3:	89 e5                	mov    %esp,%ebp
80104ad5:	83 ec 10             	sub    $0x10,%esp
  struct proc *p;

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104ad8:	c7 45 fc 74 72 11 80 	movl   $0x80117274,-0x4(%ebp)
80104adf:	eb 27                	jmp    80104b08 <wakeup1+0x36>
    if(p->state == SLEEPING && p->chan == chan)
80104ae1:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104ae4:	8b 40 0c             	mov    0xc(%eax),%eax
80104ae7:	83 f8 02             	cmp    $0x2,%eax
80104aea:	75 15                	jne    80104b01 <wakeup1+0x2f>
80104aec:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104aef:	8b 40 20             	mov    0x20(%eax),%eax
80104af2:	39 45 08             	cmp    %eax,0x8(%ebp)
80104af5:	75 0a                	jne    80104b01 <wakeup1+0x2f>
      p->state = RUNNABLE;
80104af7:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104afa:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104b01:	81 45 fc 88 00 00 00 	addl   $0x88,-0x4(%ebp)
80104b08:	81 7d fc 74 94 11 80 	cmpl   $0x80119474,-0x4(%ebp)
80104b0f:	72 d0                	jb     80104ae1 <wakeup1+0xf>
}
80104b11:	90                   	nop
80104b12:	90                   	nop
80104b13:	c9                   	leave
80104b14:	c3                   	ret

80104b15 <wakeup>:

// Wake up all processes sleeping on chan.
void
wakeup(void *chan)
{
80104b15:	55                   	push   %ebp
80104b16:	89 e5                	mov    %esp,%ebp
80104b18:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);
80104b1b:	83 ec 0c             	sub    $0xc,%esp
80104b1e:	68 40 72 11 80       	push   $0x80117240
80104b23:	e8 27 03 00 00       	call   80104e4f <acquire>
80104b28:	83 c4 10             	add    $0x10,%esp
  wakeup1(chan);
80104b2b:	83 ec 0c             	sub    $0xc,%esp
80104b2e:	ff 75 08             	push   0x8(%ebp)
80104b31:	e8 9c ff ff ff       	call   80104ad2 <wakeup1>
80104b36:	83 c4 10             	add    $0x10,%esp
  release(&ptable.lock);
80104b39:	83 ec 0c             	sub    $0xc,%esp
80104b3c:	68 40 72 11 80       	push   $0x80117240
80104b41:	e8 77 03 00 00       	call   80104ebd <release>
80104b46:	83 c4 10             	add    $0x10,%esp
}
80104b49:	90                   	nop
80104b4a:	c9                   	leave
80104b4b:	c3                   	ret

80104b4c <kill>:
// Kill the process with the given pid.
// Process won't exit until it returns
// to user space (see trap in trap.c).
int
kill(int pid)
{
80104b4c:	55                   	push   %ebp
80104b4d:	89 e5                	mov    %esp,%ebp
80104b4f:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;

  acquire(&ptable.lock);
80104b52:	83 ec 0c             	sub    $0xc,%esp
80104b55:	68 40 72 11 80       	push   $0x80117240
80104b5a:	e8 f0 02 00 00       	call   80104e4f <acquire>
80104b5f:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104b62:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80104b69:	eb 48                	jmp    80104bb3 <kill+0x67>
    if(p->pid == pid){
80104b6b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b6e:	8b 40 10             	mov    0x10(%eax),%eax
80104b71:	39 45 08             	cmp    %eax,0x8(%ebp)
80104b74:	75 36                	jne    80104bac <kill+0x60>
      p->killed = 1;
80104b76:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b79:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
      // Wake process from sleep if necessary.
      if(p->state == SLEEPING)
80104b80:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b83:	8b 40 0c             	mov    0xc(%eax),%eax
80104b86:	83 f8 02             	cmp    $0x2,%eax
80104b89:	75 0a                	jne    80104b95 <kill+0x49>
        p->state = RUNNABLE;
80104b8b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b8e:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
      release(&ptable.lock);
80104b95:	83 ec 0c             	sub    $0xc,%esp
80104b98:	68 40 72 11 80       	push   $0x80117240
80104b9d:	e8 1b 03 00 00       	call   80104ebd <release>
80104ba2:	83 c4 10             	add    $0x10,%esp
      return 0;
80104ba5:	b8 00 00 00 00       	mov    $0x0,%eax
80104baa:	eb 25                	jmp    80104bd1 <kill+0x85>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104bac:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
80104bb3:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
80104bba:	72 af                	jb     80104b6b <kill+0x1f>
    }
  }
  release(&ptable.lock);
80104bbc:	83 ec 0c             	sub    $0xc,%esp
80104bbf:	68 40 72 11 80       	push   $0x80117240
80104bc4:	e8 f4 02 00 00       	call   80104ebd <release>
80104bc9:	83 c4 10             	add    $0x10,%esp
  return -1;
80104bcc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80104bd1:	c9                   	leave
80104bd2:	c3                   	ret

80104bd3 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
80104bd3:	55                   	push   %ebp
80104bd4:	89 e5                	mov    %esp,%ebp
80104bd6:	83 ec 48             	sub    $0x48,%esp
  int i;
  struct proc *p;
  char *state;
  uint pc[10];

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104bd9:	c7 45 f0 74 72 11 80 	movl   $0x80117274,-0x10(%ebp)
80104be0:	e9 da 00 00 00       	jmp    80104cbf <procdump+0xec>
    if(p->state == UNUSED)
80104be5:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104be8:	8b 40 0c             	mov    0xc(%eax),%eax
80104beb:	85 c0                	test   %eax,%eax
80104bed:	0f 84 c4 00 00 00    	je     80104cb7 <procdump+0xe4>
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
80104bf3:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104bf6:	8b 40 0c             	mov    0xc(%eax),%eax
80104bf9:	83 f8 05             	cmp    $0x5,%eax
80104bfc:	77 23                	ja     80104c21 <procdump+0x4e>
80104bfe:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c01:	8b 40 0c             	mov    0xc(%eax),%eax
80104c04:	8b 04 85 08 f0 10 80 	mov    -0x7fef0ff8(,%eax,4),%eax
80104c0b:	85 c0                	test   %eax,%eax
80104c0d:	74 12                	je     80104c21 <procdump+0x4e>
      state = states[p->state];
80104c0f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c12:	8b 40 0c             	mov    0xc(%eax),%eax
80104c15:	8b 04 85 08 f0 10 80 	mov    -0x7fef0ff8(,%eax,4),%eax
80104c1c:	89 45 ec             	mov    %eax,-0x14(%ebp)
80104c1f:	eb 07                	jmp    80104c28 <procdump+0x55>
    else
      state = "???";
80104c21:	c7 45 ec 86 aa 10 80 	movl   $0x8010aa86,-0x14(%ebp)
    cprintf("%d %s %s", p->pid, state, p->name);
80104c28:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c2b:	8d 50 6c             	lea    0x6c(%eax),%edx
80104c2e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c31:	8b 40 10             	mov    0x10(%eax),%eax
80104c34:	52                   	push   %edx
80104c35:	ff 75 ec             	push   -0x14(%ebp)
80104c38:	50                   	push   %eax
80104c39:	68 8a aa 10 80       	push   $0x8010aa8a
80104c3e:	e8 b1 b7 ff ff       	call   801003f4 <cprintf>
80104c43:	83 c4 10             	add    $0x10,%esp
    if(p->state == SLEEPING){
80104c46:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c49:	8b 40 0c             	mov    0xc(%eax),%eax
80104c4c:	83 f8 02             	cmp    $0x2,%eax
80104c4f:	75 54                	jne    80104ca5 <procdump+0xd2>
      getcallerpcs((uint*)p->context->ebp+2, pc);
80104c51:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c54:	8b 40 1c             	mov    0x1c(%eax),%eax
80104c57:	8b 40 0c             	mov    0xc(%eax),%eax
80104c5a:	83 c0 08             	add    $0x8,%eax
80104c5d:	89 c2                	mov    %eax,%edx
80104c5f:	83 ec 08             	sub    $0x8,%esp
80104c62:	8d 45 c4             	lea    -0x3c(%ebp),%eax
80104c65:	50                   	push   %eax
80104c66:	52                   	push   %edx
80104c67:	e8 a3 02 00 00       	call   80104f0f <getcallerpcs>
80104c6c:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
80104c6f:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80104c76:	eb 1c                	jmp    80104c94 <procdump+0xc1>
        cprintf(" %p", pc[i]);
80104c78:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c7b:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
80104c7f:	83 ec 08             	sub    $0x8,%esp
80104c82:	50                   	push   %eax
80104c83:	68 93 aa 10 80       	push   $0x8010aa93
80104c88:	e8 67 b7 ff ff       	call   801003f4 <cprintf>
80104c8d:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
80104c90:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80104c94:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
80104c98:	7f 0b                	jg     80104ca5 <procdump+0xd2>
80104c9a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c9d:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
80104ca1:	85 c0                	test   %eax,%eax
80104ca3:	75 d3                	jne    80104c78 <procdump+0xa5>
    }
    cprintf("\n");
80104ca5:	83 ec 0c             	sub    $0xc,%esp
80104ca8:	68 97 aa 10 80       	push   $0x8010aa97
80104cad:	e8 42 b7 ff ff       	call   801003f4 <cprintf>
80104cb2:	83 c4 10             	add    $0x10,%esp
80104cb5:	eb 01                	jmp    80104cb8 <procdump+0xe5>
      continue;
80104cb7:	90                   	nop
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104cb8:	81 45 f0 88 00 00 00 	addl   $0x88,-0x10(%ebp)
80104cbf:	81 7d f0 74 94 11 80 	cmpl   $0x80119474,-0x10(%ebp)
80104cc6:	0f 82 19 ff ff ff    	jb     80104be5 <procdump+0x12>
  }
}
80104ccc:	90                   	nop
80104ccd:	90                   	nop
80104cce:	c9                   	leave
80104ccf:	c3                   	ret

80104cd0 <initsleeplock>:
#include "spinlock.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
80104cd0:	55                   	push   %ebp
80104cd1:	89 e5                	mov    %esp,%ebp
80104cd3:	83 ec 08             	sub    $0x8,%esp
  initlock(&lk->lk, "sleep lock");
80104cd6:	8b 45 08             	mov    0x8(%ebp),%eax
80104cd9:	83 c0 04             	add    $0x4,%eax
80104cdc:	83 ec 08             	sub    $0x8,%esp
80104cdf:	68 c3 aa 10 80       	push   $0x8010aac3
80104ce4:	50                   	push   %eax
80104ce5:	e8 43 01 00 00       	call   80104e2d <initlock>
80104cea:	83 c4 10             	add    $0x10,%esp
  lk->name = name;
80104ced:	8b 45 08             	mov    0x8(%ebp),%eax
80104cf0:	8b 55 0c             	mov    0xc(%ebp),%edx
80104cf3:	89 50 38             	mov    %edx,0x38(%eax)
  lk->locked = 0;
80104cf6:	8b 45 08             	mov    0x8(%ebp),%eax
80104cf9:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->pid = 0;
80104cff:	8b 45 08             	mov    0x8(%ebp),%eax
80104d02:	c7 40 3c 00 00 00 00 	movl   $0x0,0x3c(%eax)
}
80104d09:	90                   	nop
80104d0a:	c9                   	leave
80104d0b:	c3                   	ret

80104d0c <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
80104d0c:	55                   	push   %ebp
80104d0d:	89 e5                	mov    %esp,%ebp
80104d0f:	83 ec 08             	sub    $0x8,%esp
  acquire(&lk->lk);
80104d12:	8b 45 08             	mov    0x8(%ebp),%eax
80104d15:	83 c0 04             	add    $0x4,%eax
80104d18:	83 ec 0c             	sub    $0xc,%esp
80104d1b:	50                   	push   %eax
80104d1c:	e8 2e 01 00 00       	call   80104e4f <acquire>
80104d21:	83 c4 10             	add    $0x10,%esp
  while (lk->locked) {
80104d24:	eb 15                	jmp    80104d3b <acquiresleep+0x2f>
    sleep(lk, &lk->lk);
80104d26:	8b 45 08             	mov    0x8(%ebp),%eax
80104d29:	83 c0 04             	add    $0x4,%eax
80104d2c:	83 ec 08             	sub    $0x8,%esp
80104d2f:	50                   	push   %eax
80104d30:	ff 75 08             	push   0x8(%ebp)
80104d33:	e8 f3 fc ff ff       	call   80104a2b <sleep>
80104d38:	83 c4 10             	add    $0x10,%esp
  while (lk->locked) {
80104d3b:	8b 45 08             	mov    0x8(%ebp),%eax
80104d3e:	8b 00                	mov    (%eax),%eax
80104d40:	85 c0                	test   %eax,%eax
80104d42:	75 e2                	jne    80104d26 <acquiresleep+0x1a>
  }
  lk->locked = 1;
80104d44:	8b 45 08             	mov    0x8(%ebp),%eax
80104d47:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  lk->pid = myproc()->pid;
80104d4d:	e8 c0 f1 ff ff       	call   80103f12 <myproc>
80104d52:	8b 50 10             	mov    0x10(%eax),%edx
80104d55:	8b 45 08             	mov    0x8(%ebp),%eax
80104d58:	89 50 3c             	mov    %edx,0x3c(%eax)
  release(&lk->lk);
80104d5b:	8b 45 08             	mov    0x8(%ebp),%eax
80104d5e:	83 c0 04             	add    $0x4,%eax
80104d61:	83 ec 0c             	sub    $0xc,%esp
80104d64:	50                   	push   %eax
80104d65:	e8 53 01 00 00       	call   80104ebd <release>
80104d6a:	83 c4 10             	add    $0x10,%esp
}
80104d6d:	90                   	nop
80104d6e:	c9                   	leave
80104d6f:	c3                   	ret

80104d70 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
80104d70:	55                   	push   %ebp
80104d71:	89 e5                	mov    %esp,%ebp
80104d73:	83 ec 08             	sub    $0x8,%esp
  acquire(&lk->lk);
80104d76:	8b 45 08             	mov    0x8(%ebp),%eax
80104d79:	83 c0 04             	add    $0x4,%eax
80104d7c:	83 ec 0c             	sub    $0xc,%esp
80104d7f:	50                   	push   %eax
80104d80:	e8 ca 00 00 00       	call   80104e4f <acquire>
80104d85:	83 c4 10             	add    $0x10,%esp
  lk->locked = 0;
80104d88:	8b 45 08             	mov    0x8(%ebp),%eax
80104d8b:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->pid = 0;
80104d91:	8b 45 08             	mov    0x8(%ebp),%eax
80104d94:	c7 40 3c 00 00 00 00 	movl   $0x0,0x3c(%eax)
  wakeup(lk);
80104d9b:	83 ec 0c             	sub    $0xc,%esp
80104d9e:	ff 75 08             	push   0x8(%ebp)
80104da1:	e8 6f fd ff ff       	call   80104b15 <wakeup>
80104da6:	83 c4 10             	add    $0x10,%esp
  release(&lk->lk);
80104da9:	8b 45 08             	mov    0x8(%ebp),%eax
80104dac:	83 c0 04             	add    $0x4,%eax
80104daf:	83 ec 0c             	sub    $0xc,%esp
80104db2:	50                   	push   %eax
80104db3:	e8 05 01 00 00       	call   80104ebd <release>
80104db8:	83 c4 10             	add    $0x10,%esp
}
80104dbb:	90                   	nop
80104dbc:	c9                   	leave
80104dbd:	c3                   	ret

80104dbe <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
80104dbe:	55                   	push   %ebp
80104dbf:	89 e5                	mov    %esp,%ebp
80104dc1:	83 ec 18             	sub    $0x18,%esp
  int r;
  
  acquire(&lk->lk);
80104dc4:	8b 45 08             	mov    0x8(%ebp),%eax
80104dc7:	83 c0 04             	add    $0x4,%eax
80104dca:	83 ec 0c             	sub    $0xc,%esp
80104dcd:	50                   	push   %eax
80104dce:	e8 7c 00 00 00       	call   80104e4f <acquire>
80104dd3:	83 c4 10             	add    $0x10,%esp
  r = lk->locked;
80104dd6:	8b 45 08             	mov    0x8(%ebp),%eax
80104dd9:	8b 00                	mov    (%eax),%eax
80104ddb:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&lk->lk);
80104dde:	8b 45 08             	mov    0x8(%ebp),%eax
80104de1:	83 c0 04             	add    $0x4,%eax
80104de4:	83 ec 0c             	sub    $0xc,%esp
80104de7:	50                   	push   %eax
80104de8:	e8 d0 00 00 00       	call   80104ebd <release>
80104ded:	83 c4 10             	add    $0x10,%esp
  return r;
80104df0:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80104df3:	c9                   	leave
80104df4:	c3                   	ret

80104df5 <readeflags>:
{
80104df5:	55                   	push   %ebp
80104df6:	89 e5                	mov    %esp,%ebp
80104df8:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80104dfb:	9c                   	pushf
80104dfc:	58                   	pop    %eax
80104dfd:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80104e00:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80104e03:	c9                   	leave
80104e04:	c3                   	ret

80104e05 <cli>:
{
80104e05:	55                   	push   %ebp
80104e06:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
80104e08:	fa                   	cli
}
80104e09:	90                   	nop
80104e0a:	5d                   	pop    %ebp
80104e0b:	c3                   	ret

80104e0c <sti>:
{
80104e0c:	55                   	push   %ebp
80104e0d:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80104e0f:	fb                   	sti
}
80104e10:	90                   	nop
80104e11:	5d                   	pop    %ebp
80104e12:	c3                   	ret

80104e13 <xchg>:
{
80104e13:	55                   	push   %ebp
80104e14:	89 e5                	mov    %esp,%ebp
80104e16:	83 ec 10             	sub    $0x10,%esp
  asm volatile("lock; xchgl %0, %1" :
80104e19:	8b 55 08             	mov    0x8(%ebp),%edx
80104e1c:	8b 45 0c             	mov    0xc(%ebp),%eax
80104e1f:	8b 4d 08             	mov    0x8(%ebp),%ecx
80104e22:	f0 87 02             	lock xchg %eax,(%edx)
80104e25:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return result;
80104e28:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80104e2b:	c9                   	leave
80104e2c:	c3                   	ret

80104e2d <initlock>:
#include "proc.h"
#include "spinlock.h"

void
initlock(struct spinlock *lk, char *name)
{
80104e2d:	55                   	push   %ebp
80104e2e:	89 e5                	mov    %esp,%ebp
  lk->name = name;
80104e30:	8b 45 08             	mov    0x8(%ebp),%eax
80104e33:	8b 55 0c             	mov    0xc(%ebp),%edx
80104e36:	89 50 04             	mov    %edx,0x4(%eax)
  lk->locked = 0;
80104e39:	8b 45 08             	mov    0x8(%ebp),%eax
80104e3c:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->cpu = 0;
80104e42:	8b 45 08             	mov    0x8(%ebp),%eax
80104e45:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
}
80104e4c:	90                   	nop
80104e4d:	5d                   	pop    %ebp
80104e4e:	c3                   	ret

80104e4f <acquire>:
// Loops (spins) until the lock is acquired.
// Holding a lock for a long time may cause
// other CPUs to waste time spinning to acquire it.
void
acquire(struct spinlock *lk)
{
80104e4f:	55                   	push   %ebp
80104e50:	89 e5                	mov    %esp,%ebp
80104e52:	53                   	push   %ebx
80104e53:	83 ec 04             	sub    $0x4,%esp
  pushcli(); // disable interrupts to avoid deadlock.
80104e56:	e8 5f 01 00 00       	call   80104fba <pushcli>
  if(holding(lk)){
80104e5b:	8b 45 08             	mov    0x8(%ebp),%eax
80104e5e:	83 ec 0c             	sub    $0xc,%esp
80104e61:	50                   	push   %eax
80104e62:	e8 23 01 00 00       	call   80104f8a <holding>
80104e67:	83 c4 10             	add    $0x10,%esp
80104e6a:	85 c0                	test   %eax,%eax
80104e6c:	74 0d                	je     80104e7b <acquire+0x2c>
    panic("acquire");
80104e6e:	83 ec 0c             	sub    $0xc,%esp
80104e71:	68 ce aa 10 80       	push   $0x8010aace
80104e76:	e8 2e b7 ff ff       	call   801005a9 <panic>
  }

  // The xchg is atomic.
  while(xchg(&lk->locked, 1) != 0)
80104e7b:	90                   	nop
80104e7c:	8b 45 08             	mov    0x8(%ebp),%eax
80104e7f:	83 ec 08             	sub    $0x8,%esp
80104e82:	6a 01                	push   $0x1
80104e84:	50                   	push   %eax
80104e85:	e8 89 ff ff ff       	call   80104e13 <xchg>
80104e8a:	83 c4 10             	add    $0x10,%esp
80104e8d:	85 c0                	test   %eax,%eax
80104e8f:	75 eb                	jne    80104e7c <acquire+0x2d>
    ;

  // Tell the C compiler and the processor to not move loads or stores
  // past this point, to ensure that the critical section's memory
  // references happen after the lock is acquired.
  __sync_synchronize();
80104e91:	f0 83 0c 24 00       	lock orl $0x0,(%esp)

  // Record info about lock acquisition for debugging.
  lk->cpu = mycpu();
80104e96:	8b 5d 08             	mov    0x8(%ebp),%ebx
80104e99:	e8 fc ef ff ff       	call   80103e9a <mycpu>
80104e9e:	89 43 08             	mov    %eax,0x8(%ebx)
  getcallerpcs(&lk, lk->pcs);
80104ea1:	8b 45 08             	mov    0x8(%ebp),%eax
80104ea4:	83 c0 0c             	add    $0xc,%eax
80104ea7:	83 ec 08             	sub    $0x8,%esp
80104eaa:	50                   	push   %eax
80104eab:	8d 45 08             	lea    0x8(%ebp),%eax
80104eae:	50                   	push   %eax
80104eaf:	e8 5b 00 00 00       	call   80104f0f <getcallerpcs>
80104eb4:	83 c4 10             	add    $0x10,%esp
}
80104eb7:	90                   	nop
80104eb8:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104ebb:	c9                   	leave
80104ebc:	c3                   	ret

80104ebd <release>:

// Release the lock.
void
release(struct spinlock *lk)
{
80104ebd:	55                   	push   %ebp
80104ebe:	89 e5                	mov    %esp,%ebp
80104ec0:	83 ec 08             	sub    $0x8,%esp
  if(!holding(lk))
80104ec3:	83 ec 0c             	sub    $0xc,%esp
80104ec6:	ff 75 08             	push   0x8(%ebp)
80104ec9:	e8 bc 00 00 00       	call   80104f8a <holding>
80104ece:	83 c4 10             	add    $0x10,%esp
80104ed1:	85 c0                	test   %eax,%eax
80104ed3:	75 0d                	jne    80104ee2 <release+0x25>
    panic("release");
80104ed5:	83 ec 0c             	sub    $0xc,%esp
80104ed8:	68 d6 aa 10 80       	push   $0x8010aad6
80104edd:	e8 c7 b6 ff ff       	call   801005a9 <panic>

  lk->pcs[0] = 0;
80104ee2:	8b 45 08             	mov    0x8(%ebp),%eax
80104ee5:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
  lk->cpu = 0;
80104eec:	8b 45 08             	mov    0x8(%ebp),%eax
80104eef:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
  // Tell the C compiler and the processor to not move loads or stores
  // past this point, to ensure that all the stores in the critical
  // section are visible to other cores before the lock is released.
  // Both the C compiler and the hardware may re-order loads and
  // stores; __sync_synchronize() tells them both not to.
  __sync_synchronize();
80104ef6:	f0 83 0c 24 00       	lock orl $0x0,(%esp)

  // Release the lock, equivalent to lk->locked = 0.
  // This code can't use a C assignment, since it might
  // not be atomic. A real OS would use C atomics here.
  asm volatile("movl $0, %0" : "+m" (lk->locked) : );
80104efb:	8b 45 08             	mov    0x8(%ebp),%eax
80104efe:	8b 55 08             	mov    0x8(%ebp),%edx
80104f01:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  popcli();
80104f07:	e8 fb 00 00 00       	call   80105007 <popcli>
}
80104f0c:	90                   	nop
80104f0d:	c9                   	leave
80104f0e:	c3                   	ret

80104f0f <getcallerpcs>:

// Record the current call stack in pcs[] by following the %ebp chain.
void
getcallerpcs(void *v, uint pcs[])
{
80104f0f:	55                   	push   %ebp
80104f10:	89 e5                	mov    %esp,%ebp
80104f12:	83 ec 10             	sub    $0x10,%esp
  uint *ebp;
  int i;

  ebp = (uint*)v - 2;
80104f15:	8b 45 08             	mov    0x8(%ebp),%eax
80104f18:	83 e8 08             	sub    $0x8,%eax
80104f1b:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80104f1e:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80104f25:	eb 38                	jmp    80104f5f <getcallerpcs+0x50>
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
80104f27:	83 7d fc 00          	cmpl   $0x0,-0x4(%ebp)
80104f2b:	74 53                	je     80104f80 <getcallerpcs+0x71>
80104f2d:	81 7d fc ff ff ff 7f 	cmpl   $0x7fffffff,-0x4(%ebp)
80104f34:	76 4a                	jbe    80104f80 <getcallerpcs+0x71>
80104f36:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%ebp)
80104f3a:	74 44                	je     80104f80 <getcallerpcs+0x71>
      break;
    pcs[i] = ebp[1];     // saved %eip
80104f3c:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104f3f:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80104f46:	8b 45 0c             	mov    0xc(%ebp),%eax
80104f49:	01 c2                	add    %eax,%edx
80104f4b:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104f4e:	8b 40 04             	mov    0x4(%eax),%eax
80104f51:	89 02                	mov    %eax,(%edx)
    ebp = (uint*)ebp[0]; // saved %ebp
80104f53:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104f56:	8b 00                	mov    (%eax),%eax
80104f58:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80104f5b:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80104f5f:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80104f63:	7e c2                	jle    80104f27 <getcallerpcs+0x18>
  }
  for(; i < 10; i++)
80104f65:	eb 19                	jmp    80104f80 <getcallerpcs+0x71>
    pcs[i] = 0;
80104f67:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104f6a:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80104f71:	8b 45 0c             	mov    0xc(%ebp),%eax
80104f74:	01 d0                	add    %edx,%eax
80104f76:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
80104f7c:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80104f80:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80104f84:	7e e1                	jle    80104f67 <getcallerpcs+0x58>
}
80104f86:	90                   	nop
80104f87:	90                   	nop
80104f88:	c9                   	leave
80104f89:	c3                   	ret

80104f8a <holding>:

// Check whether this cpu is holding the lock.
int
holding(struct spinlock *lock)
{
80104f8a:	55                   	push   %ebp
80104f8b:	89 e5                	mov    %esp,%ebp
80104f8d:	53                   	push   %ebx
80104f8e:	83 ec 04             	sub    $0x4,%esp
  return lock->locked && lock->cpu == mycpu();
80104f91:	8b 45 08             	mov    0x8(%ebp),%eax
80104f94:	8b 00                	mov    (%eax),%eax
80104f96:	85 c0                	test   %eax,%eax
80104f98:	74 16                	je     80104fb0 <holding+0x26>
80104f9a:	8b 45 08             	mov    0x8(%ebp),%eax
80104f9d:	8b 58 08             	mov    0x8(%eax),%ebx
80104fa0:	e8 f5 ee ff ff       	call   80103e9a <mycpu>
80104fa5:	39 c3                	cmp    %eax,%ebx
80104fa7:	75 07                	jne    80104fb0 <holding+0x26>
80104fa9:	b8 01 00 00 00       	mov    $0x1,%eax
80104fae:	eb 05                	jmp    80104fb5 <holding+0x2b>
80104fb0:	b8 00 00 00 00       	mov    $0x0,%eax
}
80104fb5:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104fb8:	c9                   	leave
80104fb9:	c3                   	ret

80104fba <pushcli>:
// it takes two popcli to undo two pushcli.  Also, if interrupts
// are off, then pushcli, popcli leaves them off.

void
pushcli(void)
{
80104fba:	55                   	push   %ebp
80104fbb:	89 e5                	mov    %esp,%ebp
80104fbd:	83 ec 18             	sub    $0x18,%esp
  int eflags;

  eflags = readeflags();
80104fc0:	e8 30 fe ff ff       	call   80104df5 <readeflags>
80104fc5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  cli();
80104fc8:	e8 38 fe ff ff       	call   80104e05 <cli>
  if(mycpu()->ncli == 0)
80104fcd:	e8 c8 ee ff ff       	call   80103e9a <mycpu>
80104fd2:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80104fd8:	85 c0                	test   %eax,%eax
80104fda:	75 14                	jne    80104ff0 <pushcli+0x36>
    mycpu()->intena = eflags & FL_IF;
80104fdc:	e8 b9 ee ff ff       	call   80103e9a <mycpu>
80104fe1:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104fe4:	81 e2 00 02 00 00    	and    $0x200,%edx
80104fea:	89 90 a8 00 00 00    	mov    %edx,0xa8(%eax)
  mycpu()->ncli += 1;
80104ff0:	e8 a5 ee ff ff       	call   80103e9a <mycpu>
80104ff5:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
80104ffb:	83 c2 01             	add    $0x1,%edx
80104ffe:	89 90 a4 00 00 00    	mov    %edx,0xa4(%eax)
}
80105004:	90                   	nop
80105005:	c9                   	leave
80105006:	c3                   	ret

80105007 <popcli>:

void
popcli(void)
{
80105007:	55                   	push   %ebp
80105008:	89 e5                	mov    %esp,%ebp
8010500a:	83 ec 08             	sub    $0x8,%esp
  if(readeflags()&FL_IF)
8010500d:	e8 e3 fd ff ff       	call   80104df5 <readeflags>
80105012:	25 00 02 00 00       	and    $0x200,%eax
80105017:	85 c0                	test   %eax,%eax
80105019:	74 0d                	je     80105028 <popcli+0x21>
    panic("popcli - interruptible");
8010501b:	83 ec 0c             	sub    $0xc,%esp
8010501e:	68 de aa 10 80       	push   $0x8010aade
80105023:	e8 81 b5 ff ff       	call   801005a9 <panic>
  if(--mycpu()->ncli < 0)
80105028:	e8 6d ee ff ff       	call   80103e9a <mycpu>
8010502d:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
80105033:	83 ea 01             	sub    $0x1,%edx
80105036:	89 90 a4 00 00 00    	mov    %edx,0xa4(%eax)
8010503c:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80105042:	85 c0                	test   %eax,%eax
80105044:	79 0d                	jns    80105053 <popcli+0x4c>
    panic("popcli");
80105046:	83 ec 0c             	sub    $0xc,%esp
80105049:	68 f5 aa 10 80       	push   $0x8010aaf5
8010504e:	e8 56 b5 ff ff       	call   801005a9 <panic>
  if(mycpu()->ncli == 0 && mycpu()->intena)
80105053:	e8 42 ee ff ff       	call   80103e9a <mycpu>
80105058:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
8010505e:	85 c0                	test   %eax,%eax
80105060:	75 14                	jne    80105076 <popcli+0x6f>
80105062:	e8 33 ee ff ff       	call   80103e9a <mycpu>
80105067:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
8010506d:	85 c0                	test   %eax,%eax
8010506f:	74 05                	je     80105076 <popcli+0x6f>
    sti();
80105071:	e8 96 fd ff ff       	call   80104e0c <sti>
}
80105076:	90                   	nop
80105077:	c9                   	leave
80105078:	c3                   	ret

80105079 <stosb>:
{
80105079:	55                   	push   %ebp
8010507a:	89 e5                	mov    %esp,%ebp
8010507c:	57                   	push   %edi
8010507d:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
8010507e:	8b 4d 08             	mov    0x8(%ebp),%ecx
80105081:	8b 55 10             	mov    0x10(%ebp),%edx
80105084:	8b 45 0c             	mov    0xc(%ebp),%eax
80105087:	89 cb                	mov    %ecx,%ebx
80105089:	89 df                	mov    %ebx,%edi
8010508b:	89 d1                	mov    %edx,%ecx
8010508d:	fc                   	cld
8010508e:	f3 aa                	rep stos %al,%es:(%edi)
80105090:	89 ca                	mov    %ecx,%edx
80105092:	89 fb                	mov    %edi,%ebx
80105094:	89 5d 08             	mov    %ebx,0x8(%ebp)
80105097:	89 55 10             	mov    %edx,0x10(%ebp)
}
8010509a:	90                   	nop
8010509b:	5b                   	pop    %ebx
8010509c:	5f                   	pop    %edi
8010509d:	5d                   	pop    %ebp
8010509e:	c3                   	ret

8010509f <stosl>:
{
8010509f:	55                   	push   %ebp
801050a0:	89 e5                	mov    %esp,%ebp
801050a2:	57                   	push   %edi
801050a3:	53                   	push   %ebx
  asm volatile("cld; rep stosl" :
801050a4:	8b 4d 08             	mov    0x8(%ebp),%ecx
801050a7:	8b 55 10             	mov    0x10(%ebp),%edx
801050aa:	8b 45 0c             	mov    0xc(%ebp),%eax
801050ad:	89 cb                	mov    %ecx,%ebx
801050af:	89 df                	mov    %ebx,%edi
801050b1:	89 d1                	mov    %edx,%ecx
801050b3:	fc                   	cld
801050b4:	f3 ab                	rep stos %eax,%es:(%edi)
801050b6:	89 ca                	mov    %ecx,%edx
801050b8:	89 fb                	mov    %edi,%ebx
801050ba:	89 5d 08             	mov    %ebx,0x8(%ebp)
801050bd:	89 55 10             	mov    %edx,0x10(%ebp)
}
801050c0:	90                   	nop
801050c1:	5b                   	pop    %ebx
801050c2:	5f                   	pop    %edi
801050c3:	5d                   	pop    %ebp
801050c4:	c3                   	ret

801050c5 <memset>:
#include "types.h"
#include "x86.h"

void*
memset(void *dst, int c, uint n)
{
801050c5:	55                   	push   %ebp
801050c6:	89 e5                	mov    %esp,%ebp
  if ((int)dst%4 == 0 && n%4 == 0){
801050c8:	8b 45 08             	mov    0x8(%ebp),%eax
801050cb:	83 e0 03             	and    $0x3,%eax
801050ce:	85 c0                	test   %eax,%eax
801050d0:	75 43                	jne    80105115 <memset+0x50>
801050d2:	8b 45 10             	mov    0x10(%ebp),%eax
801050d5:	83 e0 03             	and    $0x3,%eax
801050d8:	85 c0                	test   %eax,%eax
801050da:	75 39                	jne    80105115 <memset+0x50>
    c &= 0xFF;
801050dc:	81 65 0c ff 00 00 00 	andl   $0xff,0xc(%ebp)
    stosl(dst, (c<<24)|(c<<16)|(c<<8)|c, n/4);
801050e3:	8b 45 10             	mov    0x10(%ebp),%eax
801050e6:	c1 e8 02             	shr    $0x2,%eax
801050e9:	89 c1                	mov    %eax,%ecx
801050eb:	8b 45 0c             	mov    0xc(%ebp),%eax
801050ee:	c1 e0 18             	shl    $0x18,%eax
801050f1:	89 c2                	mov    %eax,%edx
801050f3:	8b 45 0c             	mov    0xc(%ebp),%eax
801050f6:	c1 e0 10             	shl    $0x10,%eax
801050f9:	09 c2                	or     %eax,%edx
801050fb:	8b 45 0c             	mov    0xc(%ebp),%eax
801050fe:	c1 e0 08             	shl    $0x8,%eax
80105101:	09 d0                	or     %edx,%eax
80105103:	0b 45 0c             	or     0xc(%ebp),%eax
80105106:	51                   	push   %ecx
80105107:	50                   	push   %eax
80105108:	ff 75 08             	push   0x8(%ebp)
8010510b:	e8 8f ff ff ff       	call   8010509f <stosl>
80105110:	83 c4 0c             	add    $0xc,%esp
80105113:	eb 12                	jmp    80105127 <memset+0x62>
  } else
    stosb(dst, c, n);
80105115:	8b 45 10             	mov    0x10(%ebp),%eax
80105118:	50                   	push   %eax
80105119:	ff 75 0c             	push   0xc(%ebp)
8010511c:	ff 75 08             	push   0x8(%ebp)
8010511f:	e8 55 ff ff ff       	call   80105079 <stosb>
80105124:	83 c4 0c             	add    $0xc,%esp
  return dst;
80105127:	8b 45 08             	mov    0x8(%ebp),%eax
}
8010512a:	c9                   	leave
8010512b:	c3                   	ret

8010512c <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
8010512c:	55                   	push   %ebp
8010512d:	89 e5                	mov    %esp,%ebp
8010512f:	83 ec 10             	sub    $0x10,%esp
  const uchar *s1, *s2;

  s1 = v1;
80105132:	8b 45 08             	mov    0x8(%ebp),%eax
80105135:	89 45 fc             	mov    %eax,-0x4(%ebp)
  s2 = v2;
80105138:	8b 45 0c             	mov    0xc(%ebp),%eax
8010513b:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0){
8010513e:	eb 2e                	jmp    8010516e <memcmp+0x42>
    if(*s1 != *s2)
80105140:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105143:	0f b6 10             	movzbl (%eax),%edx
80105146:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105149:	0f b6 00             	movzbl (%eax),%eax
8010514c:	38 c2                	cmp    %al,%dl
8010514e:	74 16                	je     80105166 <memcmp+0x3a>
      return *s1 - *s2;
80105150:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105153:	0f b6 00             	movzbl (%eax),%eax
80105156:	0f b6 d0             	movzbl %al,%edx
80105159:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010515c:	0f b6 00             	movzbl (%eax),%eax
8010515f:	0f b6 c0             	movzbl %al,%eax
80105162:	29 c2                	sub    %eax,%edx
80105164:	eb 1a                	jmp    80105180 <memcmp+0x54>
    s1++, s2++;
80105166:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
8010516a:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
  while(n-- > 0){
8010516e:	8b 45 10             	mov    0x10(%ebp),%eax
80105171:	8d 50 ff             	lea    -0x1(%eax),%edx
80105174:	89 55 10             	mov    %edx,0x10(%ebp)
80105177:	85 c0                	test   %eax,%eax
80105179:	75 c5                	jne    80105140 <memcmp+0x14>
  }

  return 0;
8010517b:	ba 00 00 00 00       	mov    $0x0,%edx
}
80105180:	89 d0                	mov    %edx,%eax
80105182:	c9                   	leave
80105183:	c3                   	ret

80105184 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
80105184:	55                   	push   %ebp
80105185:	89 e5                	mov    %esp,%ebp
80105187:	83 ec 10             	sub    $0x10,%esp
  const char *s;
  char *d;

  s = src;
8010518a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010518d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  d = dst;
80105190:	8b 45 08             	mov    0x8(%ebp),%eax
80105193:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(s < d && s + n > d){
80105196:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105199:	3b 45 f8             	cmp    -0x8(%ebp),%eax
8010519c:	73 54                	jae    801051f2 <memmove+0x6e>
8010519e:	8b 55 fc             	mov    -0x4(%ebp),%edx
801051a1:	8b 45 10             	mov    0x10(%ebp),%eax
801051a4:	01 d0                	add    %edx,%eax
801051a6:	39 45 f8             	cmp    %eax,-0x8(%ebp)
801051a9:	73 47                	jae    801051f2 <memmove+0x6e>
    s += n;
801051ab:	8b 45 10             	mov    0x10(%ebp),%eax
801051ae:	01 45 fc             	add    %eax,-0x4(%ebp)
    d += n;
801051b1:	8b 45 10             	mov    0x10(%ebp),%eax
801051b4:	01 45 f8             	add    %eax,-0x8(%ebp)
    while(n-- > 0)
801051b7:	eb 13                	jmp    801051cc <memmove+0x48>
      *--d = *--s;
801051b9:	83 6d fc 01          	subl   $0x1,-0x4(%ebp)
801051bd:	83 6d f8 01          	subl   $0x1,-0x8(%ebp)
801051c1:	8b 45 fc             	mov    -0x4(%ebp),%eax
801051c4:	0f b6 10             	movzbl (%eax),%edx
801051c7:	8b 45 f8             	mov    -0x8(%ebp),%eax
801051ca:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
801051cc:	8b 45 10             	mov    0x10(%ebp),%eax
801051cf:	8d 50 ff             	lea    -0x1(%eax),%edx
801051d2:	89 55 10             	mov    %edx,0x10(%ebp)
801051d5:	85 c0                	test   %eax,%eax
801051d7:	75 e0                	jne    801051b9 <memmove+0x35>
  if(s < d && s + n > d){
801051d9:	eb 24                	jmp    801051ff <memmove+0x7b>
  } else
    while(n-- > 0)
      *d++ = *s++;
801051db:	8b 55 fc             	mov    -0x4(%ebp),%edx
801051de:	8d 42 01             	lea    0x1(%edx),%eax
801051e1:	89 45 fc             	mov    %eax,-0x4(%ebp)
801051e4:	8b 45 f8             	mov    -0x8(%ebp),%eax
801051e7:	8d 48 01             	lea    0x1(%eax),%ecx
801051ea:	89 4d f8             	mov    %ecx,-0x8(%ebp)
801051ed:	0f b6 12             	movzbl (%edx),%edx
801051f0:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
801051f2:	8b 45 10             	mov    0x10(%ebp),%eax
801051f5:	8d 50 ff             	lea    -0x1(%eax),%edx
801051f8:	89 55 10             	mov    %edx,0x10(%ebp)
801051fb:	85 c0                	test   %eax,%eax
801051fd:	75 dc                	jne    801051db <memmove+0x57>

  return dst;
801051ff:	8b 45 08             	mov    0x8(%ebp),%eax
}
80105202:	c9                   	leave
80105203:	c3                   	ret

80105204 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
80105204:	55                   	push   %ebp
80105205:	89 e5                	mov    %esp,%ebp
  return memmove(dst, src, n);
80105207:	ff 75 10             	push   0x10(%ebp)
8010520a:	ff 75 0c             	push   0xc(%ebp)
8010520d:	ff 75 08             	push   0x8(%ebp)
80105210:	e8 6f ff ff ff       	call   80105184 <memmove>
80105215:	83 c4 0c             	add    $0xc,%esp
}
80105218:	c9                   	leave
80105219:	c3                   	ret

8010521a <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
8010521a:	55                   	push   %ebp
8010521b:	89 e5                	mov    %esp,%ebp
  while(n > 0 && *p && *p == *q)
8010521d:	eb 0c                	jmp    8010522b <strncmp+0x11>
    n--, p++, q++;
8010521f:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
80105223:	83 45 08 01          	addl   $0x1,0x8(%ebp)
80105227:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(n > 0 && *p && *p == *q)
8010522b:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010522f:	74 1a                	je     8010524b <strncmp+0x31>
80105231:	8b 45 08             	mov    0x8(%ebp),%eax
80105234:	0f b6 00             	movzbl (%eax),%eax
80105237:	84 c0                	test   %al,%al
80105239:	74 10                	je     8010524b <strncmp+0x31>
8010523b:	8b 45 08             	mov    0x8(%ebp),%eax
8010523e:	0f b6 10             	movzbl (%eax),%edx
80105241:	8b 45 0c             	mov    0xc(%ebp),%eax
80105244:	0f b6 00             	movzbl (%eax),%eax
80105247:	38 c2                	cmp    %al,%dl
80105249:	74 d4                	je     8010521f <strncmp+0x5>
  if(n == 0)
8010524b:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010524f:	75 07                	jne    80105258 <strncmp+0x3e>
    return 0;
80105251:	ba 00 00 00 00       	mov    $0x0,%edx
80105256:	eb 14                	jmp    8010526c <strncmp+0x52>
  return (uchar)*p - (uchar)*q;
80105258:	8b 45 08             	mov    0x8(%ebp),%eax
8010525b:	0f b6 00             	movzbl (%eax),%eax
8010525e:	0f b6 d0             	movzbl %al,%edx
80105261:	8b 45 0c             	mov    0xc(%ebp),%eax
80105264:	0f b6 00             	movzbl (%eax),%eax
80105267:	0f b6 c0             	movzbl %al,%eax
8010526a:	29 c2                	sub    %eax,%edx
}
8010526c:	89 d0                	mov    %edx,%eax
8010526e:	5d                   	pop    %ebp
8010526f:	c3                   	ret

80105270 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
80105270:	55                   	push   %ebp
80105271:	89 e5                	mov    %esp,%ebp
80105273:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
80105276:	8b 45 08             	mov    0x8(%ebp),%eax
80105279:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while(n-- > 0 && (*s++ = *t++) != 0)
8010527c:	90                   	nop
8010527d:	8b 45 10             	mov    0x10(%ebp),%eax
80105280:	8d 50 ff             	lea    -0x1(%eax),%edx
80105283:	89 55 10             	mov    %edx,0x10(%ebp)
80105286:	85 c0                	test   %eax,%eax
80105288:	7e 2c                	jle    801052b6 <strncpy+0x46>
8010528a:	8b 55 0c             	mov    0xc(%ebp),%edx
8010528d:	8d 42 01             	lea    0x1(%edx),%eax
80105290:	89 45 0c             	mov    %eax,0xc(%ebp)
80105293:	8b 45 08             	mov    0x8(%ebp),%eax
80105296:	8d 48 01             	lea    0x1(%eax),%ecx
80105299:	89 4d 08             	mov    %ecx,0x8(%ebp)
8010529c:	0f b6 12             	movzbl (%edx),%edx
8010529f:	88 10                	mov    %dl,(%eax)
801052a1:	0f b6 00             	movzbl (%eax),%eax
801052a4:	84 c0                	test   %al,%al
801052a6:	75 d5                	jne    8010527d <strncpy+0xd>
    ;
  while(n-- > 0)
801052a8:	eb 0c                	jmp    801052b6 <strncpy+0x46>
    *s++ = 0;
801052aa:	8b 45 08             	mov    0x8(%ebp),%eax
801052ad:	8d 50 01             	lea    0x1(%eax),%edx
801052b0:	89 55 08             	mov    %edx,0x8(%ebp)
801052b3:	c6 00 00             	movb   $0x0,(%eax)
  while(n-- > 0)
801052b6:	8b 45 10             	mov    0x10(%ebp),%eax
801052b9:	8d 50 ff             	lea    -0x1(%eax),%edx
801052bc:	89 55 10             	mov    %edx,0x10(%ebp)
801052bf:	85 c0                	test   %eax,%eax
801052c1:	7f e7                	jg     801052aa <strncpy+0x3a>
  return os;
801052c3:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801052c6:	c9                   	leave
801052c7:	c3                   	ret

801052c8 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
801052c8:	55                   	push   %ebp
801052c9:	89 e5                	mov    %esp,%ebp
801052cb:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
801052ce:	8b 45 08             	mov    0x8(%ebp),%eax
801052d1:	89 45 fc             	mov    %eax,-0x4(%ebp)
  if(n <= 0)
801052d4:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801052d8:	7f 05                	jg     801052df <safestrcpy+0x17>
    return os;
801052da:	8b 45 fc             	mov    -0x4(%ebp),%eax
801052dd:	eb 32                	jmp    80105311 <safestrcpy+0x49>
  while(--n > 0 && (*s++ = *t++) != 0)
801052df:	90                   	nop
801052e0:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
801052e4:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801052e8:	7e 1e                	jle    80105308 <safestrcpy+0x40>
801052ea:	8b 55 0c             	mov    0xc(%ebp),%edx
801052ed:	8d 42 01             	lea    0x1(%edx),%eax
801052f0:	89 45 0c             	mov    %eax,0xc(%ebp)
801052f3:	8b 45 08             	mov    0x8(%ebp),%eax
801052f6:	8d 48 01             	lea    0x1(%eax),%ecx
801052f9:	89 4d 08             	mov    %ecx,0x8(%ebp)
801052fc:	0f b6 12             	movzbl (%edx),%edx
801052ff:	88 10                	mov    %dl,(%eax)
80105301:	0f b6 00             	movzbl (%eax),%eax
80105304:	84 c0                	test   %al,%al
80105306:	75 d8                	jne    801052e0 <safestrcpy+0x18>
    ;
  *s = 0;
80105308:	8b 45 08             	mov    0x8(%ebp),%eax
8010530b:	c6 00 00             	movb   $0x0,(%eax)
  return os;
8010530e:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105311:	c9                   	leave
80105312:	c3                   	ret

80105313 <strlen>:

int
strlen(const char *s)
{
80105313:	55                   	push   %ebp
80105314:	89 e5                	mov    %esp,%ebp
80105316:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
80105319:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80105320:	eb 04                	jmp    80105326 <strlen+0x13>
80105322:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105326:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105329:	8b 45 08             	mov    0x8(%ebp),%eax
8010532c:	01 d0                	add    %edx,%eax
8010532e:	0f b6 00             	movzbl (%eax),%eax
80105331:	84 c0                	test   %al,%al
80105333:	75 ed                	jne    80105322 <strlen+0xf>
    ;
  return n;
80105335:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105338:	c9                   	leave
80105339:	c3                   	ret

8010533a <swtch>:
# a struct context, and save its address in *old.
# Switch stacks to new and pop previously-saved registers.

.globl swtch
swtch:
  movl 4(%esp), %eax
8010533a:	8b 44 24 04          	mov    0x4(%esp),%eax
  movl 8(%esp), %edx
8010533e:	8b 54 24 08          	mov    0x8(%esp),%edx

  # Save old callee-save registers
  pushl %ebp
80105342:	55                   	push   %ebp
  pushl %ebx
80105343:	53                   	push   %ebx
  pushl %esi
80105344:	56                   	push   %esi
  pushl %edi
80105345:	57                   	push   %edi

  # Switch stacks
  movl %esp, (%eax)
80105346:	89 20                	mov    %esp,(%eax)
  movl %edx, %esp
80105348:	89 d4                	mov    %edx,%esp

  # Load new callee-save registers
  popl %edi
8010534a:	5f                   	pop    %edi
  popl %esi
8010534b:	5e                   	pop    %esi
  popl %ebx
8010534c:	5b                   	pop    %ebx
  popl %ebp
8010534d:	5d                   	pop    %ebp
  ret
8010534e:	c3                   	ret

8010534f <fetchint>:
// to a saved program counter, and then the first argument.

// Fetch the int at addr from the current process.
int
fetchint(uint addr, int *ip)
{
8010534f:	55                   	push   %ebp
80105350:	89 e5                	mov    %esp,%ebp
80105352:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
80105355:	e8 b8 eb ff ff       	call   80103f12 <myproc>
8010535a:	89 45 f4             	mov    %eax,-0xc(%ebp)

  if(addr >= curproc->sz || addr+4 > curproc->sz)
8010535d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105360:	8b 00                	mov    (%eax),%eax
80105362:	39 45 08             	cmp    %eax,0x8(%ebp)
80105365:	73 0f                	jae    80105376 <fetchint+0x27>
80105367:	8b 45 08             	mov    0x8(%ebp),%eax
8010536a:	8d 50 04             	lea    0x4(%eax),%edx
8010536d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105370:	8b 00                	mov    (%eax),%eax
80105372:	39 d0                	cmp    %edx,%eax
80105374:	73 07                	jae    8010537d <fetchint+0x2e>
    return -1;
80105376:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010537b:	eb 0f                	jmp    8010538c <fetchint+0x3d>
  *ip = *(int*)(addr);
8010537d:	8b 45 08             	mov    0x8(%ebp),%eax
80105380:	8b 10                	mov    (%eax),%edx
80105382:	8b 45 0c             	mov    0xc(%ebp),%eax
80105385:	89 10                	mov    %edx,(%eax)
  return 0;
80105387:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010538c:	c9                   	leave
8010538d:	c3                   	ret

8010538e <fetchstr>:
// Fetch the nul-terminated string at addr from the current process.
// Doesn't actually copy the string - just sets *pp to point at it.
// Returns length of string, not including nul.
int
fetchstr(uint addr, char **pp)
{
8010538e:	55                   	push   %ebp
8010538f:	89 e5                	mov    %esp,%ebp
80105391:	83 ec 18             	sub    $0x18,%esp
  char *s, *ep;
  struct proc *curproc = myproc();
80105394:	e8 79 eb ff ff       	call   80103f12 <myproc>
80105399:	89 45 f0             	mov    %eax,-0x10(%ebp)

  if(addr >= curproc->sz)
8010539c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010539f:	8b 00                	mov    (%eax),%eax
801053a1:	39 45 08             	cmp    %eax,0x8(%ebp)
801053a4:	72 07                	jb     801053ad <fetchstr+0x1f>
    return -1;
801053a6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801053ab:	eb 41                	jmp    801053ee <fetchstr+0x60>
  *pp = (char*)addr;
801053ad:	8b 55 08             	mov    0x8(%ebp),%edx
801053b0:	8b 45 0c             	mov    0xc(%ebp),%eax
801053b3:	89 10                	mov    %edx,(%eax)
  ep = (char*)curproc->sz;
801053b5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801053b8:	8b 00                	mov    (%eax),%eax
801053ba:	89 45 ec             	mov    %eax,-0x14(%ebp)
  for(s = *pp; s < ep; s++){
801053bd:	8b 45 0c             	mov    0xc(%ebp),%eax
801053c0:	8b 00                	mov    (%eax),%eax
801053c2:	89 45 f4             	mov    %eax,-0xc(%ebp)
801053c5:	eb 1a                	jmp    801053e1 <fetchstr+0x53>
    if(*s == 0)
801053c7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801053ca:	0f b6 00             	movzbl (%eax),%eax
801053cd:	84 c0                	test   %al,%al
801053cf:	75 0c                	jne    801053dd <fetchstr+0x4f>
      return s - *pp;
801053d1:	8b 45 0c             	mov    0xc(%ebp),%eax
801053d4:	8b 10                	mov    (%eax),%edx
801053d6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801053d9:	29 d0                	sub    %edx,%eax
801053db:	eb 11                	jmp    801053ee <fetchstr+0x60>
  for(s = *pp; s < ep; s++){
801053dd:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801053e1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801053e4:	3b 45 ec             	cmp    -0x14(%ebp),%eax
801053e7:	72 de                	jb     801053c7 <fetchstr+0x39>
  }
  return -1;
801053e9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801053ee:	c9                   	leave
801053ef:	c3                   	ret

801053f0 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
801053f0:	55                   	push   %ebp
801053f1:	89 e5                	mov    %esp,%ebp
801053f3:	83 ec 08             	sub    $0x8,%esp
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
801053f6:	e8 17 eb ff ff       	call   80103f12 <myproc>
801053fb:	8b 40 18             	mov    0x18(%eax),%eax
801053fe:	8b 40 44             	mov    0x44(%eax),%eax
80105401:	8b 55 08             	mov    0x8(%ebp),%edx
80105404:	c1 e2 02             	shl    $0x2,%edx
80105407:	01 d0                	add    %edx,%eax
80105409:	83 c0 04             	add    $0x4,%eax
8010540c:	83 ec 08             	sub    $0x8,%esp
8010540f:	ff 75 0c             	push   0xc(%ebp)
80105412:	50                   	push   %eax
80105413:	e8 37 ff ff ff       	call   8010534f <fetchint>
80105418:	83 c4 10             	add    $0x10,%esp
}
8010541b:	c9                   	leave
8010541c:	c3                   	ret

8010541d <argptr>:
// Fetch the nth word-sized system call argument as a pointer
// to a block of memory of size bytes.  Check that the pointer
// lies within the process address space.
int
argptr(int n, char **pp, int size)
{
8010541d:	55                   	push   %ebp
8010541e:	89 e5                	mov    %esp,%ebp
80105420:	83 ec 18             	sub    $0x18,%esp
  int i;
  struct proc *curproc = myproc();
80105423:	e8 ea ea ff ff       	call   80103f12 <myproc>
80105428:	89 45 f4             	mov    %eax,-0xc(%ebp)
 
  if(argint(n, &i) < 0)
8010542b:	83 ec 08             	sub    $0x8,%esp
8010542e:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105431:	50                   	push   %eax
80105432:	ff 75 08             	push   0x8(%ebp)
80105435:	e8 b6 ff ff ff       	call   801053f0 <argint>
8010543a:	83 c4 10             	add    $0x10,%esp
8010543d:	85 c0                	test   %eax,%eax
8010543f:	79 07                	jns    80105448 <argptr+0x2b>
    return -1;
80105441:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105446:	eb 3b                	jmp    80105483 <argptr+0x66>
  if(size < 0 || (uint)i >= curproc->sz || (uint)i+size > curproc->sz)
80105448:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010544c:	78 1f                	js     8010546d <argptr+0x50>
8010544e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105451:	8b 00                	mov    (%eax),%eax
80105453:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105456:	39 c2                	cmp    %eax,%edx
80105458:	73 13                	jae    8010546d <argptr+0x50>
8010545a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010545d:	89 c2                	mov    %eax,%edx
8010545f:	8b 45 10             	mov    0x10(%ebp),%eax
80105462:	01 c2                	add    %eax,%edx
80105464:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105467:	8b 00                	mov    (%eax),%eax
80105469:	39 d0                	cmp    %edx,%eax
8010546b:	73 07                	jae    80105474 <argptr+0x57>
    return -1;
8010546d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105472:	eb 0f                	jmp    80105483 <argptr+0x66>
  *pp = (char*)i;
80105474:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105477:	89 c2                	mov    %eax,%edx
80105479:	8b 45 0c             	mov    0xc(%ebp),%eax
8010547c:	89 10                	mov    %edx,(%eax)
  return 0;
8010547e:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105483:	c9                   	leave
80105484:	c3                   	ret

80105485 <argstr>:
// Check that the pointer is valid and the string is nul-terminated.
// (There is no shared writable memory, so the string can't change
// between this check and being used by the kernel.)
int
argstr(int n, char **pp)
{
80105485:	55                   	push   %ebp
80105486:	89 e5                	mov    %esp,%ebp
80105488:	83 ec 18             	sub    $0x18,%esp
  int addr;
  if(argint(n, &addr) < 0)
8010548b:	83 ec 08             	sub    $0x8,%esp
8010548e:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105491:	50                   	push   %eax
80105492:	ff 75 08             	push   0x8(%ebp)
80105495:	e8 56 ff ff ff       	call   801053f0 <argint>
8010549a:	83 c4 10             	add    $0x10,%esp
8010549d:	85 c0                	test   %eax,%eax
8010549f:	79 07                	jns    801054a8 <argstr+0x23>
    return -1;
801054a1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801054a6:	eb 12                	jmp    801054ba <argstr+0x35>
  return fetchstr(addr, pp);
801054a8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801054ab:	83 ec 08             	sub    $0x8,%esp
801054ae:	ff 75 0c             	push   0xc(%ebp)
801054b1:	50                   	push   %eax
801054b2:	e8 d7 fe ff ff       	call   8010538e <fetchstr>
801054b7:	83 c4 10             	add    $0x10,%esp
}
801054ba:	c9                   	leave
801054bb:	c3                   	ret

801054bc <syscall>:
[SYS_uthread_init] sys_uthread_init,
};

void
syscall(void)
{
801054bc:	55                   	push   %ebp
801054bd:	89 e5                	mov    %esp,%ebp
801054bf:	83 ec 18             	sub    $0x18,%esp
  int num;
  struct proc *curproc = myproc();
801054c2:	e8 4b ea ff ff       	call   80103f12 <myproc>
801054c7:	89 45 f4             	mov    %eax,-0xc(%ebp)

  num = curproc->tf->eax;
801054ca:	8b 45 f4             	mov    -0xc(%ebp),%eax
801054cd:	8b 40 18             	mov    0x18(%eax),%eax
801054d0:	8b 40 1c             	mov    0x1c(%eax),%eax
801054d3:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
801054d6:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801054da:	7e 2f                	jle    8010550b <syscall+0x4f>
801054dc:	8b 45 f0             	mov    -0x10(%ebp),%eax
801054df:	83 f8 18             	cmp    $0x18,%eax
801054e2:	77 27                	ja     8010550b <syscall+0x4f>
801054e4:	8b 45 f0             	mov    -0x10(%ebp),%eax
801054e7:	8b 04 85 20 f0 10 80 	mov    -0x7fef0fe0(,%eax,4),%eax
801054ee:	85 c0                	test   %eax,%eax
801054f0:	74 19                	je     8010550b <syscall+0x4f>
    curproc->tf->eax = syscalls[num]();
801054f2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801054f5:	8b 04 85 20 f0 10 80 	mov    -0x7fef0fe0(,%eax,4),%eax
801054fc:	ff d0                	call   *%eax
801054fe:	89 c2                	mov    %eax,%edx
80105500:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105503:	8b 40 18             	mov    0x18(%eax),%eax
80105506:	89 50 1c             	mov    %edx,0x1c(%eax)
80105509:	eb 2c                	jmp    80105537 <syscall+0x7b>
  } else {
    cprintf("%d %s: unknown sys call %d\n",
            curproc->pid, curproc->name, num);
8010550b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010550e:	8d 50 6c             	lea    0x6c(%eax),%edx
    cprintf("%d %s: unknown sys call %d\n",
80105511:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105514:	8b 40 10             	mov    0x10(%eax),%eax
80105517:	ff 75 f0             	push   -0x10(%ebp)
8010551a:	52                   	push   %edx
8010551b:	50                   	push   %eax
8010551c:	68 fc aa 10 80       	push   $0x8010aafc
80105521:	e8 ce ae ff ff       	call   801003f4 <cprintf>
80105526:	83 c4 10             	add    $0x10,%esp
    curproc->tf->eax = -1;
80105529:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010552c:	8b 40 18             	mov    0x18(%eax),%eax
8010552f:	c7 40 1c ff ff ff ff 	movl   $0xffffffff,0x1c(%eax)
  }
}
80105536:	90                   	nop
80105537:	90                   	nop
80105538:	c9                   	leave
80105539:	c3                   	ret

8010553a <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
8010553a:	55                   	push   %ebp
8010553b:	89 e5                	mov    %esp,%ebp
8010553d:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
80105540:	83 ec 08             	sub    $0x8,%esp
80105543:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105546:	50                   	push   %eax
80105547:	ff 75 08             	push   0x8(%ebp)
8010554a:	e8 a1 fe ff ff       	call   801053f0 <argint>
8010554f:	83 c4 10             	add    $0x10,%esp
80105552:	85 c0                	test   %eax,%eax
80105554:	79 07                	jns    8010555d <argfd+0x23>
    return -1;
80105556:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010555b:	eb 4f                	jmp    801055ac <argfd+0x72>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
8010555d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105560:	85 c0                	test   %eax,%eax
80105562:	78 20                	js     80105584 <argfd+0x4a>
80105564:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105567:	83 f8 0f             	cmp    $0xf,%eax
8010556a:	7f 18                	jg     80105584 <argfd+0x4a>
8010556c:	e8 a1 e9 ff ff       	call   80103f12 <myproc>
80105571:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105574:	83 c2 08             	add    $0x8,%edx
80105577:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
8010557b:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010557e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105582:	75 07                	jne    8010558b <argfd+0x51>
    return -1;
80105584:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105589:	eb 21                	jmp    801055ac <argfd+0x72>
  if(pfd)
8010558b:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
8010558f:	74 08                	je     80105599 <argfd+0x5f>
    *pfd = fd;
80105591:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105594:	8b 45 0c             	mov    0xc(%ebp),%eax
80105597:	89 10                	mov    %edx,(%eax)
  if(pf)
80105599:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010559d:	74 08                	je     801055a7 <argfd+0x6d>
    *pf = f;
8010559f:	8b 45 10             	mov    0x10(%ebp),%eax
801055a2:	8b 55 f4             	mov    -0xc(%ebp),%edx
801055a5:	89 10                	mov    %edx,(%eax)
  return 0;
801055a7:	b8 00 00 00 00       	mov    $0x0,%eax
}
801055ac:	c9                   	leave
801055ad:	c3                   	ret

801055ae <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
801055ae:	55                   	push   %ebp
801055af:	89 e5                	mov    %esp,%ebp
801055b1:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct proc *curproc = myproc();
801055b4:	e8 59 e9 ff ff       	call   80103f12 <myproc>
801055b9:	89 45 f0             	mov    %eax,-0x10(%ebp)

  for(fd = 0; fd < NOFILE; fd++){
801055bc:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801055c3:	eb 2a                	jmp    801055ef <fdalloc+0x41>
    if(curproc->ofile[fd] == 0){
801055c5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801055c8:	8b 55 f4             	mov    -0xc(%ebp),%edx
801055cb:	83 c2 08             	add    $0x8,%edx
801055ce:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801055d2:	85 c0                	test   %eax,%eax
801055d4:	75 15                	jne    801055eb <fdalloc+0x3d>
      curproc->ofile[fd] = f;
801055d6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801055d9:	8b 55 f4             	mov    -0xc(%ebp),%edx
801055dc:	8d 4a 08             	lea    0x8(%edx),%ecx
801055df:	8b 55 08             	mov    0x8(%ebp),%edx
801055e2:	89 54 88 08          	mov    %edx,0x8(%eax,%ecx,4)
      return fd;
801055e6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801055e9:	eb 0f                	jmp    801055fa <fdalloc+0x4c>
  for(fd = 0; fd < NOFILE; fd++){
801055eb:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801055ef:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
801055f3:	7e d0                	jle    801055c5 <fdalloc+0x17>
    }
  }
  return -1;
801055f5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801055fa:	c9                   	leave
801055fb:	c3                   	ret

801055fc <sys_dup>:

int
sys_dup(void)
{
801055fc:	55                   	push   %ebp
801055fd:	89 e5                	mov    %esp,%ebp
801055ff:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int fd;

  if(argfd(0, 0, &f) < 0)
80105602:	83 ec 04             	sub    $0x4,%esp
80105605:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105608:	50                   	push   %eax
80105609:	6a 00                	push   $0x0
8010560b:	6a 00                	push   $0x0
8010560d:	e8 28 ff ff ff       	call   8010553a <argfd>
80105612:	83 c4 10             	add    $0x10,%esp
80105615:	85 c0                	test   %eax,%eax
80105617:	79 07                	jns    80105620 <sys_dup+0x24>
    return -1;
80105619:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010561e:	eb 31                	jmp    80105651 <sys_dup+0x55>
  if((fd=fdalloc(f)) < 0)
80105620:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105623:	83 ec 0c             	sub    $0xc,%esp
80105626:	50                   	push   %eax
80105627:	e8 82 ff ff ff       	call   801055ae <fdalloc>
8010562c:	83 c4 10             	add    $0x10,%esp
8010562f:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105632:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105636:	79 07                	jns    8010563f <sys_dup+0x43>
    return -1;
80105638:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010563d:	eb 12                	jmp    80105651 <sys_dup+0x55>
  filedup(f);
8010563f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105642:	83 ec 0c             	sub    $0xc,%esp
80105645:	50                   	push   %eax
80105646:	e8 09 ba ff ff       	call   80101054 <filedup>
8010564b:	83 c4 10             	add    $0x10,%esp
  return fd;
8010564e:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80105651:	c9                   	leave
80105652:	c3                   	ret

80105653 <sys_read>:

int
sys_read(void)
{
80105653:	55                   	push   %ebp
80105654:	89 e5                	mov    %esp,%ebp
80105656:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105659:	83 ec 04             	sub    $0x4,%esp
8010565c:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010565f:	50                   	push   %eax
80105660:	6a 00                	push   $0x0
80105662:	6a 00                	push   $0x0
80105664:	e8 d1 fe ff ff       	call   8010553a <argfd>
80105669:	83 c4 10             	add    $0x10,%esp
8010566c:	85 c0                	test   %eax,%eax
8010566e:	78 2e                	js     8010569e <sys_read+0x4b>
80105670:	83 ec 08             	sub    $0x8,%esp
80105673:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105676:	50                   	push   %eax
80105677:	6a 02                	push   $0x2
80105679:	e8 72 fd ff ff       	call   801053f0 <argint>
8010567e:	83 c4 10             	add    $0x10,%esp
80105681:	85 c0                	test   %eax,%eax
80105683:	78 19                	js     8010569e <sys_read+0x4b>
80105685:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105688:	83 ec 04             	sub    $0x4,%esp
8010568b:	50                   	push   %eax
8010568c:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010568f:	50                   	push   %eax
80105690:	6a 01                	push   $0x1
80105692:	e8 86 fd ff ff       	call   8010541d <argptr>
80105697:	83 c4 10             	add    $0x10,%esp
8010569a:	85 c0                	test   %eax,%eax
8010569c:	79 07                	jns    801056a5 <sys_read+0x52>
    return -1;
8010569e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801056a3:	eb 17                	jmp    801056bc <sys_read+0x69>
  return fileread(f, p, n);
801056a5:	8b 4d f0             	mov    -0x10(%ebp),%ecx
801056a8:	8b 55 ec             	mov    -0x14(%ebp),%edx
801056ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801056ae:	83 ec 04             	sub    $0x4,%esp
801056b1:	51                   	push   %ecx
801056b2:	52                   	push   %edx
801056b3:	50                   	push   %eax
801056b4:	e8 2b bb ff ff       	call   801011e4 <fileread>
801056b9:	83 c4 10             	add    $0x10,%esp
}
801056bc:	c9                   	leave
801056bd:	c3                   	ret

801056be <sys_write>:

int
sys_write(void)
{
801056be:	55                   	push   %ebp
801056bf:	89 e5                	mov    %esp,%ebp
801056c1:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
801056c4:	83 ec 04             	sub    $0x4,%esp
801056c7:	8d 45 f4             	lea    -0xc(%ebp),%eax
801056ca:	50                   	push   %eax
801056cb:	6a 00                	push   $0x0
801056cd:	6a 00                	push   $0x0
801056cf:	e8 66 fe ff ff       	call   8010553a <argfd>
801056d4:	83 c4 10             	add    $0x10,%esp
801056d7:	85 c0                	test   %eax,%eax
801056d9:	78 2e                	js     80105709 <sys_write+0x4b>
801056db:	83 ec 08             	sub    $0x8,%esp
801056de:	8d 45 f0             	lea    -0x10(%ebp),%eax
801056e1:	50                   	push   %eax
801056e2:	6a 02                	push   $0x2
801056e4:	e8 07 fd ff ff       	call   801053f0 <argint>
801056e9:	83 c4 10             	add    $0x10,%esp
801056ec:	85 c0                	test   %eax,%eax
801056ee:	78 19                	js     80105709 <sys_write+0x4b>
801056f0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801056f3:	83 ec 04             	sub    $0x4,%esp
801056f6:	50                   	push   %eax
801056f7:	8d 45 ec             	lea    -0x14(%ebp),%eax
801056fa:	50                   	push   %eax
801056fb:	6a 01                	push   $0x1
801056fd:	e8 1b fd ff ff       	call   8010541d <argptr>
80105702:	83 c4 10             	add    $0x10,%esp
80105705:	85 c0                	test   %eax,%eax
80105707:	79 07                	jns    80105710 <sys_write+0x52>
    return -1;
80105709:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010570e:	eb 17                	jmp    80105727 <sys_write+0x69>
  return filewrite(f, p, n);
80105710:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80105713:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105716:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105719:	83 ec 04             	sub    $0x4,%esp
8010571c:	51                   	push   %ecx
8010571d:	52                   	push   %edx
8010571e:	50                   	push   %eax
8010571f:	e8 78 bb ff ff       	call   8010129c <filewrite>
80105724:	83 c4 10             	add    $0x10,%esp
}
80105727:	c9                   	leave
80105728:	c3                   	ret

80105729 <sys_close>:

int
sys_close(void)
{
80105729:	55                   	push   %ebp
8010572a:	89 e5                	mov    %esp,%ebp
8010572c:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argfd(0, &fd, &f) < 0)
8010572f:	83 ec 04             	sub    $0x4,%esp
80105732:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105735:	50                   	push   %eax
80105736:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105739:	50                   	push   %eax
8010573a:	6a 00                	push   $0x0
8010573c:	e8 f9 fd ff ff       	call   8010553a <argfd>
80105741:	83 c4 10             	add    $0x10,%esp
80105744:	85 c0                	test   %eax,%eax
80105746:	79 07                	jns    8010574f <sys_close+0x26>
    return -1;
80105748:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010574d:	eb 27                	jmp    80105776 <sys_close+0x4d>
  myproc()->ofile[fd] = 0;
8010574f:	e8 be e7 ff ff       	call   80103f12 <myproc>
80105754:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105757:	83 c2 08             	add    $0x8,%edx
8010575a:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80105761:	00 
  fileclose(f);
80105762:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105765:	83 ec 0c             	sub    $0xc,%esp
80105768:	50                   	push   %eax
80105769:	e8 37 b9 ff ff       	call   801010a5 <fileclose>
8010576e:	83 c4 10             	add    $0x10,%esp
  return 0;
80105771:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105776:	c9                   	leave
80105777:	c3                   	ret

80105778 <sys_fstat>:

int
sys_fstat(void)
{
80105778:	55                   	push   %ebp
80105779:	89 e5                	mov    %esp,%ebp
8010577b:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  struct stat *st;

  if(argfd(0, 0, &f) < 0 || argptr(1, (void*)&st, sizeof(*st)) < 0)
8010577e:	83 ec 04             	sub    $0x4,%esp
80105781:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105784:	50                   	push   %eax
80105785:	6a 00                	push   $0x0
80105787:	6a 00                	push   $0x0
80105789:	e8 ac fd ff ff       	call   8010553a <argfd>
8010578e:	83 c4 10             	add    $0x10,%esp
80105791:	85 c0                	test   %eax,%eax
80105793:	78 17                	js     801057ac <sys_fstat+0x34>
80105795:	83 ec 04             	sub    $0x4,%esp
80105798:	6a 14                	push   $0x14
8010579a:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010579d:	50                   	push   %eax
8010579e:	6a 01                	push   $0x1
801057a0:	e8 78 fc ff ff       	call   8010541d <argptr>
801057a5:	83 c4 10             	add    $0x10,%esp
801057a8:	85 c0                	test   %eax,%eax
801057aa:	79 07                	jns    801057b3 <sys_fstat+0x3b>
    return -1;
801057ac:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801057b1:	eb 13                	jmp    801057c6 <sys_fstat+0x4e>
  return filestat(f, st);
801057b3:	8b 55 f0             	mov    -0x10(%ebp),%edx
801057b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801057b9:	83 ec 08             	sub    $0x8,%esp
801057bc:	52                   	push   %edx
801057bd:	50                   	push   %eax
801057be:	e8 ca b9 ff ff       	call   8010118d <filestat>
801057c3:	83 c4 10             	add    $0x10,%esp
}
801057c6:	c9                   	leave
801057c7:	c3                   	ret

801057c8 <sys_link>:

// Create the path new as a link to the same inode as old.
int
sys_link(void)
{
801057c8:	55                   	push   %ebp
801057c9:	89 e5                	mov    %esp,%ebp
801057cb:	83 ec 28             	sub    $0x28,%esp
  char name[DIRSIZ], *new, *old;
  struct inode *dp, *ip;

  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
801057ce:	83 ec 08             	sub    $0x8,%esp
801057d1:	8d 45 d8             	lea    -0x28(%ebp),%eax
801057d4:	50                   	push   %eax
801057d5:	6a 00                	push   $0x0
801057d7:	e8 a9 fc ff ff       	call   80105485 <argstr>
801057dc:	83 c4 10             	add    $0x10,%esp
801057df:	85 c0                	test   %eax,%eax
801057e1:	78 15                	js     801057f8 <sys_link+0x30>
801057e3:	83 ec 08             	sub    $0x8,%esp
801057e6:	8d 45 dc             	lea    -0x24(%ebp),%eax
801057e9:	50                   	push   %eax
801057ea:	6a 01                	push   $0x1
801057ec:	e8 94 fc ff ff       	call   80105485 <argstr>
801057f1:	83 c4 10             	add    $0x10,%esp
801057f4:	85 c0                	test   %eax,%eax
801057f6:	79 0a                	jns    80105802 <sys_link+0x3a>
    return -1;
801057f8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801057fd:	e9 68 01 00 00       	jmp    8010596a <sys_link+0x1a2>

  begin_op();
80105802:	e8 19 dd ff ff       	call   80103520 <begin_op>
  if((ip = namei(old)) == 0){
80105807:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010580a:	83 ec 0c             	sub    $0xc,%esp
8010580d:	50                   	push   %eax
8010580e:	e8 12 cd ff ff       	call   80102525 <namei>
80105813:	83 c4 10             	add    $0x10,%esp
80105816:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105819:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010581d:	75 0f                	jne    8010582e <sys_link+0x66>
    end_op();
8010581f:	e8 88 dd ff ff       	call   801035ac <end_op>
    return -1;
80105824:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105829:	e9 3c 01 00 00       	jmp    8010596a <sys_link+0x1a2>
  }

  ilock(ip);
8010582e:	83 ec 0c             	sub    $0xc,%esp
80105831:	ff 75 f4             	push   -0xc(%ebp)
80105834:	e8 b9 c1 ff ff       	call   801019f2 <ilock>
80105839:	83 c4 10             	add    $0x10,%esp
  if(ip->type == T_DIR){
8010583c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010583f:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105843:	66 83 f8 01          	cmp    $0x1,%ax
80105847:	75 1d                	jne    80105866 <sys_link+0x9e>
    iunlockput(ip);
80105849:	83 ec 0c             	sub    $0xc,%esp
8010584c:	ff 75 f4             	push   -0xc(%ebp)
8010584f:	e8 cf c3 ff ff       	call   80101c23 <iunlockput>
80105854:	83 c4 10             	add    $0x10,%esp
    end_op();
80105857:	e8 50 dd ff ff       	call   801035ac <end_op>
    return -1;
8010585c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105861:	e9 04 01 00 00       	jmp    8010596a <sys_link+0x1a2>
  }

  ip->nlink++;
80105866:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105869:	0f b7 40 56          	movzwl 0x56(%eax),%eax
8010586d:	83 c0 01             	add    $0x1,%eax
80105870:	89 c2                	mov    %eax,%edx
80105872:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105875:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
80105879:	83 ec 0c             	sub    $0xc,%esp
8010587c:	ff 75 f4             	push   -0xc(%ebp)
8010587f:	e8 91 bf ff ff       	call   80101815 <iupdate>
80105884:	83 c4 10             	add    $0x10,%esp
  iunlock(ip);
80105887:	83 ec 0c             	sub    $0xc,%esp
8010588a:	ff 75 f4             	push   -0xc(%ebp)
8010588d:	e8 73 c2 ff ff       	call   80101b05 <iunlock>
80105892:	83 c4 10             	add    $0x10,%esp

  if((dp = nameiparent(new, name)) == 0)
80105895:	8b 45 dc             	mov    -0x24(%ebp),%eax
80105898:	83 ec 08             	sub    $0x8,%esp
8010589b:	8d 55 e2             	lea    -0x1e(%ebp),%edx
8010589e:	52                   	push   %edx
8010589f:	50                   	push   %eax
801058a0:	e8 9c cc ff ff       	call   80102541 <nameiparent>
801058a5:	83 c4 10             	add    $0x10,%esp
801058a8:	89 45 f0             	mov    %eax,-0x10(%ebp)
801058ab:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801058af:	74 71                	je     80105922 <sys_link+0x15a>
    goto bad;
  ilock(dp);
801058b1:	83 ec 0c             	sub    $0xc,%esp
801058b4:	ff 75 f0             	push   -0x10(%ebp)
801058b7:	e8 36 c1 ff ff       	call   801019f2 <ilock>
801058bc:	83 c4 10             	add    $0x10,%esp
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
801058bf:	8b 45 f0             	mov    -0x10(%ebp),%eax
801058c2:	8b 10                	mov    (%eax),%edx
801058c4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058c7:	8b 00                	mov    (%eax),%eax
801058c9:	39 c2                	cmp    %eax,%edx
801058cb:	75 1d                	jne    801058ea <sys_link+0x122>
801058cd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058d0:	8b 40 04             	mov    0x4(%eax),%eax
801058d3:	83 ec 04             	sub    $0x4,%esp
801058d6:	50                   	push   %eax
801058d7:	8d 45 e2             	lea    -0x1e(%ebp),%eax
801058da:	50                   	push   %eax
801058db:	ff 75 f0             	push   -0x10(%ebp)
801058de:	e8 ab c9 ff ff       	call   8010228e <dirlink>
801058e3:	83 c4 10             	add    $0x10,%esp
801058e6:	85 c0                	test   %eax,%eax
801058e8:	79 10                	jns    801058fa <sys_link+0x132>
    iunlockput(dp);
801058ea:	83 ec 0c             	sub    $0xc,%esp
801058ed:	ff 75 f0             	push   -0x10(%ebp)
801058f0:	e8 2e c3 ff ff       	call   80101c23 <iunlockput>
801058f5:	83 c4 10             	add    $0x10,%esp
    goto bad;
801058f8:	eb 29                	jmp    80105923 <sys_link+0x15b>
  }
  iunlockput(dp);
801058fa:	83 ec 0c             	sub    $0xc,%esp
801058fd:	ff 75 f0             	push   -0x10(%ebp)
80105900:	e8 1e c3 ff ff       	call   80101c23 <iunlockput>
80105905:	83 c4 10             	add    $0x10,%esp
  iput(ip);
80105908:	83 ec 0c             	sub    $0xc,%esp
8010590b:	ff 75 f4             	push   -0xc(%ebp)
8010590e:	e8 40 c2 ff ff       	call   80101b53 <iput>
80105913:	83 c4 10             	add    $0x10,%esp

  end_op();
80105916:	e8 91 dc ff ff       	call   801035ac <end_op>

  return 0;
8010591b:	b8 00 00 00 00       	mov    $0x0,%eax
80105920:	eb 48                	jmp    8010596a <sys_link+0x1a2>
    goto bad;
80105922:	90                   	nop

bad:
  ilock(ip);
80105923:	83 ec 0c             	sub    $0xc,%esp
80105926:	ff 75 f4             	push   -0xc(%ebp)
80105929:	e8 c4 c0 ff ff       	call   801019f2 <ilock>
8010592e:	83 c4 10             	add    $0x10,%esp
  ip->nlink--;
80105931:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105934:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105938:	83 e8 01             	sub    $0x1,%eax
8010593b:	89 c2                	mov    %eax,%edx
8010593d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105940:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
80105944:	83 ec 0c             	sub    $0xc,%esp
80105947:	ff 75 f4             	push   -0xc(%ebp)
8010594a:	e8 c6 be ff ff       	call   80101815 <iupdate>
8010594f:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80105952:	83 ec 0c             	sub    $0xc,%esp
80105955:	ff 75 f4             	push   -0xc(%ebp)
80105958:	e8 c6 c2 ff ff       	call   80101c23 <iunlockput>
8010595d:	83 c4 10             	add    $0x10,%esp
  end_op();
80105960:	e8 47 dc ff ff       	call   801035ac <end_op>
  return -1;
80105965:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010596a:	c9                   	leave
8010596b:	c3                   	ret

8010596c <isdirempty>:

// Is the directory dp empty except for "." and ".." ?
static int
isdirempty(struct inode *dp)
{
8010596c:	55                   	push   %ebp
8010596d:	89 e5                	mov    %esp,%ebp
8010596f:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;

  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80105972:	c7 45 f4 20 00 00 00 	movl   $0x20,-0xc(%ebp)
80105979:	eb 40                	jmp    801059bb <isdirempty+0x4f>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
8010597b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010597e:	6a 10                	push   $0x10
80105980:	50                   	push   %eax
80105981:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105984:	50                   	push   %eax
80105985:	ff 75 08             	push   0x8(%ebp)
80105988:	e8 51 c5 ff ff       	call   80101ede <readi>
8010598d:	83 c4 10             	add    $0x10,%esp
80105990:	83 f8 10             	cmp    $0x10,%eax
80105993:	74 0d                	je     801059a2 <isdirempty+0x36>
      panic("isdirempty: readi");
80105995:	83 ec 0c             	sub    $0xc,%esp
80105998:	68 18 ab 10 80       	push   $0x8010ab18
8010599d:	e8 07 ac ff ff       	call   801005a9 <panic>
    if(de.inum != 0)
801059a2:	0f b7 45 e4          	movzwl -0x1c(%ebp),%eax
801059a6:	66 85 c0             	test   %ax,%ax
801059a9:	74 07                	je     801059b2 <isdirempty+0x46>
      return 0;
801059ab:	b8 00 00 00 00       	mov    $0x0,%eax
801059b0:	eb 1b                	jmp    801059cd <isdirempty+0x61>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
801059b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801059b5:	83 c0 10             	add    $0x10,%eax
801059b8:	89 45 f4             	mov    %eax,-0xc(%ebp)
801059bb:	8b 45 08             	mov    0x8(%ebp),%eax
801059be:	8b 40 58             	mov    0x58(%eax),%eax
801059c1:	8b 55 f4             	mov    -0xc(%ebp),%edx
801059c4:	39 c2                	cmp    %eax,%edx
801059c6:	72 b3                	jb     8010597b <isdirempty+0xf>
  }
  return 1;
801059c8:	b8 01 00 00 00       	mov    $0x1,%eax
}
801059cd:	c9                   	leave
801059ce:	c3                   	ret

801059cf <sys_unlink>:

//PAGEBREAK!
int
sys_unlink(void)
{
801059cf:	55                   	push   %ebp
801059d0:	89 e5                	mov    %esp,%ebp
801059d2:	83 ec 38             	sub    $0x38,%esp
  struct inode *ip, *dp;
  struct dirent de;
  char name[DIRSIZ], *path;
  uint off;

  if(argstr(0, &path) < 0)
801059d5:	83 ec 08             	sub    $0x8,%esp
801059d8:	8d 45 cc             	lea    -0x34(%ebp),%eax
801059db:	50                   	push   %eax
801059dc:	6a 00                	push   $0x0
801059de:	e8 a2 fa ff ff       	call   80105485 <argstr>
801059e3:	83 c4 10             	add    $0x10,%esp
801059e6:	85 c0                	test   %eax,%eax
801059e8:	79 0a                	jns    801059f4 <sys_unlink+0x25>
    return -1;
801059ea:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801059ef:	e9 bf 01 00 00       	jmp    80105bb3 <sys_unlink+0x1e4>

  begin_op();
801059f4:	e8 27 db ff ff       	call   80103520 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
801059f9:	8b 45 cc             	mov    -0x34(%ebp),%eax
801059fc:	83 ec 08             	sub    $0x8,%esp
801059ff:	8d 55 d2             	lea    -0x2e(%ebp),%edx
80105a02:	52                   	push   %edx
80105a03:	50                   	push   %eax
80105a04:	e8 38 cb ff ff       	call   80102541 <nameiparent>
80105a09:	83 c4 10             	add    $0x10,%esp
80105a0c:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105a0f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105a13:	75 0f                	jne    80105a24 <sys_unlink+0x55>
    end_op();
80105a15:	e8 92 db ff ff       	call   801035ac <end_op>
    return -1;
80105a1a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a1f:	e9 8f 01 00 00       	jmp    80105bb3 <sys_unlink+0x1e4>
  }

  ilock(dp);
80105a24:	83 ec 0c             	sub    $0xc,%esp
80105a27:	ff 75 f4             	push   -0xc(%ebp)
80105a2a:	e8 c3 bf ff ff       	call   801019f2 <ilock>
80105a2f:	83 c4 10             	add    $0x10,%esp

  // Cannot unlink "." or "..".
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
80105a32:	83 ec 08             	sub    $0x8,%esp
80105a35:	68 2a ab 10 80       	push   $0x8010ab2a
80105a3a:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105a3d:	50                   	push   %eax
80105a3e:	e8 76 c7 ff ff       	call   801021b9 <namecmp>
80105a43:	83 c4 10             	add    $0x10,%esp
80105a46:	85 c0                	test   %eax,%eax
80105a48:	0f 84 49 01 00 00    	je     80105b97 <sys_unlink+0x1c8>
80105a4e:	83 ec 08             	sub    $0x8,%esp
80105a51:	68 2c ab 10 80       	push   $0x8010ab2c
80105a56:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105a59:	50                   	push   %eax
80105a5a:	e8 5a c7 ff ff       	call   801021b9 <namecmp>
80105a5f:	83 c4 10             	add    $0x10,%esp
80105a62:	85 c0                	test   %eax,%eax
80105a64:	0f 84 2d 01 00 00    	je     80105b97 <sys_unlink+0x1c8>
    goto bad;

  if((ip = dirlookup(dp, name, &off)) == 0)
80105a6a:	83 ec 04             	sub    $0x4,%esp
80105a6d:	8d 45 c8             	lea    -0x38(%ebp),%eax
80105a70:	50                   	push   %eax
80105a71:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105a74:	50                   	push   %eax
80105a75:	ff 75 f4             	push   -0xc(%ebp)
80105a78:	e8 57 c7 ff ff       	call   801021d4 <dirlookup>
80105a7d:	83 c4 10             	add    $0x10,%esp
80105a80:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105a83:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105a87:	0f 84 0d 01 00 00    	je     80105b9a <sys_unlink+0x1cb>
    goto bad;
  ilock(ip);
80105a8d:	83 ec 0c             	sub    $0xc,%esp
80105a90:	ff 75 f0             	push   -0x10(%ebp)
80105a93:	e8 5a bf ff ff       	call   801019f2 <ilock>
80105a98:	83 c4 10             	add    $0x10,%esp

  if(ip->nlink < 1)
80105a9b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a9e:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105aa2:	66 85 c0             	test   %ax,%ax
80105aa5:	7f 0d                	jg     80105ab4 <sys_unlink+0xe5>
    panic("unlink: nlink < 1");
80105aa7:	83 ec 0c             	sub    $0xc,%esp
80105aaa:	68 2f ab 10 80       	push   $0x8010ab2f
80105aaf:	e8 f5 aa ff ff       	call   801005a9 <panic>
  if(ip->type == T_DIR && !isdirempty(ip)){
80105ab4:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ab7:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105abb:	66 83 f8 01          	cmp    $0x1,%ax
80105abf:	75 25                	jne    80105ae6 <sys_unlink+0x117>
80105ac1:	83 ec 0c             	sub    $0xc,%esp
80105ac4:	ff 75 f0             	push   -0x10(%ebp)
80105ac7:	e8 a0 fe ff ff       	call   8010596c <isdirempty>
80105acc:	83 c4 10             	add    $0x10,%esp
80105acf:	85 c0                	test   %eax,%eax
80105ad1:	75 13                	jne    80105ae6 <sys_unlink+0x117>
    iunlockput(ip);
80105ad3:	83 ec 0c             	sub    $0xc,%esp
80105ad6:	ff 75 f0             	push   -0x10(%ebp)
80105ad9:	e8 45 c1 ff ff       	call   80101c23 <iunlockput>
80105ade:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105ae1:	e9 b5 00 00 00       	jmp    80105b9b <sys_unlink+0x1cc>
  }

  memset(&de, 0, sizeof(de));
80105ae6:	83 ec 04             	sub    $0x4,%esp
80105ae9:	6a 10                	push   $0x10
80105aeb:	6a 00                	push   $0x0
80105aed:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105af0:	50                   	push   %eax
80105af1:	e8 cf f5 ff ff       	call   801050c5 <memset>
80105af6:	83 c4 10             	add    $0x10,%esp
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105af9:	8b 45 c8             	mov    -0x38(%ebp),%eax
80105afc:	6a 10                	push   $0x10
80105afe:	50                   	push   %eax
80105aff:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105b02:	50                   	push   %eax
80105b03:	ff 75 f4             	push   -0xc(%ebp)
80105b06:	e8 28 c5 ff ff       	call   80102033 <writei>
80105b0b:	83 c4 10             	add    $0x10,%esp
80105b0e:	83 f8 10             	cmp    $0x10,%eax
80105b11:	74 0d                	je     80105b20 <sys_unlink+0x151>
    panic("unlink: writei");
80105b13:	83 ec 0c             	sub    $0xc,%esp
80105b16:	68 41 ab 10 80       	push   $0x8010ab41
80105b1b:	e8 89 aa ff ff       	call   801005a9 <panic>
  if(ip->type == T_DIR){
80105b20:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b23:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105b27:	66 83 f8 01          	cmp    $0x1,%ax
80105b2b:	75 21                	jne    80105b4e <sys_unlink+0x17f>
    dp->nlink--;
80105b2d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105b30:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105b34:	83 e8 01             	sub    $0x1,%eax
80105b37:	89 c2                	mov    %eax,%edx
80105b39:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105b3c:	66 89 50 56          	mov    %dx,0x56(%eax)
    iupdate(dp);
80105b40:	83 ec 0c             	sub    $0xc,%esp
80105b43:	ff 75 f4             	push   -0xc(%ebp)
80105b46:	e8 ca bc ff ff       	call   80101815 <iupdate>
80105b4b:	83 c4 10             	add    $0x10,%esp
  }
  iunlockput(dp);
80105b4e:	83 ec 0c             	sub    $0xc,%esp
80105b51:	ff 75 f4             	push   -0xc(%ebp)
80105b54:	e8 ca c0 ff ff       	call   80101c23 <iunlockput>
80105b59:	83 c4 10             	add    $0x10,%esp

  ip->nlink--;
80105b5c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b5f:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105b63:	83 e8 01             	sub    $0x1,%eax
80105b66:	89 c2                	mov    %eax,%edx
80105b68:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b6b:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
80105b6f:	83 ec 0c             	sub    $0xc,%esp
80105b72:	ff 75 f0             	push   -0x10(%ebp)
80105b75:	e8 9b bc ff ff       	call   80101815 <iupdate>
80105b7a:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80105b7d:	83 ec 0c             	sub    $0xc,%esp
80105b80:	ff 75 f0             	push   -0x10(%ebp)
80105b83:	e8 9b c0 ff ff       	call   80101c23 <iunlockput>
80105b88:	83 c4 10             	add    $0x10,%esp

  end_op();
80105b8b:	e8 1c da ff ff       	call   801035ac <end_op>

  return 0;
80105b90:	b8 00 00 00 00       	mov    $0x0,%eax
80105b95:	eb 1c                	jmp    80105bb3 <sys_unlink+0x1e4>
    goto bad;
80105b97:	90                   	nop
80105b98:	eb 01                	jmp    80105b9b <sys_unlink+0x1cc>
    goto bad;
80105b9a:	90                   	nop

bad:
  iunlockput(dp);
80105b9b:	83 ec 0c             	sub    $0xc,%esp
80105b9e:	ff 75 f4             	push   -0xc(%ebp)
80105ba1:	e8 7d c0 ff ff       	call   80101c23 <iunlockput>
80105ba6:	83 c4 10             	add    $0x10,%esp
  end_op();
80105ba9:	e8 fe d9 ff ff       	call   801035ac <end_op>
  return -1;
80105bae:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105bb3:	c9                   	leave
80105bb4:	c3                   	ret

80105bb5 <create>:

static struct inode*
create(char *path, short type, short major, short minor)
{
80105bb5:	55                   	push   %ebp
80105bb6:	89 e5                	mov    %esp,%ebp
80105bb8:	83 ec 38             	sub    $0x38,%esp
80105bbb:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80105bbe:	8b 55 10             	mov    0x10(%ebp),%edx
80105bc1:	8b 45 14             	mov    0x14(%ebp),%eax
80105bc4:	66 89 4d d4          	mov    %cx,-0x2c(%ebp)
80105bc8:	66 89 55 d0          	mov    %dx,-0x30(%ebp)
80105bcc:	66 89 45 cc          	mov    %ax,-0x34(%ebp)
  uint off;
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
80105bd0:	83 ec 08             	sub    $0x8,%esp
80105bd3:	8d 45 de             	lea    -0x22(%ebp),%eax
80105bd6:	50                   	push   %eax
80105bd7:	ff 75 08             	push   0x8(%ebp)
80105bda:	e8 62 c9 ff ff       	call   80102541 <nameiparent>
80105bdf:	83 c4 10             	add    $0x10,%esp
80105be2:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105be5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105be9:	75 0a                	jne    80105bf5 <create+0x40>
    return 0;
80105beb:	b8 00 00 00 00       	mov    $0x0,%eax
80105bf0:	e9 90 01 00 00       	jmp    80105d85 <create+0x1d0>
  ilock(dp);
80105bf5:	83 ec 0c             	sub    $0xc,%esp
80105bf8:	ff 75 f4             	push   -0xc(%ebp)
80105bfb:	e8 f2 bd ff ff       	call   801019f2 <ilock>
80105c00:	83 c4 10             	add    $0x10,%esp

  if((ip = dirlookup(dp, name, &off)) != 0){
80105c03:	83 ec 04             	sub    $0x4,%esp
80105c06:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105c09:	50                   	push   %eax
80105c0a:	8d 45 de             	lea    -0x22(%ebp),%eax
80105c0d:	50                   	push   %eax
80105c0e:	ff 75 f4             	push   -0xc(%ebp)
80105c11:	e8 be c5 ff ff       	call   801021d4 <dirlookup>
80105c16:	83 c4 10             	add    $0x10,%esp
80105c19:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105c1c:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105c20:	74 50                	je     80105c72 <create+0xbd>
    iunlockput(dp);
80105c22:	83 ec 0c             	sub    $0xc,%esp
80105c25:	ff 75 f4             	push   -0xc(%ebp)
80105c28:	e8 f6 bf ff ff       	call   80101c23 <iunlockput>
80105c2d:	83 c4 10             	add    $0x10,%esp
    ilock(ip);
80105c30:	83 ec 0c             	sub    $0xc,%esp
80105c33:	ff 75 f0             	push   -0x10(%ebp)
80105c36:	e8 b7 bd ff ff       	call   801019f2 <ilock>
80105c3b:	83 c4 10             	add    $0x10,%esp
    if(type == T_FILE && ip->type == T_FILE)
80105c3e:	66 83 7d d4 02       	cmpw   $0x2,-0x2c(%ebp)
80105c43:	75 15                	jne    80105c5a <create+0xa5>
80105c45:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c48:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105c4c:	66 83 f8 02          	cmp    $0x2,%ax
80105c50:	75 08                	jne    80105c5a <create+0xa5>
      return ip;
80105c52:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c55:	e9 2b 01 00 00       	jmp    80105d85 <create+0x1d0>
    iunlockput(ip);
80105c5a:	83 ec 0c             	sub    $0xc,%esp
80105c5d:	ff 75 f0             	push   -0x10(%ebp)
80105c60:	e8 be bf ff ff       	call   80101c23 <iunlockput>
80105c65:	83 c4 10             	add    $0x10,%esp
    return 0;
80105c68:	b8 00 00 00 00       	mov    $0x0,%eax
80105c6d:	e9 13 01 00 00       	jmp    80105d85 <create+0x1d0>
  }

  if((ip = ialloc(dp->dev, type)) == 0)
80105c72:	0f bf 55 d4          	movswl -0x2c(%ebp),%edx
80105c76:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105c79:	8b 00                	mov    (%eax),%eax
80105c7b:	83 ec 08             	sub    $0x8,%esp
80105c7e:	52                   	push   %edx
80105c7f:	50                   	push   %eax
80105c80:	e8 ba ba ff ff       	call   8010173f <ialloc>
80105c85:	83 c4 10             	add    $0x10,%esp
80105c88:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105c8b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105c8f:	75 0d                	jne    80105c9e <create+0xe9>
    panic("create: ialloc");
80105c91:	83 ec 0c             	sub    $0xc,%esp
80105c94:	68 50 ab 10 80       	push   $0x8010ab50
80105c99:	e8 0b a9 ff ff       	call   801005a9 <panic>

  ilock(ip);
80105c9e:	83 ec 0c             	sub    $0xc,%esp
80105ca1:	ff 75 f0             	push   -0x10(%ebp)
80105ca4:	e8 49 bd ff ff       	call   801019f2 <ilock>
80105ca9:	83 c4 10             	add    $0x10,%esp
  ip->major = major;
80105cac:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105caf:	0f b7 55 d0          	movzwl -0x30(%ebp),%edx
80105cb3:	66 89 50 52          	mov    %dx,0x52(%eax)
  ip->minor = minor;
80105cb7:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105cba:	0f b7 55 cc          	movzwl -0x34(%ebp),%edx
80105cbe:	66 89 50 54          	mov    %dx,0x54(%eax)
  ip->nlink = 1;
80105cc2:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105cc5:	66 c7 40 56 01 00    	movw   $0x1,0x56(%eax)
  iupdate(ip);
80105ccb:	83 ec 0c             	sub    $0xc,%esp
80105cce:	ff 75 f0             	push   -0x10(%ebp)
80105cd1:	e8 3f bb ff ff       	call   80101815 <iupdate>
80105cd6:	83 c4 10             	add    $0x10,%esp

  if(type == T_DIR){  // Create . and .. entries.
80105cd9:	66 83 7d d4 01       	cmpw   $0x1,-0x2c(%ebp)
80105cde:	75 6a                	jne    80105d4a <create+0x195>
    dp->nlink++;  // for ".."
80105ce0:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105ce3:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105ce7:	83 c0 01             	add    $0x1,%eax
80105cea:	89 c2                	mov    %eax,%edx
80105cec:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105cef:	66 89 50 56          	mov    %dx,0x56(%eax)
    iupdate(dp);
80105cf3:	83 ec 0c             	sub    $0xc,%esp
80105cf6:	ff 75 f4             	push   -0xc(%ebp)
80105cf9:	e8 17 bb ff ff       	call   80101815 <iupdate>
80105cfe:	83 c4 10             	add    $0x10,%esp
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
80105d01:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d04:	8b 40 04             	mov    0x4(%eax),%eax
80105d07:	83 ec 04             	sub    $0x4,%esp
80105d0a:	50                   	push   %eax
80105d0b:	68 2a ab 10 80       	push   $0x8010ab2a
80105d10:	ff 75 f0             	push   -0x10(%ebp)
80105d13:	e8 76 c5 ff ff       	call   8010228e <dirlink>
80105d18:	83 c4 10             	add    $0x10,%esp
80105d1b:	85 c0                	test   %eax,%eax
80105d1d:	78 1e                	js     80105d3d <create+0x188>
80105d1f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d22:	8b 40 04             	mov    0x4(%eax),%eax
80105d25:	83 ec 04             	sub    $0x4,%esp
80105d28:	50                   	push   %eax
80105d29:	68 2c ab 10 80       	push   $0x8010ab2c
80105d2e:	ff 75 f0             	push   -0x10(%ebp)
80105d31:	e8 58 c5 ff ff       	call   8010228e <dirlink>
80105d36:	83 c4 10             	add    $0x10,%esp
80105d39:	85 c0                	test   %eax,%eax
80105d3b:	79 0d                	jns    80105d4a <create+0x195>
      panic("create dots");
80105d3d:	83 ec 0c             	sub    $0xc,%esp
80105d40:	68 5f ab 10 80       	push   $0x8010ab5f
80105d45:	e8 5f a8 ff ff       	call   801005a9 <panic>
  }

  if(dirlink(dp, name, ip->inum) < 0)
80105d4a:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d4d:	8b 40 04             	mov    0x4(%eax),%eax
80105d50:	83 ec 04             	sub    $0x4,%esp
80105d53:	50                   	push   %eax
80105d54:	8d 45 de             	lea    -0x22(%ebp),%eax
80105d57:	50                   	push   %eax
80105d58:	ff 75 f4             	push   -0xc(%ebp)
80105d5b:	e8 2e c5 ff ff       	call   8010228e <dirlink>
80105d60:	83 c4 10             	add    $0x10,%esp
80105d63:	85 c0                	test   %eax,%eax
80105d65:	79 0d                	jns    80105d74 <create+0x1bf>
    panic("create: dirlink");
80105d67:	83 ec 0c             	sub    $0xc,%esp
80105d6a:	68 6b ab 10 80       	push   $0x8010ab6b
80105d6f:	e8 35 a8 ff ff       	call   801005a9 <panic>

  iunlockput(dp);
80105d74:	83 ec 0c             	sub    $0xc,%esp
80105d77:	ff 75 f4             	push   -0xc(%ebp)
80105d7a:	e8 a4 be ff ff       	call   80101c23 <iunlockput>
80105d7f:	83 c4 10             	add    $0x10,%esp

  return ip;
80105d82:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80105d85:	c9                   	leave
80105d86:	c3                   	ret

80105d87 <sys_open>:

int
sys_open(void)
{
80105d87:	55                   	push   %ebp
80105d88:	89 e5                	mov    %esp,%ebp
80105d8a:	83 ec 28             	sub    $0x28,%esp
  char *path;
  int fd, omode;
  struct file *f;
  struct inode *ip;

  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
80105d8d:	83 ec 08             	sub    $0x8,%esp
80105d90:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105d93:	50                   	push   %eax
80105d94:	6a 00                	push   $0x0
80105d96:	e8 ea f6 ff ff       	call   80105485 <argstr>
80105d9b:	83 c4 10             	add    $0x10,%esp
80105d9e:	85 c0                	test   %eax,%eax
80105da0:	78 15                	js     80105db7 <sys_open+0x30>
80105da2:	83 ec 08             	sub    $0x8,%esp
80105da5:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105da8:	50                   	push   %eax
80105da9:	6a 01                	push   $0x1
80105dab:	e8 40 f6 ff ff       	call   801053f0 <argint>
80105db0:	83 c4 10             	add    $0x10,%esp
80105db3:	85 c0                	test   %eax,%eax
80105db5:	79 0a                	jns    80105dc1 <sys_open+0x3a>
    return -1;
80105db7:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105dbc:	e9 61 01 00 00       	jmp    80105f22 <sys_open+0x19b>

  begin_op();
80105dc1:	e8 5a d7 ff ff       	call   80103520 <begin_op>

  if(omode & O_CREATE){
80105dc6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105dc9:	25 00 02 00 00       	and    $0x200,%eax
80105dce:	85 c0                	test   %eax,%eax
80105dd0:	74 2a                	je     80105dfc <sys_open+0x75>
    ip = create(path, T_FILE, 0, 0);
80105dd2:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105dd5:	6a 00                	push   $0x0
80105dd7:	6a 00                	push   $0x0
80105dd9:	6a 02                	push   $0x2
80105ddb:	50                   	push   %eax
80105ddc:	e8 d4 fd ff ff       	call   80105bb5 <create>
80105de1:	83 c4 10             	add    $0x10,%esp
80105de4:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(ip == 0){
80105de7:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105deb:	75 75                	jne    80105e62 <sys_open+0xdb>
      end_op();
80105ded:	e8 ba d7 ff ff       	call   801035ac <end_op>
      return -1;
80105df2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105df7:	e9 26 01 00 00       	jmp    80105f22 <sys_open+0x19b>
    }
  } else {
    if((ip = namei(path)) == 0){
80105dfc:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105dff:	83 ec 0c             	sub    $0xc,%esp
80105e02:	50                   	push   %eax
80105e03:	e8 1d c7 ff ff       	call   80102525 <namei>
80105e08:	83 c4 10             	add    $0x10,%esp
80105e0b:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105e0e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105e12:	75 0f                	jne    80105e23 <sys_open+0x9c>
      end_op();
80105e14:	e8 93 d7 ff ff       	call   801035ac <end_op>
      return -1;
80105e19:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e1e:	e9 ff 00 00 00       	jmp    80105f22 <sys_open+0x19b>
    }
    ilock(ip);
80105e23:	83 ec 0c             	sub    $0xc,%esp
80105e26:	ff 75 f4             	push   -0xc(%ebp)
80105e29:	e8 c4 bb ff ff       	call   801019f2 <ilock>
80105e2e:	83 c4 10             	add    $0x10,%esp
    if(ip->type == T_DIR && omode != O_RDONLY){
80105e31:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e34:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105e38:	66 83 f8 01          	cmp    $0x1,%ax
80105e3c:	75 24                	jne    80105e62 <sys_open+0xdb>
80105e3e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105e41:	85 c0                	test   %eax,%eax
80105e43:	74 1d                	je     80105e62 <sys_open+0xdb>
      iunlockput(ip);
80105e45:	83 ec 0c             	sub    $0xc,%esp
80105e48:	ff 75 f4             	push   -0xc(%ebp)
80105e4b:	e8 d3 bd ff ff       	call   80101c23 <iunlockput>
80105e50:	83 c4 10             	add    $0x10,%esp
      end_op();
80105e53:	e8 54 d7 ff ff       	call   801035ac <end_op>
      return -1;
80105e58:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e5d:	e9 c0 00 00 00       	jmp    80105f22 <sys_open+0x19b>
    }
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
80105e62:	e8 80 b1 ff ff       	call   80100fe7 <filealloc>
80105e67:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105e6a:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105e6e:	74 17                	je     80105e87 <sys_open+0x100>
80105e70:	83 ec 0c             	sub    $0xc,%esp
80105e73:	ff 75 f0             	push   -0x10(%ebp)
80105e76:	e8 33 f7 ff ff       	call   801055ae <fdalloc>
80105e7b:	83 c4 10             	add    $0x10,%esp
80105e7e:	89 45 ec             	mov    %eax,-0x14(%ebp)
80105e81:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80105e85:	79 2e                	jns    80105eb5 <sys_open+0x12e>
    if(f)
80105e87:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105e8b:	74 0e                	je     80105e9b <sys_open+0x114>
      fileclose(f);
80105e8d:	83 ec 0c             	sub    $0xc,%esp
80105e90:	ff 75 f0             	push   -0x10(%ebp)
80105e93:	e8 0d b2 ff ff       	call   801010a5 <fileclose>
80105e98:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
80105e9b:	83 ec 0c             	sub    $0xc,%esp
80105e9e:	ff 75 f4             	push   -0xc(%ebp)
80105ea1:	e8 7d bd ff ff       	call   80101c23 <iunlockput>
80105ea6:	83 c4 10             	add    $0x10,%esp
    end_op();
80105ea9:	e8 fe d6 ff ff       	call   801035ac <end_op>
    return -1;
80105eae:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105eb3:	eb 6d                	jmp    80105f22 <sys_open+0x19b>
  }
  iunlock(ip);
80105eb5:	83 ec 0c             	sub    $0xc,%esp
80105eb8:	ff 75 f4             	push   -0xc(%ebp)
80105ebb:	e8 45 bc ff ff       	call   80101b05 <iunlock>
80105ec0:	83 c4 10             	add    $0x10,%esp
  end_op();
80105ec3:	e8 e4 d6 ff ff       	call   801035ac <end_op>

  f->type = FD_INODE;
80105ec8:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ecb:	c7 00 02 00 00 00    	movl   $0x2,(%eax)
  f->ip = ip;
80105ed1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ed4:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105ed7:	89 50 10             	mov    %edx,0x10(%eax)
  f->off = 0;
80105eda:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105edd:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  f->readable = !(omode & O_WRONLY);
80105ee4:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105ee7:	83 e0 01             	and    $0x1,%eax
80105eea:	85 c0                	test   %eax,%eax
80105eec:	0f 94 c0             	sete   %al
80105eef:	89 c2                	mov    %eax,%edx
80105ef1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ef4:	88 50 08             	mov    %dl,0x8(%eax)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
80105ef7:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105efa:	83 e0 01             	and    $0x1,%eax
80105efd:	85 c0                	test   %eax,%eax
80105eff:	75 0a                	jne    80105f0b <sys_open+0x184>
80105f01:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105f04:	83 e0 02             	and    $0x2,%eax
80105f07:	85 c0                	test   %eax,%eax
80105f09:	74 07                	je     80105f12 <sys_open+0x18b>
80105f0b:	b8 01 00 00 00       	mov    $0x1,%eax
80105f10:	eb 05                	jmp    80105f17 <sys_open+0x190>
80105f12:	b8 00 00 00 00       	mov    $0x0,%eax
80105f17:	89 c2                	mov    %eax,%edx
80105f19:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f1c:	88 50 09             	mov    %dl,0x9(%eax)
  return fd;
80105f1f:	8b 45 ec             	mov    -0x14(%ebp),%eax
}
80105f22:	c9                   	leave
80105f23:	c3                   	ret

80105f24 <sys_mkdir>:

int
sys_mkdir(void)
{
80105f24:	55                   	push   %ebp
80105f25:	89 e5                	mov    %esp,%ebp
80105f27:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
80105f2a:	e8 f1 d5 ff ff       	call   80103520 <begin_op>
  if(argstr(0, &path) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
80105f2f:	83 ec 08             	sub    $0x8,%esp
80105f32:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105f35:	50                   	push   %eax
80105f36:	6a 00                	push   $0x0
80105f38:	e8 48 f5 ff ff       	call   80105485 <argstr>
80105f3d:	83 c4 10             	add    $0x10,%esp
80105f40:	85 c0                	test   %eax,%eax
80105f42:	78 1b                	js     80105f5f <sys_mkdir+0x3b>
80105f44:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f47:	6a 00                	push   $0x0
80105f49:	6a 00                	push   $0x0
80105f4b:	6a 01                	push   $0x1
80105f4d:	50                   	push   %eax
80105f4e:	e8 62 fc ff ff       	call   80105bb5 <create>
80105f53:	83 c4 10             	add    $0x10,%esp
80105f56:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105f59:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105f5d:	75 0c                	jne    80105f6b <sys_mkdir+0x47>
    end_op();
80105f5f:	e8 48 d6 ff ff       	call   801035ac <end_op>
    return -1;
80105f64:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105f69:	eb 18                	jmp    80105f83 <sys_mkdir+0x5f>
  }
  iunlockput(ip);
80105f6b:	83 ec 0c             	sub    $0xc,%esp
80105f6e:	ff 75 f4             	push   -0xc(%ebp)
80105f71:	e8 ad bc ff ff       	call   80101c23 <iunlockput>
80105f76:	83 c4 10             	add    $0x10,%esp
  end_op();
80105f79:	e8 2e d6 ff ff       	call   801035ac <end_op>
  return 0;
80105f7e:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105f83:	c9                   	leave
80105f84:	c3                   	ret

80105f85 <sys_mknod>:

int
sys_mknod(void)
{
80105f85:	55                   	push   %ebp
80105f86:	89 e5                	mov    %esp,%ebp
80105f88:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip;
  char *path;
  int major, minor;

  begin_op();
80105f8b:	e8 90 d5 ff ff       	call   80103520 <begin_op>
  if((argstr(0, &path)) < 0 ||
80105f90:	83 ec 08             	sub    $0x8,%esp
80105f93:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105f96:	50                   	push   %eax
80105f97:	6a 00                	push   $0x0
80105f99:	e8 e7 f4 ff ff       	call   80105485 <argstr>
80105f9e:	83 c4 10             	add    $0x10,%esp
80105fa1:	85 c0                	test   %eax,%eax
80105fa3:	78 4f                	js     80105ff4 <sys_mknod+0x6f>
     argint(1, &major) < 0 ||
80105fa5:	83 ec 08             	sub    $0x8,%esp
80105fa8:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105fab:	50                   	push   %eax
80105fac:	6a 01                	push   $0x1
80105fae:	e8 3d f4 ff ff       	call   801053f0 <argint>
80105fb3:	83 c4 10             	add    $0x10,%esp
  if((argstr(0, &path)) < 0 ||
80105fb6:	85 c0                	test   %eax,%eax
80105fb8:	78 3a                	js     80105ff4 <sys_mknod+0x6f>
     argint(2, &minor) < 0 ||
80105fba:	83 ec 08             	sub    $0x8,%esp
80105fbd:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105fc0:	50                   	push   %eax
80105fc1:	6a 02                	push   $0x2
80105fc3:	e8 28 f4 ff ff       	call   801053f0 <argint>
80105fc8:	83 c4 10             	add    $0x10,%esp
     argint(1, &major) < 0 ||
80105fcb:	85 c0                	test   %eax,%eax
80105fcd:	78 25                	js     80105ff4 <sys_mknod+0x6f>
     (ip = create(path, T_DEV, major, minor)) == 0){
80105fcf:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105fd2:	0f bf c8             	movswl %ax,%ecx
80105fd5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80105fd8:	0f bf d0             	movswl %ax,%edx
80105fdb:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105fde:	51                   	push   %ecx
80105fdf:	52                   	push   %edx
80105fe0:	6a 03                	push   $0x3
80105fe2:	50                   	push   %eax
80105fe3:	e8 cd fb ff ff       	call   80105bb5 <create>
80105fe8:	83 c4 10             	add    $0x10,%esp
80105feb:	89 45 f4             	mov    %eax,-0xc(%ebp)
     argint(2, &minor) < 0 ||
80105fee:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105ff2:	75 0c                	jne    80106000 <sys_mknod+0x7b>
    end_op();
80105ff4:	e8 b3 d5 ff ff       	call   801035ac <end_op>
    return -1;
80105ff9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ffe:	eb 18                	jmp    80106018 <sys_mknod+0x93>
  }
  iunlockput(ip);
80106000:	83 ec 0c             	sub    $0xc,%esp
80106003:	ff 75 f4             	push   -0xc(%ebp)
80106006:	e8 18 bc ff ff       	call   80101c23 <iunlockput>
8010600b:	83 c4 10             	add    $0x10,%esp
  end_op();
8010600e:	e8 99 d5 ff ff       	call   801035ac <end_op>
  return 0;
80106013:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106018:	c9                   	leave
80106019:	c3                   	ret

8010601a <sys_chdir>:

int
sys_chdir(void)
{
8010601a:	55                   	push   %ebp
8010601b:	89 e5                	mov    %esp,%ebp
8010601d:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;
  struct proc *curproc = myproc();
80106020:	e8 ed de ff ff       	call   80103f12 <myproc>
80106025:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  begin_op();
80106028:	e8 f3 d4 ff ff       	call   80103520 <begin_op>
  if(argstr(0, &path) < 0 || (ip = namei(path)) == 0){
8010602d:	83 ec 08             	sub    $0x8,%esp
80106030:	8d 45 ec             	lea    -0x14(%ebp),%eax
80106033:	50                   	push   %eax
80106034:	6a 00                	push   $0x0
80106036:	e8 4a f4 ff ff       	call   80105485 <argstr>
8010603b:	83 c4 10             	add    $0x10,%esp
8010603e:	85 c0                	test   %eax,%eax
80106040:	78 18                	js     8010605a <sys_chdir+0x40>
80106042:	8b 45 ec             	mov    -0x14(%ebp),%eax
80106045:	83 ec 0c             	sub    $0xc,%esp
80106048:	50                   	push   %eax
80106049:	e8 d7 c4 ff ff       	call   80102525 <namei>
8010604e:	83 c4 10             	add    $0x10,%esp
80106051:	89 45 f0             	mov    %eax,-0x10(%ebp)
80106054:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80106058:	75 0c                	jne    80106066 <sys_chdir+0x4c>
    end_op();
8010605a:	e8 4d d5 ff ff       	call   801035ac <end_op>
    return -1;
8010605f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106064:	eb 68                	jmp    801060ce <sys_chdir+0xb4>
  }
  ilock(ip);
80106066:	83 ec 0c             	sub    $0xc,%esp
80106069:	ff 75 f0             	push   -0x10(%ebp)
8010606c:	e8 81 b9 ff ff       	call   801019f2 <ilock>
80106071:	83 c4 10             	add    $0x10,%esp
  if(ip->type != T_DIR){
80106074:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106077:	0f b7 40 50          	movzwl 0x50(%eax),%eax
8010607b:	66 83 f8 01          	cmp    $0x1,%ax
8010607f:	74 1a                	je     8010609b <sys_chdir+0x81>
    iunlockput(ip);
80106081:	83 ec 0c             	sub    $0xc,%esp
80106084:	ff 75 f0             	push   -0x10(%ebp)
80106087:	e8 97 bb ff ff       	call   80101c23 <iunlockput>
8010608c:	83 c4 10             	add    $0x10,%esp
    end_op();
8010608f:	e8 18 d5 ff ff       	call   801035ac <end_op>
    return -1;
80106094:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106099:	eb 33                	jmp    801060ce <sys_chdir+0xb4>
  }
  iunlock(ip);
8010609b:	83 ec 0c             	sub    $0xc,%esp
8010609e:	ff 75 f0             	push   -0x10(%ebp)
801060a1:	e8 5f ba ff ff       	call   80101b05 <iunlock>
801060a6:	83 c4 10             	add    $0x10,%esp
  iput(curproc->cwd);
801060a9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801060ac:	8b 40 68             	mov    0x68(%eax),%eax
801060af:	83 ec 0c             	sub    $0xc,%esp
801060b2:	50                   	push   %eax
801060b3:	e8 9b ba ff ff       	call   80101b53 <iput>
801060b8:	83 c4 10             	add    $0x10,%esp
  end_op();
801060bb:	e8 ec d4 ff ff       	call   801035ac <end_op>
  curproc->cwd = ip;
801060c0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801060c3:	8b 55 f0             	mov    -0x10(%ebp),%edx
801060c6:	89 50 68             	mov    %edx,0x68(%eax)
  return 0;
801060c9:	b8 00 00 00 00       	mov    $0x0,%eax
}
801060ce:	c9                   	leave
801060cf:	c3                   	ret

801060d0 <sys_exec>:

int
sys_exec(void)
{
801060d0:	55                   	push   %ebp
801060d1:	89 e5                	mov    %esp,%ebp
801060d3:	81 ec 98 00 00 00    	sub    $0x98,%esp
  char *path, *argv[MAXARG];
  int i;
  uint uargv, uarg;

  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
801060d9:	83 ec 08             	sub    $0x8,%esp
801060dc:	8d 45 f0             	lea    -0x10(%ebp),%eax
801060df:	50                   	push   %eax
801060e0:	6a 00                	push   $0x0
801060e2:	e8 9e f3 ff ff       	call   80105485 <argstr>
801060e7:	83 c4 10             	add    $0x10,%esp
801060ea:	85 c0                	test   %eax,%eax
801060ec:	78 18                	js     80106106 <sys_exec+0x36>
801060ee:	83 ec 08             	sub    $0x8,%esp
801060f1:	8d 85 6c ff ff ff    	lea    -0x94(%ebp),%eax
801060f7:	50                   	push   %eax
801060f8:	6a 01                	push   $0x1
801060fa:	e8 f1 f2 ff ff       	call   801053f0 <argint>
801060ff:	83 c4 10             	add    $0x10,%esp
80106102:	85 c0                	test   %eax,%eax
80106104:	79 0a                	jns    80106110 <sys_exec+0x40>
    return -1;
80106106:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010610b:	e9 c6 00 00 00       	jmp    801061d6 <sys_exec+0x106>
  }
  memset(argv, 0, sizeof(argv));
80106110:	83 ec 04             	sub    $0x4,%esp
80106113:	68 80 00 00 00       	push   $0x80
80106118:	6a 00                	push   $0x0
8010611a:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
80106120:	50                   	push   %eax
80106121:	e8 9f ef ff ff       	call   801050c5 <memset>
80106126:	83 c4 10             	add    $0x10,%esp
  for(i=0;; i++){
80106129:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    if(i >= NELEM(argv))
80106130:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106133:	83 f8 1f             	cmp    $0x1f,%eax
80106136:	76 0a                	jbe    80106142 <sys_exec+0x72>
      return -1;
80106138:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010613d:	e9 94 00 00 00       	jmp    801061d6 <sys_exec+0x106>
    if(fetchint(uargv+4*i, (int*)&uarg) < 0)
80106142:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106145:	c1 e0 02             	shl    $0x2,%eax
80106148:	89 c2                	mov    %eax,%edx
8010614a:	8b 85 6c ff ff ff    	mov    -0x94(%ebp),%eax
80106150:	01 c2                	add    %eax,%edx
80106152:	83 ec 08             	sub    $0x8,%esp
80106155:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
8010615b:	50                   	push   %eax
8010615c:	52                   	push   %edx
8010615d:	e8 ed f1 ff ff       	call   8010534f <fetchint>
80106162:	83 c4 10             	add    $0x10,%esp
80106165:	85 c0                	test   %eax,%eax
80106167:	79 07                	jns    80106170 <sys_exec+0xa0>
      return -1;
80106169:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010616e:	eb 66                	jmp    801061d6 <sys_exec+0x106>
    if(uarg == 0){
80106170:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
80106176:	85 c0                	test   %eax,%eax
80106178:	75 27                	jne    801061a1 <sys_exec+0xd1>
      argv[i] = 0;
8010617a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010617d:	c7 84 85 70 ff ff ff 	movl   $0x0,-0x90(%ebp,%eax,4)
80106184:	00 00 00 00 
      break;
80106188:	90                   	nop
    }
    if(fetchstr(uarg, &argv[i]) < 0)
      return -1;
  }
  return exec(path, argv);
80106189:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010618c:	83 ec 08             	sub    $0x8,%esp
8010618f:	8d 95 70 ff ff ff    	lea    -0x90(%ebp),%edx
80106195:	52                   	push   %edx
80106196:	50                   	push   %eax
80106197:	e8 ee a9 ff ff       	call   80100b8a <exec>
8010619c:	83 c4 10             	add    $0x10,%esp
8010619f:	eb 35                	jmp    801061d6 <sys_exec+0x106>
    if(fetchstr(uarg, &argv[i]) < 0)
801061a1:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
801061a7:	8b 55 f4             	mov    -0xc(%ebp),%edx
801061aa:	c1 e2 02             	shl    $0x2,%edx
801061ad:	01 c2                	add    %eax,%edx
801061af:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
801061b5:	83 ec 08             	sub    $0x8,%esp
801061b8:	52                   	push   %edx
801061b9:	50                   	push   %eax
801061ba:	e8 cf f1 ff ff       	call   8010538e <fetchstr>
801061bf:	83 c4 10             	add    $0x10,%esp
801061c2:	85 c0                	test   %eax,%eax
801061c4:	79 07                	jns    801061cd <sys_exec+0xfd>
      return -1;
801061c6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801061cb:	eb 09                	jmp    801061d6 <sys_exec+0x106>
  for(i=0;; i++){
801061cd:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    if(i >= NELEM(argv))
801061d1:	e9 5a ff ff ff       	jmp    80106130 <sys_exec+0x60>
}
801061d6:	c9                   	leave
801061d7:	c3                   	ret

801061d8 <sys_pipe>:

int
sys_pipe(void)
{
801061d8:	55                   	push   %ebp
801061d9:	89 e5                	mov    %esp,%ebp
801061db:	83 ec 28             	sub    $0x28,%esp
  int *fd;
  struct file *rf, *wf;
  int fd0, fd1;

  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
801061de:	83 ec 04             	sub    $0x4,%esp
801061e1:	6a 08                	push   $0x8
801061e3:	8d 45 ec             	lea    -0x14(%ebp),%eax
801061e6:	50                   	push   %eax
801061e7:	6a 00                	push   $0x0
801061e9:	e8 2f f2 ff ff       	call   8010541d <argptr>
801061ee:	83 c4 10             	add    $0x10,%esp
801061f1:	85 c0                	test   %eax,%eax
801061f3:	79 0a                	jns    801061ff <sys_pipe+0x27>
    return -1;
801061f5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801061fa:	e9 ae 00 00 00       	jmp    801062ad <sys_pipe+0xd5>
  if(pipealloc(&rf, &wf) < 0)
801061ff:	83 ec 08             	sub    $0x8,%esp
80106202:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80106205:	50                   	push   %eax
80106206:	8d 45 e8             	lea    -0x18(%ebp),%eax
80106209:	50                   	push   %eax
8010620a:	e8 40 d8 ff ff       	call   80103a4f <pipealloc>
8010620f:	83 c4 10             	add    $0x10,%esp
80106212:	85 c0                	test   %eax,%eax
80106214:	79 0a                	jns    80106220 <sys_pipe+0x48>
    return -1;
80106216:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010621b:	e9 8d 00 00 00       	jmp    801062ad <sys_pipe+0xd5>
  fd0 = -1;
80106220:	c7 45 f4 ff ff ff ff 	movl   $0xffffffff,-0xc(%ebp)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
80106227:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010622a:	83 ec 0c             	sub    $0xc,%esp
8010622d:	50                   	push   %eax
8010622e:	e8 7b f3 ff ff       	call   801055ae <fdalloc>
80106233:	83 c4 10             	add    $0x10,%esp
80106236:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106239:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010623d:	78 18                	js     80106257 <sys_pipe+0x7f>
8010623f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106242:	83 ec 0c             	sub    $0xc,%esp
80106245:	50                   	push   %eax
80106246:	e8 63 f3 ff ff       	call   801055ae <fdalloc>
8010624b:	83 c4 10             	add    $0x10,%esp
8010624e:	89 45 f0             	mov    %eax,-0x10(%ebp)
80106251:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80106255:	79 3e                	jns    80106295 <sys_pipe+0xbd>
    if(fd0 >= 0)
80106257:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010625b:	78 13                	js     80106270 <sys_pipe+0x98>
      myproc()->ofile[fd0] = 0;
8010625d:	e8 b0 dc ff ff       	call   80103f12 <myproc>
80106262:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106265:	83 c2 08             	add    $0x8,%edx
80106268:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
8010626f:	00 
    fileclose(rf);
80106270:	8b 45 e8             	mov    -0x18(%ebp),%eax
80106273:	83 ec 0c             	sub    $0xc,%esp
80106276:	50                   	push   %eax
80106277:	e8 29 ae ff ff       	call   801010a5 <fileclose>
8010627c:	83 c4 10             	add    $0x10,%esp
    fileclose(wf);
8010627f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106282:	83 ec 0c             	sub    $0xc,%esp
80106285:	50                   	push   %eax
80106286:	e8 1a ae ff ff       	call   801010a5 <fileclose>
8010628b:	83 c4 10             	add    $0x10,%esp
    return -1;
8010628e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106293:	eb 18                	jmp    801062ad <sys_pipe+0xd5>
  }
  fd[0] = fd0;
80106295:	8b 45 ec             	mov    -0x14(%ebp),%eax
80106298:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010629b:	89 10                	mov    %edx,(%eax)
  fd[1] = fd1;
8010629d:	8b 45 ec             	mov    -0x14(%ebp),%eax
801062a0:	8d 50 04             	lea    0x4(%eax),%edx
801062a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801062a6:	89 02                	mov    %eax,(%edx)
  return 0;
801062a8:	b8 00 00 00 00       	mov    $0x0,%eax
}
801062ad:	c9                   	leave
801062ae:	c3                   	ret

801062af <sys_fork>:
#include "mmu.h"
#include "proc.h"

int
sys_fork(void)
{
801062af:	55                   	push   %ebp
801062b0:	89 e5                	mov    %esp,%ebp
801062b2:	83 ec 08             	sub    $0x8,%esp
  return fork();
801062b5:	e8 5a df ff ff       	call   80104214 <fork>
}
801062ba:	c9                   	leave
801062bb:	c3                   	ret

801062bc <sys_exit>:

int
sys_exit(void)
{
801062bc:	55                   	push   %ebp
801062bd:	89 e5                	mov    %esp,%ebp
801062bf:	83 ec 08             	sub    $0x8,%esp
  exit();
801062c2:	e8 c6 e0 ff ff       	call   8010438d <exit>
  return 0;  // not reached
801062c7:	b8 00 00 00 00       	mov    $0x0,%eax
}
801062cc:	c9                   	leave
801062cd:	c3                   	ret

801062ce <sys_wait>:

int
sys_wait(void)
{
801062ce:	55                   	push   %ebp
801062cf:	89 e5                	mov    %esp,%ebp
801062d1:	83 ec 08             	sub    $0x8,%esp
  return wait();
801062d4:	e8 d7 e1 ff ff       	call   801044b0 <wait>
}
801062d9:	c9                   	leave
801062da:	c3                   	ret

801062db <sys_kill>:

int
sys_kill(void)
{
801062db:	55                   	push   %ebp
801062dc:	89 e5                	mov    %esp,%ebp
801062de:	83 ec 18             	sub    $0x18,%esp
  int pid;

  if(argint(0, &pid) < 0)
801062e1:	83 ec 08             	sub    $0x8,%esp
801062e4:	8d 45 f4             	lea    -0xc(%ebp),%eax
801062e7:	50                   	push   %eax
801062e8:	6a 00                	push   $0x0
801062ea:	e8 01 f1 ff ff       	call   801053f0 <argint>
801062ef:	83 c4 10             	add    $0x10,%esp
801062f2:	85 c0                	test   %eax,%eax
801062f4:	79 07                	jns    801062fd <sys_kill+0x22>
    return -1;
801062f6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801062fb:	eb 0f                	jmp    8010630c <sys_kill+0x31>
  return kill(pid);
801062fd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106300:	83 ec 0c             	sub    $0xc,%esp
80106303:	50                   	push   %eax
80106304:	e8 43 e8 ff ff       	call   80104b4c <kill>
80106309:	83 c4 10             	add    $0x10,%esp
}
8010630c:	c9                   	leave
8010630d:	c3                   	ret

8010630e <sys_getpid>:

int
sys_getpid(void)
{
8010630e:	55                   	push   %ebp
8010630f:	89 e5                	mov    %esp,%ebp
80106311:	83 ec 08             	sub    $0x8,%esp
  return myproc()->pid;
80106314:	e8 f9 db ff ff       	call   80103f12 <myproc>
80106319:	8b 40 10             	mov    0x10(%eax),%eax
}
8010631c:	c9                   	leave
8010631d:	c3                   	ret

8010631e <sys_sbrk>:

int
sys_sbrk(void)
{
8010631e:	55                   	push   %ebp
8010631f:	89 e5                	mov    %esp,%ebp
80106321:	83 ec 18             	sub    $0x18,%esp
  int addr;
  int n;

  if(argint(0, &n) < 0)
80106324:	83 ec 08             	sub    $0x8,%esp
80106327:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010632a:	50                   	push   %eax
8010632b:	6a 00                	push   $0x0
8010632d:	e8 be f0 ff ff       	call   801053f0 <argint>
80106332:	83 c4 10             	add    $0x10,%esp
80106335:	85 c0                	test   %eax,%eax
80106337:	79 07                	jns    80106340 <sys_sbrk+0x22>
    return -1;
80106339:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010633e:	eb 27                	jmp    80106367 <sys_sbrk+0x49>
  addr = myproc()->sz;
80106340:	e8 cd db ff ff       	call   80103f12 <myproc>
80106345:	8b 00                	mov    (%eax),%eax
80106347:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(growproc(n) < 0)
8010634a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010634d:	83 ec 0c             	sub    $0xc,%esp
80106350:	50                   	push   %eax
80106351:	e8 23 de ff ff       	call   80104179 <growproc>
80106356:	83 c4 10             	add    $0x10,%esp
80106359:	85 c0                	test   %eax,%eax
8010635b:	79 07                	jns    80106364 <sys_sbrk+0x46>
    return -1;
8010635d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106362:	eb 03                	jmp    80106367 <sys_sbrk+0x49>
  return addr;
80106364:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80106367:	c9                   	leave
80106368:	c3                   	ret

80106369 <sys_sleep>:

int
sys_sleep(void)
{
80106369:	55                   	push   %ebp
8010636a:	89 e5                	mov    %esp,%ebp
8010636c:	83 ec 18             	sub    $0x18,%esp
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
8010636f:	83 ec 08             	sub    $0x8,%esp
80106372:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106375:	50                   	push   %eax
80106376:	6a 00                	push   $0x0
80106378:	e8 73 f0 ff ff       	call   801053f0 <argint>
8010637d:	83 c4 10             	add    $0x10,%esp
80106380:	85 c0                	test   %eax,%eax
80106382:	79 07                	jns    8010638b <sys_sleep+0x22>
    return -1;
80106384:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106389:	eb 76                	jmp    80106401 <sys_sleep+0x98>
  acquire(&tickslock);
8010638b:	83 ec 0c             	sub    $0xc,%esp
8010638e:	68 80 9c 11 80       	push   $0x80119c80
80106393:	e8 b7 ea ff ff       	call   80104e4f <acquire>
80106398:	83 c4 10             	add    $0x10,%esp
  ticks0 = ticks;
8010639b:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
801063a0:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(ticks - ticks0 < n){
801063a3:	eb 38                	jmp    801063dd <sys_sleep+0x74>
    if(myproc()->killed){
801063a5:	e8 68 db ff ff       	call   80103f12 <myproc>
801063aa:	8b 40 24             	mov    0x24(%eax),%eax
801063ad:	85 c0                	test   %eax,%eax
801063af:	74 17                	je     801063c8 <sys_sleep+0x5f>
      release(&tickslock);
801063b1:	83 ec 0c             	sub    $0xc,%esp
801063b4:	68 80 9c 11 80       	push   $0x80119c80
801063b9:	e8 ff ea ff ff       	call   80104ebd <release>
801063be:	83 c4 10             	add    $0x10,%esp
      return -1;
801063c1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801063c6:	eb 39                	jmp    80106401 <sys_sleep+0x98>
    }
    sleep(&ticks, &tickslock);
801063c8:	83 ec 08             	sub    $0x8,%esp
801063cb:	68 80 9c 11 80       	push   $0x80119c80
801063d0:	68 b4 9c 11 80       	push   $0x80119cb4
801063d5:	e8 51 e6 ff ff       	call   80104a2b <sleep>
801063da:	83 c4 10             	add    $0x10,%esp
  while(ticks - ticks0 < n){
801063dd:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
801063e2:	2b 45 f4             	sub    -0xc(%ebp),%eax
801063e5:	8b 55 f0             	mov    -0x10(%ebp),%edx
801063e8:	39 d0                	cmp    %edx,%eax
801063ea:	72 b9                	jb     801063a5 <sys_sleep+0x3c>
  }
  release(&tickslock);
801063ec:	83 ec 0c             	sub    $0xc,%esp
801063ef:	68 80 9c 11 80       	push   $0x80119c80
801063f4:	e8 c4 ea ff ff       	call   80104ebd <release>
801063f9:	83 c4 10             	add    $0x10,%esp
  return 0;
801063fc:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106401:	c9                   	leave
80106402:	c3                   	ret

80106403 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
80106403:	55                   	push   %ebp
80106404:	89 e5                	mov    %esp,%ebp
80106406:	83 ec 18             	sub    $0x18,%esp
  uint xticks;

  acquire(&tickslock);
80106409:	83 ec 0c             	sub    $0xc,%esp
8010640c:	68 80 9c 11 80       	push   $0x80119c80
80106411:	e8 39 ea ff ff       	call   80104e4f <acquire>
80106416:	83 c4 10             	add    $0x10,%esp
  xticks = ticks;
80106419:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
8010641e:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&tickslock);
80106421:	83 ec 0c             	sub    $0xc,%esp
80106424:	68 80 9c 11 80       	push   $0x80119c80
80106429:	e8 8f ea ff ff       	call   80104ebd <release>
8010642e:	83 c4 10             	add    $0x10,%esp
  return xticks;
80106431:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80106434:	c9                   	leave
80106435:	c3                   	ret

80106436 <sys_exit2>:

int
sys_exit2(void)
{
80106436:	55                   	push   %ebp
80106437:	89 e5                	mov    %esp,%ebp
80106439:	83 ec 18             	sub    $0x18,%esp
  int status;
  // 유저가 넘긴 첫 번째 인자(status)를 정수형으로 가져옵니다.
  if(argint(0, &status) < 0)
8010643c:	83 ec 08             	sub    $0x8,%esp
8010643f:	8d 45 f4             	lea    -0xc(%ebp),%eax
80106442:	50                   	push   %eax
80106443:	6a 00                	push   $0x0
80106445:	e8 a6 ef ff ff       	call   801053f0 <argint>
8010644a:	83 c4 10             	add    $0x10,%esp
8010644d:	85 c0                	test   %eax,%eax
8010644f:	79 07                	jns    80106458 <sys_exit2+0x22>
    return -1;
80106451:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106456:	eb 14                	jmp    8010646c <sys_exit2+0x36>
  
  exit2(status);
80106458:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010645b:	83 ec 0c             	sub    $0xc,%esp
8010645e:	50                   	push   %eax
8010645f:	e8 6f e1 ff ff       	call   801045d3 <exit2>
80106464:	83 c4 10             	add    $0x10,%esp
  return 0;  // not reached
80106467:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010646c:	c9                   	leave
8010646d:	c3                   	ret

8010646e <sys_wait2>:

int
sys_wait2(void)
{
8010646e:	55                   	push   %ebp
8010646f:	89 e5                	mov    %esp,%ebp
80106471:	83 ec 18             	sub    $0x18,%esp
  int *status;
  // 유저가 넘긴 첫 번째 인자(포인터 주소)를 가져옵니다.
  if(argptr(0, (void*)&status, sizeof(int)) < 0)
80106474:	83 ec 04             	sub    $0x4,%esp
80106477:	6a 04                	push   $0x4
80106479:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010647c:	50                   	push   %eax
8010647d:	6a 00                	push   $0x0
8010647f:	e8 99 ef ff ff       	call   8010541d <argptr>
80106484:	83 c4 10             	add    $0x10,%esp
80106487:	85 c0                	test   %eax,%eax
80106489:	79 07                	jns    80106492 <sys_wait2+0x24>
    return -1;
8010648b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106490:	eb 0f                	jmp    801064a1 <sys_wait2+0x33>
  
  return wait2(status);
80106492:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106495:	83 ec 0c             	sub    $0xc,%esp
80106498:	50                   	push   %eax
80106499:	e8 61 e2 ff ff       	call   801046ff <wait2>
8010649e:	83 c4 10             	add    $0x10,%esp
}
801064a1:	c9                   	leave
801064a2:	c3                   	ret

801064a3 <sys_uthread_init>:

int
sys_uthread_init(void)
{
801064a3:	55                   	push   %ebp
801064a4:	89 e5                	mov    %esp,%ebp
801064a6:	53                   	push   %ebx
801064a7:	83 ec 14             	sub    $0x14,%esp
  int addr;
  if(argint(0, &addr) < 0) // 사용자로부터 주소 인자를 받아옴
801064aa:	83 ec 08             	sub    $0x8,%esp
801064ad:	8d 45 f4             	lea    -0xc(%ebp),%eax
801064b0:	50                   	push   %eax
801064b1:	6a 00                	push   $0x0
801064b3:	e8 38 ef ff ff       	call   801053f0 <argint>
801064b8:	83 c4 10             	add    $0x10,%esp
801064bb:	85 c0                	test   %eax,%eax
801064bd:	79 07                	jns    801064c6 <sys_uthread_init+0x23>
    return -1;
801064bf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801064c4:	eb 15                	jmp    801064db <sys_uthread_init+0x38>
  myproc()->scheduler = addr; // 현재 프로세스 구조체에 저장
801064c6:	8b 5d f4             	mov    -0xc(%ebp),%ebx
801064c9:	e8 44 da ff ff       	call   80103f12 <myproc>
801064ce:	89 da                	mov    %ebx,%edx
801064d0:	89 90 80 00 00 00    	mov    %edx,0x80(%eax)
  return 0;
801064d6:	b8 00 00 00 00       	mov    $0x0,%eax
801064db:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801064de:	c9                   	leave
801064df:	c3                   	ret

801064e0 <alltraps>:

  # vectors.S sends all traps here.
.globl alltraps
alltraps:
  # Build trap frame.
  pushl %ds
801064e0:	1e                   	push   %ds
  pushl %es
801064e1:	06                   	push   %es
  pushl %fs
801064e2:	0f a0                	push   %fs
  pushl %gs
801064e4:	0f a8                	push   %gs
  pushal
801064e6:	60                   	pusha
  
  # Set up data segments.
  movw $(SEG_KDATA<<3), %ax
801064e7:	66 b8 10 00          	mov    $0x10,%ax
  movw %ax, %ds
801064eb:	8e d8                	mov    %eax,%ds
  movw %ax, %es
801064ed:	8e c0                	mov    %eax,%es

  # Call trap(tf), where tf=%esp
  pushl %esp
801064ef:	54                   	push   %esp
  call trap
801064f0:	e8 d7 01 00 00       	call   801066cc <trap>
  addl $4, %esp
801064f5:	83 c4 04             	add    $0x4,%esp

801064f8 <trapret>:

  # Return falls through to trapret...
.globl trapret
trapret:
  popal
801064f8:	61                   	popa
  popl %gs
801064f9:	0f a9                	pop    %gs
  popl %fs
801064fb:	0f a1                	pop    %fs
  popl %es
801064fd:	07                   	pop    %es
  popl %ds
801064fe:	1f                   	pop    %ds
  addl $0x8, %esp  # trapno and errcode
801064ff:	83 c4 08             	add    $0x8,%esp
  iret
80106502:	cf                   	iret

80106503 <lidt>:
{
80106503:	55                   	push   %ebp
80106504:	89 e5                	mov    %esp,%ebp
80106506:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80106509:	8b 45 0c             	mov    0xc(%ebp),%eax
8010650c:	83 e8 01             	sub    $0x1,%eax
8010650f:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80106513:	8b 45 08             	mov    0x8(%ebp),%eax
80106516:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
8010651a:	8b 45 08             	mov    0x8(%ebp),%eax
8010651d:	c1 e8 10             	shr    $0x10,%eax
80106520:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lidt (%0)" : : "r" (pd));
80106524:	8d 45 fa             	lea    -0x6(%ebp),%eax
80106527:	0f 01 18             	lidtl  (%eax)
}
8010652a:	90                   	nop
8010652b:	c9                   	leave
8010652c:	c3                   	ret

8010652d <rcr2>:

static inline uint
rcr2(void)
{
8010652d:	55                   	push   %ebp
8010652e:	89 e5                	mov    %esp,%ebp
80106530:	83 ec 10             	sub    $0x10,%esp
  uint val;
  asm volatile("movl %%cr2,%0" : "=r" (val));
80106533:	0f 20 d0             	mov    %cr2,%eax
80106536:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return val;
80106539:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010653c:	c9                   	leave
8010653d:	c3                   	ret

8010653e <tvinit>:
struct spinlock tickslock;
uint ticks;

void
tvinit(void)
{
8010653e:	55                   	push   %ebp
8010653f:	89 e5                	mov    %esp,%ebp
80106541:	83 ec 18             	sub    $0x18,%esp
  int i;

  for(i = 0; i < 256; i++)
80106544:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010654b:	e9 c3 00 00 00       	jmp    80106613 <tvinit+0xd5>
    SETGATE(idt[i], 0, SEG_KCODE<<3, vectors[i], 0);
80106550:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106553:	8b 04 85 84 f0 10 80 	mov    -0x7fef0f7c(,%eax,4),%eax
8010655a:	89 c2                	mov    %eax,%edx
8010655c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010655f:	66 89 14 c5 80 94 11 	mov    %dx,-0x7fee6b80(,%eax,8)
80106566:	80 
80106567:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010656a:	66 c7 04 c5 82 94 11 	movw   $0x8,-0x7fee6b7e(,%eax,8)
80106571:	80 08 00 
80106574:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106577:	0f b6 14 c5 84 94 11 	movzbl -0x7fee6b7c(,%eax,8),%edx
8010657e:	80 
8010657f:	83 e2 e0             	and    $0xffffffe0,%edx
80106582:	88 14 c5 84 94 11 80 	mov    %dl,-0x7fee6b7c(,%eax,8)
80106589:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010658c:	0f b6 14 c5 84 94 11 	movzbl -0x7fee6b7c(,%eax,8),%edx
80106593:	80 
80106594:	83 e2 1f             	and    $0x1f,%edx
80106597:	88 14 c5 84 94 11 80 	mov    %dl,-0x7fee6b7c(,%eax,8)
8010659e:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065a1:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
801065a8:	80 
801065a9:	83 e2 f0             	and    $0xfffffff0,%edx
801065ac:	83 ca 0e             	or     $0xe,%edx
801065af:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
801065b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065b9:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
801065c0:	80 
801065c1:	83 e2 ef             	and    $0xffffffef,%edx
801065c4:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
801065cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065ce:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
801065d5:	80 
801065d6:	83 e2 9f             	and    $0xffffff9f,%edx
801065d9:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
801065e0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065e3:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
801065ea:	80 
801065eb:	83 ca 80             	or     $0xffffff80,%edx
801065ee:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
801065f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065f8:	8b 04 85 84 f0 10 80 	mov    -0x7fef0f7c(,%eax,4),%eax
801065ff:	c1 e8 10             	shr    $0x10,%eax
80106602:	89 c2                	mov    %eax,%edx
80106604:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106607:	66 89 14 c5 86 94 11 	mov    %dx,-0x7fee6b7a(,%eax,8)
8010660e:	80 
  for(i = 0; i < 256; i++)
8010660f:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106613:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
8010661a:	0f 8e 30 ff ff ff    	jle    80106550 <tvinit+0x12>
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
80106620:	a1 84 f1 10 80       	mov    0x8010f184,%eax
80106625:	66 a3 80 96 11 80    	mov    %ax,0x80119680
8010662b:	66 c7 05 82 96 11 80 	movw   $0x8,0x80119682
80106632:	08 00 
80106634:	0f b6 05 84 96 11 80 	movzbl 0x80119684,%eax
8010663b:	83 e0 e0             	and    $0xffffffe0,%eax
8010663e:	a2 84 96 11 80       	mov    %al,0x80119684
80106643:	0f b6 05 84 96 11 80 	movzbl 0x80119684,%eax
8010664a:	83 e0 1f             	and    $0x1f,%eax
8010664d:	a2 84 96 11 80       	mov    %al,0x80119684
80106652:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
80106659:	83 c8 0f             	or     $0xf,%eax
8010665c:	a2 85 96 11 80       	mov    %al,0x80119685
80106661:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
80106668:	83 e0 ef             	and    $0xffffffef,%eax
8010666b:	a2 85 96 11 80       	mov    %al,0x80119685
80106670:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
80106677:	83 c8 60             	or     $0x60,%eax
8010667a:	a2 85 96 11 80       	mov    %al,0x80119685
8010667f:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
80106686:	83 c8 80             	or     $0xffffff80,%eax
80106689:	a2 85 96 11 80       	mov    %al,0x80119685
8010668e:	a1 84 f1 10 80       	mov    0x8010f184,%eax
80106693:	c1 e8 10             	shr    $0x10,%eax
80106696:	66 a3 86 96 11 80    	mov    %ax,0x80119686

  initlock(&tickslock, "time");
8010669c:	83 ec 08             	sub    $0x8,%esp
8010669f:	68 7c ab 10 80       	push   $0x8010ab7c
801066a4:	68 80 9c 11 80       	push   $0x80119c80
801066a9:	e8 7f e7 ff ff       	call   80104e2d <initlock>
801066ae:	83 c4 10             	add    $0x10,%esp
}
801066b1:	90                   	nop
801066b2:	c9                   	leave
801066b3:	c3                   	ret

801066b4 <idtinit>:

void
idtinit(void)
{
801066b4:	55                   	push   %ebp
801066b5:	89 e5                	mov    %esp,%ebp
  lidt(idt, sizeof(idt));
801066b7:	68 00 08 00 00       	push   $0x800
801066bc:	68 80 94 11 80       	push   $0x80119480
801066c1:	e8 3d fe ff ff       	call   80106503 <lidt>
801066c6:	83 c4 08             	add    $0x8,%esp
}
801066c9:	90                   	nop
801066ca:	c9                   	leave
801066cb:	c3                   	ret

801066cc <trap>:

//PAGEBREAK: 41
void
trap(struct trapframe *tf)
{
801066cc:	55                   	push   %ebp
801066cd:	89 e5                	mov    %esp,%ebp
801066cf:	57                   	push   %edi
801066d0:	56                   	push   %esi
801066d1:	53                   	push   %ebx
801066d2:	83 ec 1c             	sub    $0x1c,%esp
  if(tf->trapno == T_SYSCALL){
801066d5:	8b 45 08             	mov    0x8(%ebp),%eax
801066d8:	8b 40 30             	mov    0x30(%eax),%eax
801066db:	83 f8 40             	cmp    $0x40,%eax
801066de:	75 3b                	jne    8010671b <trap+0x4f>
    if(myproc()->killed)
801066e0:	e8 2d d8 ff ff       	call   80103f12 <myproc>
801066e5:	8b 40 24             	mov    0x24(%eax),%eax
801066e8:	85 c0                	test   %eax,%eax
801066ea:	74 05                	je     801066f1 <trap+0x25>
      exit();
801066ec:	e8 9c dc ff ff       	call   8010438d <exit>
    myproc()->tf = tf;
801066f1:	e8 1c d8 ff ff       	call   80103f12 <myproc>
801066f6:	8b 55 08             	mov    0x8(%ebp),%edx
801066f9:	89 50 18             	mov    %edx,0x18(%eax)
    syscall();
801066fc:	e8 bb ed ff ff       	call   801054bc <syscall>
    if(myproc()->killed)
80106701:	e8 0c d8 ff ff       	call   80103f12 <myproc>
80106706:	8b 40 24             	mov    0x24(%eax),%eax
80106709:	85 c0                	test   %eax,%eax
8010670b:	0f 84 6e 02 00 00    	je     8010697f <trap+0x2b3>
      exit();
80106711:	e8 77 dc ff ff       	call   8010438d <exit>
    return;
80106716:	e9 64 02 00 00       	jmp    8010697f <trap+0x2b3>
  }

  switch(tf->trapno){
8010671b:	8b 45 08             	mov    0x8(%ebp),%eax
8010671e:	8b 40 30             	mov    0x30(%eax),%eax
80106721:	83 e8 20             	sub    $0x20,%eax
80106724:	83 f8 1f             	cmp    $0x1f,%eax
80106727:	0f 87 1d 01 00 00    	ja     8010684a <trap+0x17e>
8010672d:	8b 04 85 24 ac 10 80 	mov    -0x7fef53dc(,%eax,4),%eax
80106734:	ff e0                	jmp    *%eax
  case T_IRQ0 + IRQ_TIMER:
    if(cpuid() == 0){
80106736:	e8 44 d7 ff ff       	call   80103e7f <cpuid>
8010673b:	85 c0                	test   %eax,%eax
8010673d:	75 3d                	jne    8010677c <trap+0xb0>
      acquire(&tickslock);
8010673f:	83 ec 0c             	sub    $0xc,%esp
80106742:	68 80 9c 11 80       	push   $0x80119c80
80106747:	e8 03 e7 ff ff       	call   80104e4f <acquire>
8010674c:	83 c4 10             	add    $0x10,%esp
      ticks++;
8010674f:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
80106754:	83 c0 01             	add    $0x1,%eax
80106757:	a3 b4 9c 11 80       	mov    %eax,0x80119cb4
      wakeup(&ticks);
8010675c:	83 ec 0c             	sub    $0xc,%esp
8010675f:	68 b4 9c 11 80       	push   $0x80119cb4
80106764:	e8 ac e3 ff ff       	call   80104b15 <wakeup>
80106769:	83 c4 10             	add    $0x10,%esp
      release(&tickslock);
8010676c:	83 ec 0c             	sub    $0xc,%esp
8010676f:	68 80 9c 11 80       	push   $0x80119c80
80106774:	e8 44 e7 ff ff       	call   80104ebd <release>
80106779:	83 c4 10             	add    $0x10,%esp
    }

    if(myproc() && (tf->cs & 3) == DPL_USER && myproc()->scheduler != 0 && myproc()->is_scheduling == 0){
8010677c:	e8 91 d7 ff ff       	call   80103f12 <myproc>
80106781:	85 c0                	test   %eax,%eax
80106783:	74 50                	je     801067d5 <trap+0x109>
80106785:	8b 45 08             	mov    0x8(%ebp),%eax
80106788:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010678c:	0f b7 c0             	movzwl %ax,%eax
8010678f:	83 e0 03             	and    $0x3,%eax
80106792:	83 f8 03             	cmp    $0x3,%eax
80106795:	75 3e                	jne    801067d5 <trap+0x109>
80106797:	e8 76 d7 ff ff       	call   80103f12 <myproc>
8010679c:	8b 80 80 00 00 00    	mov    0x80(%eax),%eax
801067a2:	85 c0                	test   %eax,%eax
801067a4:	74 2f                	je     801067d5 <trap+0x109>
801067a6:	e8 67 d7 ff ff       	call   80103f12 <myproc>
801067ab:	8b 80 84 00 00 00    	mov    0x84(%eax),%eax
801067b1:	85 c0                	test   %eax,%eax
801067b3:	75 20                	jne    801067d5 <trap+0x109>
    myproc()->is_scheduling = 1; // 스케줄러 진입 표시
801067b5:	e8 58 d7 ff ff       	call   80103f12 <myproc>
801067ba:	c7 80 84 00 00 00 01 	movl   $0x1,0x84(%eax)
801067c1:	00 00 00 
    tf->eip = myproc()->scheduler;
801067c4:	e8 49 d7 ff ff       	call   80103f12 <myproc>
801067c9:	8b 90 80 00 00 00    	mov    0x80(%eax),%edx
801067cf:	8b 45 08             	mov    0x8(%ebp),%eax
801067d2:	89 50 38             	mov    %edx,0x38(%eax)
}

    lapiceoi();
801067d5:	e8 26 c8 ff ff       	call   80103000 <lapiceoi>
    break;
801067da:	e9 20 01 00 00       	jmp    801068ff <trap+0x233>
  case T_IRQ0 + IRQ_IDE:
    ideintr();
801067df:	e8 78 c0 ff ff       	call   8010285c <ideintr>
    lapiceoi();
801067e4:	e8 17 c8 ff ff       	call   80103000 <lapiceoi>
    break;
801067e9:	e9 11 01 00 00       	jmp    801068ff <trap+0x233>
  case T_IRQ0 + IRQ_IDE+1:
    // Bochs generates spurious IDE1 interrupts.
    break;
  case T_IRQ0 + IRQ_KBD:
    kbdintr();
801067ee:	e8 58 c6 ff ff       	call   80102e4b <kbdintr>
    lapiceoi();
801067f3:	e8 08 c8 ff ff       	call   80103000 <lapiceoi>
    break;
801067f8:	e9 02 01 00 00       	jmp    801068ff <trap+0x233>
  case T_IRQ0 + IRQ_COM1:
    uartintr();
801067fd:	e8 51 03 00 00       	call   80106b53 <uartintr>
    lapiceoi();
80106802:	e8 f9 c7 ff ff       	call   80103000 <lapiceoi>
    break;
80106807:	e9 f3 00 00 00       	jmp    801068ff <trap+0x233>
  case T_IRQ0 + 0xB:
    i8254_intr();
8010680c:	e8 77 2b 00 00       	call   80109388 <i8254_intr>
    lapiceoi();
80106811:	e8 ea c7 ff ff       	call   80103000 <lapiceoi>
    break;
80106816:	e9 e4 00 00 00       	jmp    801068ff <trap+0x233>
  case T_IRQ0 + IRQ_SPURIOUS:
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
8010681b:	8b 45 08             	mov    0x8(%ebp),%eax
8010681e:	8b 70 38             	mov    0x38(%eax),%esi
            cpuid(), tf->cs, tf->eip);
80106821:	8b 45 08             	mov    0x8(%ebp),%eax
80106824:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106828:	0f b7 d8             	movzwl %ax,%ebx
8010682b:	e8 4f d6 ff ff       	call   80103e7f <cpuid>
80106830:	56                   	push   %esi
80106831:	53                   	push   %ebx
80106832:	50                   	push   %eax
80106833:	68 84 ab 10 80       	push   $0x8010ab84
80106838:	e8 b7 9b ff ff       	call   801003f4 <cprintf>
8010683d:	83 c4 10             	add    $0x10,%esp
    lapiceoi();
80106840:	e8 bb c7 ff ff       	call   80103000 <lapiceoi>
    break;
80106845:	e9 b5 00 00 00       	jmp    801068ff <trap+0x233>

  //PAGEBREAK: 13
  default:
    if(myproc() == 0 || (tf->cs&3) == 0){
8010684a:	e8 c3 d6 ff ff       	call   80103f12 <myproc>
8010684f:	85 c0                	test   %eax,%eax
80106851:	74 11                	je     80106864 <trap+0x198>
80106853:	8b 45 08             	mov    0x8(%ebp),%eax
80106856:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010685a:	0f b7 c0             	movzwl %ax,%eax
8010685d:	83 e0 03             	and    $0x3,%eax
80106860:	85 c0                	test   %eax,%eax
80106862:	75 39                	jne    8010689d <trap+0x1d1>
      // In kernel, it must be our mistake.
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80106864:	e8 c4 fc ff ff       	call   8010652d <rcr2>
80106869:	89 c3                	mov    %eax,%ebx
8010686b:	8b 45 08             	mov    0x8(%ebp),%eax
8010686e:	8b 70 38             	mov    0x38(%eax),%esi
80106871:	e8 09 d6 ff ff       	call   80103e7f <cpuid>
80106876:	8b 55 08             	mov    0x8(%ebp),%edx
80106879:	8b 52 30             	mov    0x30(%edx),%edx
8010687c:	83 ec 0c             	sub    $0xc,%esp
8010687f:	53                   	push   %ebx
80106880:	56                   	push   %esi
80106881:	50                   	push   %eax
80106882:	52                   	push   %edx
80106883:	68 a8 ab 10 80       	push   $0x8010aba8
80106888:	e8 67 9b ff ff       	call   801003f4 <cprintf>
8010688d:	83 c4 20             	add    $0x20,%esp
              tf->trapno, cpuid(), tf->eip, rcr2());
      panic("trap");
80106890:	83 ec 0c             	sub    $0xc,%esp
80106893:	68 da ab 10 80       	push   $0x8010abda
80106898:	e8 0c 9d ff ff       	call   801005a9 <panic>
    }
    // In user space, assume process misbehaved.
    cprintf("pid %d %s: trap %d err %d on cpu %d "
8010689d:	e8 8b fc ff ff       	call   8010652d <rcr2>
801068a2:	89 c6                	mov    %eax,%esi
801068a4:	8b 45 08             	mov    0x8(%ebp),%eax
801068a7:	8b 40 38             	mov    0x38(%eax),%eax
801068aa:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801068ad:	e8 cd d5 ff ff       	call   80103e7f <cpuid>
801068b2:	89 c3                	mov    %eax,%ebx
801068b4:	8b 45 08             	mov    0x8(%ebp),%eax
801068b7:	8b 48 34             	mov    0x34(%eax),%ecx
801068ba:	89 4d e0             	mov    %ecx,-0x20(%ebp)
801068bd:	8b 45 08             	mov    0x8(%ebp),%eax
801068c0:	8b 78 30             	mov    0x30(%eax),%edi
            "eip 0x%x addr 0x%x--kill proc\n",
            myproc()->pid, myproc()->name, tf->trapno,
801068c3:	e8 4a d6 ff ff       	call   80103f12 <myproc>
801068c8:	8d 50 6c             	lea    0x6c(%eax),%edx
801068cb:	89 55 dc             	mov    %edx,-0x24(%ebp)
801068ce:	e8 3f d6 ff ff       	call   80103f12 <myproc>
    cprintf("pid %d %s: trap %d err %d on cpu %d "
801068d3:	8b 40 10             	mov    0x10(%eax),%eax
801068d6:	56                   	push   %esi
801068d7:	ff 75 e4             	push   -0x1c(%ebp)
801068da:	53                   	push   %ebx
801068db:	ff 75 e0             	push   -0x20(%ebp)
801068de:	57                   	push   %edi
801068df:	ff 75 dc             	push   -0x24(%ebp)
801068e2:	50                   	push   %eax
801068e3:	68 e0 ab 10 80       	push   $0x8010abe0
801068e8:	e8 07 9b ff ff       	call   801003f4 <cprintf>
801068ed:	83 c4 20             	add    $0x20,%esp
            tf->err, cpuid(), tf->eip, rcr2());
    myproc()->killed = 1;
801068f0:	e8 1d d6 ff ff       	call   80103f12 <myproc>
801068f5:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
801068fc:	eb 01                	jmp    801068ff <trap+0x233>
    break;
801068fe:	90                   	nop
  }

  // Force process exit if it has been killed and is in user space.
  // (If it is still executing in the kernel, let it keep running
  // until it gets to the regular system call return.)
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
801068ff:	e8 0e d6 ff ff       	call   80103f12 <myproc>
80106904:	85 c0                	test   %eax,%eax
80106906:	74 23                	je     8010692b <trap+0x25f>
80106908:	e8 05 d6 ff ff       	call   80103f12 <myproc>
8010690d:	8b 40 24             	mov    0x24(%eax),%eax
80106910:	85 c0                	test   %eax,%eax
80106912:	74 17                	je     8010692b <trap+0x25f>
80106914:	8b 45 08             	mov    0x8(%ebp),%eax
80106917:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010691b:	0f b7 c0             	movzwl %ax,%eax
8010691e:	83 e0 03             	and    $0x3,%eax
80106921:	83 f8 03             	cmp    $0x3,%eax
80106924:	75 05                	jne    8010692b <trap+0x25f>
    exit();
80106926:	e8 62 da ff ff       	call   8010438d <exit>

  // Force process to give up CPU on clock tick.
  // If interrupts were on while locks held, would need to check nlock.
  if(myproc() && myproc()->state == RUNNING &&
8010692b:	e8 e2 d5 ff ff       	call   80103f12 <myproc>
80106930:	85 c0                	test   %eax,%eax
80106932:	74 1d                	je     80106951 <trap+0x285>
80106934:	e8 d9 d5 ff ff       	call   80103f12 <myproc>
80106939:	8b 40 0c             	mov    0xc(%eax),%eax
8010693c:	83 f8 04             	cmp    $0x4,%eax
8010693f:	75 10                	jne    80106951 <trap+0x285>
     tf->trapno == T_IRQ0+IRQ_TIMER)
80106941:	8b 45 08             	mov    0x8(%ebp),%eax
80106944:	8b 40 30             	mov    0x30(%eax),%eax
  if(myproc() && myproc()->state == RUNNING &&
80106947:	83 f8 20             	cmp    $0x20,%eax
8010694a:	75 05                	jne    80106951 <trap+0x285>
    yield();
8010694c:	e8 5a e0 ff ff       	call   801049ab <yield>

  // Check if the process has been killed since we yielded
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80106951:	e8 bc d5 ff ff       	call   80103f12 <myproc>
80106956:	85 c0                	test   %eax,%eax
80106958:	74 26                	je     80106980 <trap+0x2b4>
8010695a:	e8 b3 d5 ff ff       	call   80103f12 <myproc>
8010695f:	8b 40 24             	mov    0x24(%eax),%eax
80106962:	85 c0                	test   %eax,%eax
80106964:	74 1a                	je     80106980 <trap+0x2b4>
80106966:	8b 45 08             	mov    0x8(%ebp),%eax
80106969:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010696d:	0f b7 c0             	movzwl %ax,%eax
80106970:	83 e0 03             	and    $0x3,%eax
80106973:	83 f8 03             	cmp    $0x3,%eax
80106976:	75 08                	jne    80106980 <trap+0x2b4>
    exit();
80106978:	e8 10 da ff ff       	call   8010438d <exit>
8010697d:	eb 01                	jmp    80106980 <trap+0x2b4>
    return;
8010697f:	90                   	nop
}
80106980:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106983:	5b                   	pop    %ebx
80106984:	5e                   	pop    %esi
80106985:	5f                   	pop    %edi
80106986:	5d                   	pop    %ebp
80106987:	c3                   	ret

80106988 <inb>:
{
80106988:	55                   	push   %ebp
80106989:	89 e5                	mov    %esp,%ebp
8010698b:	83 ec 14             	sub    $0x14,%esp
8010698e:	8b 45 08             	mov    0x8(%ebp),%eax
80106991:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80106995:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80106999:	89 c2                	mov    %eax,%edx
8010699b:	ec                   	in     (%dx),%al
8010699c:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
8010699f:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
801069a3:	c9                   	leave
801069a4:	c3                   	ret

801069a5 <outb>:
{
801069a5:	55                   	push   %ebp
801069a6:	89 e5                	mov    %esp,%ebp
801069a8:	83 ec 08             	sub    $0x8,%esp
801069ab:	8b 55 08             	mov    0x8(%ebp),%edx
801069ae:	8b 45 0c             	mov    0xc(%ebp),%eax
801069b1:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
801069b5:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801069b8:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801069bc:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801069c0:	ee                   	out    %al,(%dx)
}
801069c1:	90                   	nop
801069c2:	c9                   	leave
801069c3:	c3                   	ret

801069c4 <uartinit>:

static int uart;    // is there a uart?

void
uartinit(void)
{
801069c4:	55                   	push   %ebp
801069c5:	89 e5                	mov    %esp,%ebp
801069c7:	83 ec 18             	sub    $0x18,%esp
  char *p;

  // Turn off the FIFO
  outb(COM1+2, 0);
801069ca:	6a 00                	push   $0x0
801069cc:	68 fa 03 00 00       	push   $0x3fa
801069d1:	e8 cf ff ff ff       	call   801069a5 <outb>
801069d6:	83 c4 08             	add    $0x8,%esp

  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
801069d9:	68 80 00 00 00       	push   $0x80
801069de:	68 fb 03 00 00       	push   $0x3fb
801069e3:	e8 bd ff ff ff       	call   801069a5 <outb>
801069e8:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
801069eb:	6a 0c                	push   $0xc
801069ed:	68 f8 03 00 00       	push   $0x3f8
801069f2:	e8 ae ff ff ff       	call   801069a5 <outb>
801069f7:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
801069fa:	6a 00                	push   $0x0
801069fc:	68 f9 03 00 00       	push   $0x3f9
80106a01:	e8 9f ff ff ff       	call   801069a5 <outb>
80106a06:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
80106a09:	6a 03                	push   $0x3
80106a0b:	68 fb 03 00 00       	push   $0x3fb
80106a10:	e8 90 ff ff ff       	call   801069a5 <outb>
80106a15:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
80106a18:	6a 00                	push   $0x0
80106a1a:	68 fc 03 00 00       	push   $0x3fc
80106a1f:	e8 81 ff ff ff       	call   801069a5 <outb>
80106a24:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0x01);    // Enable receive interrupts.
80106a27:	6a 01                	push   $0x1
80106a29:	68 f9 03 00 00       	push   $0x3f9
80106a2e:	e8 72 ff ff ff       	call   801069a5 <outb>
80106a33:	83 c4 08             	add    $0x8,%esp

  // If status is 0xFF, no serial port.
  if(inb(COM1+5) == 0xFF)
80106a36:	68 fd 03 00 00       	push   $0x3fd
80106a3b:	e8 48 ff ff ff       	call   80106988 <inb>
80106a40:	83 c4 04             	add    $0x4,%esp
80106a43:	3c ff                	cmp    $0xff,%al
80106a45:	74 61                	je     80106aa8 <uartinit+0xe4>
    return;
  uart = 1;
80106a47:	c7 05 b8 9c 11 80 01 	movl   $0x1,0x80119cb8
80106a4e:	00 00 00 

  // Acknowledge pre-existing interrupt conditions;
  // enable interrupts.
  inb(COM1+2);
80106a51:	68 fa 03 00 00       	push   $0x3fa
80106a56:	e8 2d ff ff ff       	call   80106988 <inb>
80106a5b:	83 c4 04             	add    $0x4,%esp
  inb(COM1+0);
80106a5e:	68 f8 03 00 00       	push   $0x3f8
80106a63:	e8 20 ff ff ff       	call   80106988 <inb>
80106a68:	83 c4 04             	add    $0x4,%esp
  ioapicenable(IRQ_COM1, 0);
80106a6b:	83 ec 08             	sub    $0x8,%esp
80106a6e:	6a 00                	push   $0x0
80106a70:	6a 04                	push   $0x4
80106a72:	e8 a1 c0 ff ff       	call   80102b18 <ioapicenable>
80106a77:	83 c4 10             	add    $0x10,%esp

  // Announce that we're here.
  for(p="xv6...\n"; *p; p++)
80106a7a:	c7 45 f4 a4 ac 10 80 	movl   $0x8010aca4,-0xc(%ebp)
80106a81:	eb 19                	jmp    80106a9c <uartinit+0xd8>
    uartputc(*p);
80106a83:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a86:	0f b6 00             	movzbl (%eax),%eax
80106a89:	0f be c0             	movsbl %al,%eax
80106a8c:	83 ec 0c             	sub    $0xc,%esp
80106a8f:	50                   	push   %eax
80106a90:	e8 16 00 00 00       	call   80106aab <uartputc>
80106a95:	83 c4 10             	add    $0x10,%esp
  for(p="xv6...\n"; *p; p++)
80106a98:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106a9c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a9f:	0f b6 00             	movzbl (%eax),%eax
80106aa2:	84 c0                	test   %al,%al
80106aa4:	75 dd                	jne    80106a83 <uartinit+0xbf>
80106aa6:	eb 01                	jmp    80106aa9 <uartinit+0xe5>
    return;
80106aa8:	90                   	nop
}
80106aa9:	c9                   	leave
80106aaa:	c3                   	ret

80106aab <uartputc>:

void
uartputc(int c)
{
80106aab:	55                   	push   %ebp
80106aac:	89 e5                	mov    %esp,%ebp
80106aae:	83 ec 18             	sub    $0x18,%esp
  int i;

  if(!uart)
80106ab1:	a1 b8 9c 11 80       	mov    0x80119cb8,%eax
80106ab6:	85 c0                	test   %eax,%eax
80106ab8:	74 53                	je     80106b0d <uartputc+0x62>
    return;
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80106aba:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80106ac1:	eb 11                	jmp    80106ad4 <uartputc+0x29>
    microdelay(10);
80106ac3:	83 ec 0c             	sub    $0xc,%esp
80106ac6:	6a 0a                	push   $0xa
80106ac8:	e8 4e c5 ff ff       	call   8010301b <microdelay>
80106acd:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80106ad0:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106ad4:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
80106ad8:	7f 1a                	jg     80106af4 <uartputc+0x49>
80106ada:	83 ec 0c             	sub    $0xc,%esp
80106add:	68 fd 03 00 00       	push   $0x3fd
80106ae2:	e8 a1 fe ff ff       	call   80106988 <inb>
80106ae7:	83 c4 10             	add    $0x10,%esp
80106aea:	0f b6 c0             	movzbl %al,%eax
80106aed:	83 e0 20             	and    $0x20,%eax
80106af0:	85 c0                	test   %eax,%eax
80106af2:	74 cf                	je     80106ac3 <uartputc+0x18>
  outb(COM1+0, c);
80106af4:	8b 45 08             	mov    0x8(%ebp),%eax
80106af7:	0f b6 c0             	movzbl %al,%eax
80106afa:	83 ec 08             	sub    $0x8,%esp
80106afd:	50                   	push   %eax
80106afe:	68 f8 03 00 00       	push   $0x3f8
80106b03:	e8 9d fe ff ff       	call   801069a5 <outb>
80106b08:	83 c4 10             	add    $0x10,%esp
80106b0b:	eb 01                	jmp    80106b0e <uartputc+0x63>
    return;
80106b0d:	90                   	nop
}
80106b0e:	c9                   	leave
80106b0f:	c3                   	ret

80106b10 <uartgetc>:

static int
uartgetc(void)
{
80106b10:	55                   	push   %ebp
80106b11:	89 e5                	mov    %esp,%ebp
  if(!uart)
80106b13:	a1 b8 9c 11 80       	mov    0x80119cb8,%eax
80106b18:	85 c0                	test   %eax,%eax
80106b1a:	75 07                	jne    80106b23 <uartgetc+0x13>
    return -1;
80106b1c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106b21:	eb 2e                	jmp    80106b51 <uartgetc+0x41>
  if(!(inb(COM1+5) & 0x01))
80106b23:	68 fd 03 00 00       	push   $0x3fd
80106b28:	e8 5b fe ff ff       	call   80106988 <inb>
80106b2d:	83 c4 04             	add    $0x4,%esp
80106b30:	0f b6 c0             	movzbl %al,%eax
80106b33:	83 e0 01             	and    $0x1,%eax
80106b36:	85 c0                	test   %eax,%eax
80106b38:	75 07                	jne    80106b41 <uartgetc+0x31>
    return -1;
80106b3a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106b3f:	eb 10                	jmp    80106b51 <uartgetc+0x41>
  return inb(COM1+0);
80106b41:	68 f8 03 00 00       	push   $0x3f8
80106b46:	e8 3d fe ff ff       	call   80106988 <inb>
80106b4b:	83 c4 04             	add    $0x4,%esp
80106b4e:	0f b6 c0             	movzbl %al,%eax
}
80106b51:	c9                   	leave
80106b52:	c3                   	ret

80106b53 <uartintr>:

void
uartintr(void)
{
80106b53:	55                   	push   %ebp
80106b54:	89 e5                	mov    %esp,%ebp
80106b56:	83 ec 08             	sub    $0x8,%esp
  consoleintr(uartgetc);
80106b59:	83 ec 0c             	sub    $0xc,%esp
80106b5c:	68 10 6b 10 80       	push   $0x80106b10
80106b61:	e8 70 9c ff ff       	call   801007d6 <consoleintr>
80106b66:	83 c4 10             	add    $0x10,%esp
}
80106b69:	90                   	nop
80106b6a:	c9                   	leave
80106b6b:	c3                   	ret

80106b6c <vector0>:
# generated by vectors.pl - do not edit
# handlers
.globl alltraps
.globl vector0
vector0:
  pushl $0
80106b6c:	6a 00                	push   $0x0
  pushl $0
80106b6e:	6a 00                	push   $0x0
  jmp alltraps
80106b70:	e9 6b f9 ff ff       	jmp    801064e0 <alltraps>

80106b75 <vector1>:
.globl vector1
vector1:
  pushl $0
80106b75:	6a 00                	push   $0x0
  pushl $1
80106b77:	6a 01                	push   $0x1
  jmp alltraps
80106b79:	e9 62 f9 ff ff       	jmp    801064e0 <alltraps>

80106b7e <vector2>:
.globl vector2
vector2:
  pushl $0
80106b7e:	6a 00                	push   $0x0
  pushl $2
80106b80:	6a 02                	push   $0x2
  jmp alltraps
80106b82:	e9 59 f9 ff ff       	jmp    801064e0 <alltraps>

80106b87 <vector3>:
.globl vector3
vector3:
  pushl $0
80106b87:	6a 00                	push   $0x0
  pushl $3
80106b89:	6a 03                	push   $0x3
  jmp alltraps
80106b8b:	e9 50 f9 ff ff       	jmp    801064e0 <alltraps>

80106b90 <vector4>:
.globl vector4
vector4:
  pushl $0
80106b90:	6a 00                	push   $0x0
  pushl $4
80106b92:	6a 04                	push   $0x4
  jmp alltraps
80106b94:	e9 47 f9 ff ff       	jmp    801064e0 <alltraps>

80106b99 <vector5>:
.globl vector5
vector5:
  pushl $0
80106b99:	6a 00                	push   $0x0
  pushl $5
80106b9b:	6a 05                	push   $0x5
  jmp alltraps
80106b9d:	e9 3e f9 ff ff       	jmp    801064e0 <alltraps>

80106ba2 <vector6>:
.globl vector6
vector6:
  pushl $0
80106ba2:	6a 00                	push   $0x0
  pushl $6
80106ba4:	6a 06                	push   $0x6
  jmp alltraps
80106ba6:	e9 35 f9 ff ff       	jmp    801064e0 <alltraps>

80106bab <vector7>:
.globl vector7
vector7:
  pushl $0
80106bab:	6a 00                	push   $0x0
  pushl $7
80106bad:	6a 07                	push   $0x7
  jmp alltraps
80106baf:	e9 2c f9 ff ff       	jmp    801064e0 <alltraps>

80106bb4 <vector8>:
.globl vector8
vector8:
  pushl $8
80106bb4:	6a 08                	push   $0x8
  jmp alltraps
80106bb6:	e9 25 f9 ff ff       	jmp    801064e0 <alltraps>

80106bbb <vector9>:
.globl vector9
vector9:
  pushl $0
80106bbb:	6a 00                	push   $0x0
  pushl $9
80106bbd:	6a 09                	push   $0x9
  jmp alltraps
80106bbf:	e9 1c f9 ff ff       	jmp    801064e0 <alltraps>

80106bc4 <vector10>:
.globl vector10
vector10:
  pushl $10
80106bc4:	6a 0a                	push   $0xa
  jmp alltraps
80106bc6:	e9 15 f9 ff ff       	jmp    801064e0 <alltraps>

80106bcb <vector11>:
.globl vector11
vector11:
  pushl $11
80106bcb:	6a 0b                	push   $0xb
  jmp alltraps
80106bcd:	e9 0e f9 ff ff       	jmp    801064e0 <alltraps>

80106bd2 <vector12>:
.globl vector12
vector12:
  pushl $12
80106bd2:	6a 0c                	push   $0xc
  jmp alltraps
80106bd4:	e9 07 f9 ff ff       	jmp    801064e0 <alltraps>

80106bd9 <vector13>:
.globl vector13
vector13:
  pushl $13
80106bd9:	6a 0d                	push   $0xd
  jmp alltraps
80106bdb:	e9 00 f9 ff ff       	jmp    801064e0 <alltraps>

80106be0 <vector14>:
.globl vector14
vector14:
  pushl $14
80106be0:	6a 0e                	push   $0xe
  jmp alltraps
80106be2:	e9 f9 f8 ff ff       	jmp    801064e0 <alltraps>

80106be7 <vector15>:
.globl vector15
vector15:
  pushl $0
80106be7:	6a 00                	push   $0x0
  pushl $15
80106be9:	6a 0f                	push   $0xf
  jmp alltraps
80106beb:	e9 f0 f8 ff ff       	jmp    801064e0 <alltraps>

80106bf0 <vector16>:
.globl vector16
vector16:
  pushl $0
80106bf0:	6a 00                	push   $0x0
  pushl $16
80106bf2:	6a 10                	push   $0x10
  jmp alltraps
80106bf4:	e9 e7 f8 ff ff       	jmp    801064e0 <alltraps>

80106bf9 <vector17>:
.globl vector17
vector17:
  pushl $17
80106bf9:	6a 11                	push   $0x11
  jmp alltraps
80106bfb:	e9 e0 f8 ff ff       	jmp    801064e0 <alltraps>

80106c00 <vector18>:
.globl vector18
vector18:
  pushl $0
80106c00:	6a 00                	push   $0x0
  pushl $18
80106c02:	6a 12                	push   $0x12
  jmp alltraps
80106c04:	e9 d7 f8 ff ff       	jmp    801064e0 <alltraps>

80106c09 <vector19>:
.globl vector19
vector19:
  pushl $0
80106c09:	6a 00                	push   $0x0
  pushl $19
80106c0b:	6a 13                	push   $0x13
  jmp alltraps
80106c0d:	e9 ce f8 ff ff       	jmp    801064e0 <alltraps>

80106c12 <vector20>:
.globl vector20
vector20:
  pushl $0
80106c12:	6a 00                	push   $0x0
  pushl $20
80106c14:	6a 14                	push   $0x14
  jmp alltraps
80106c16:	e9 c5 f8 ff ff       	jmp    801064e0 <alltraps>

80106c1b <vector21>:
.globl vector21
vector21:
  pushl $0
80106c1b:	6a 00                	push   $0x0
  pushl $21
80106c1d:	6a 15                	push   $0x15
  jmp alltraps
80106c1f:	e9 bc f8 ff ff       	jmp    801064e0 <alltraps>

80106c24 <vector22>:
.globl vector22
vector22:
  pushl $0
80106c24:	6a 00                	push   $0x0
  pushl $22
80106c26:	6a 16                	push   $0x16
  jmp alltraps
80106c28:	e9 b3 f8 ff ff       	jmp    801064e0 <alltraps>

80106c2d <vector23>:
.globl vector23
vector23:
  pushl $0
80106c2d:	6a 00                	push   $0x0
  pushl $23
80106c2f:	6a 17                	push   $0x17
  jmp alltraps
80106c31:	e9 aa f8 ff ff       	jmp    801064e0 <alltraps>

80106c36 <vector24>:
.globl vector24
vector24:
  pushl $0
80106c36:	6a 00                	push   $0x0
  pushl $24
80106c38:	6a 18                	push   $0x18
  jmp alltraps
80106c3a:	e9 a1 f8 ff ff       	jmp    801064e0 <alltraps>

80106c3f <vector25>:
.globl vector25
vector25:
  pushl $0
80106c3f:	6a 00                	push   $0x0
  pushl $25
80106c41:	6a 19                	push   $0x19
  jmp alltraps
80106c43:	e9 98 f8 ff ff       	jmp    801064e0 <alltraps>

80106c48 <vector26>:
.globl vector26
vector26:
  pushl $0
80106c48:	6a 00                	push   $0x0
  pushl $26
80106c4a:	6a 1a                	push   $0x1a
  jmp alltraps
80106c4c:	e9 8f f8 ff ff       	jmp    801064e0 <alltraps>

80106c51 <vector27>:
.globl vector27
vector27:
  pushl $0
80106c51:	6a 00                	push   $0x0
  pushl $27
80106c53:	6a 1b                	push   $0x1b
  jmp alltraps
80106c55:	e9 86 f8 ff ff       	jmp    801064e0 <alltraps>

80106c5a <vector28>:
.globl vector28
vector28:
  pushl $0
80106c5a:	6a 00                	push   $0x0
  pushl $28
80106c5c:	6a 1c                	push   $0x1c
  jmp alltraps
80106c5e:	e9 7d f8 ff ff       	jmp    801064e0 <alltraps>

80106c63 <vector29>:
.globl vector29
vector29:
  pushl $0
80106c63:	6a 00                	push   $0x0
  pushl $29
80106c65:	6a 1d                	push   $0x1d
  jmp alltraps
80106c67:	e9 74 f8 ff ff       	jmp    801064e0 <alltraps>

80106c6c <vector30>:
.globl vector30
vector30:
  pushl $0
80106c6c:	6a 00                	push   $0x0
  pushl $30
80106c6e:	6a 1e                	push   $0x1e
  jmp alltraps
80106c70:	e9 6b f8 ff ff       	jmp    801064e0 <alltraps>

80106c75 <vector31>:
.globl vector31
vector31:
  pushl $0
80106c75:	6a 00                	push   $0x0
  pushl $31
80106c77:	6a 1f                	push   $0x1f
  jmp alltraps
80106c79:	e9 62 f8 ff ff       	jmp    801064e0 <alltraps>

80106c7e <vector32>:
.globl vector32
vector32:
  pushl $0
80106c7e:	6a 00                	push   $0x0
  pushl $32
80106c80:	6a 20                	push   $0x20
  jmp alltraps
80106c82:	e9 59 f8 ff ff       	jmp    801064e0 <alltraps>

80106c87 <vector33>:
.globl vector33
vector33:
  pushl $0
80106c87:	6a 00                	push   $0x0
  pushl $33
80106c89:	6a 21                	push   $0x21
  jmp alltraps
80106c8b:	e9 50 f8 ff ff       	jmp    801064e0 <alltraps>

80106c90 <vector34>:
.globl vector34
vector34:
  pushl $0
80106c90:	6a 00                	push   $0x0
  pushl $34
80106c92:	6a 22                	push   $0x22
  jmp alltraps
80106c94:	e9 47 f8 ff ff       	jmp    801064e0 <alltraps>

80106c99 <vector35>:
.globl vector35
vector35:
  pushl $0
80106c99:	6a 00                	push   $0x0
  pushl $35
80106c9b:	6a 23                	push   $0x23
  jmp alltraps
80106c9d:	e9 3e f8 ff ff       	jmp    801064e0 <alltraps>

80106ca2 <vector36>:
.globl vector36
vector36:
  pushl $0
80106ca2:	6a 00                	push   $0x0
  pushl $36
80106ca4:	6a 24                	push   $0x24
  jmp alltraps
80106ca6:	e9 35 f8 ff ff       	jmp    801064e0 <alltraps>

80106cab <vector37>:
.globl vector37
vector37:
  pushl $0
80106cab:	6a 00                	push   $0x0
  pushl $37
80106cad:	6a 25                	push   $0x25
  jmp alltraps
80106caf:	e9 2c f8 ff ff       	jmp    801064e0 <alltraps>

80106cb4 <vector38>:
.globl vector38
vector38:
  pushl $0
80106cb4:	6a 00                	push   $0x0
  pushl $38
80106cb6:	6a 26                	push   $0x26
  jmp alltraps
80106cb8:	e9 23 f8 ff ff       	jmp    801064e0 <alltraps>

80106cbd <vector39>:
.globl vector39
vector39:
  pushl $0
80106cbd:	6a 00                	push   $0x0
  pushl $39
80106cbf:	6a 27                	push   $0x27
  jmp alltraps
80106cc1:	e9 1a f8 ff ff       	jmp    801064e0 <alltraps>

80106cc6 <vector40>:
.globl vector40
vector40:
  pushl $0
80106cc6:	6a 00                	push   $0x0
  pushl $40
80106cc8:	6a 28                	push   $0x28
  jmp alltraps
80106cca:	e9 11 f8 ff ff       	jmp    801064e0 <alltraps>

80106ccf <vector41>:
.globl vector41
vector41:
  pushl $0
80106ccf:	6a 00                	push   $0x0
  pushl $41
80106cd1:	6a 29                	push   $0x29
  jmp alltraps
80106cd3:	e9 08 f8 ff ff       	jmp    801064e0 <alltraps>

80106cd8 <vector42>:
.globl vector42
vector42:
  pushl $0
80106cd8:	6a 00                	push   $0x0
  pushl $42
80106cda:	6a 2a                	push   $0x2a
  jmp alltraps
80106cdc:	e9 ff f7 ff ff       	jmp    801064e0 <alltraps>

80106ce1 <vector43>:
.globl vector43
vector43:
  pushl $0
80106ce1:	6a 00                	push   $0x0
  pushl $43
80106ce3:	6a 2b                	push   $0x2b
  jmp alltraps
80106ce5:	e9 f6 f7 ff ff       	jmp    801064e0 <alltraps>

80106cea <vector44>:
.globl vector44
vector44:
  pushl $0
80106cea:	6a 00                	push   $0x0
  pushl $44
80106cec:	6a 2c                	push   $0x2c
  jmp alltraps
80106cee:	e9 ed f7 ff ff       	jmp    801064e0 <alltraps>

80106cf3 <vector45>:
.globl vector45
vector45:
  pushl $0
80106cf3:	6a 00                	push   $0x0
  pushl $45
80106cf5:	6a 2d                	push   $0x2d
  jmp alltraps
80106cf7:	e9 e4 f7 ff ff       	jmp    801064e0 <alltraps>

80106cfc <vector46>:
.globl vector46
vector46:
  pushl $0
80106cfc:	6a 00                	push   $0x0
  pushl $46
80106cfe:	6a 2e                	push   $0x2e
  jmp alltraps
80106d00:	e9 db f7 ff ff       	jmp    801064e0 <alltraps>

80106d05 <vector47>:
.globl vector47
vector47:
  pushl $0
80106d05:	6a 00                	push   $0x0
  pushl $47
80106d07:	6a 2f                	push   $0x2f
  jmp alltraps
80106d09:	e9 d2 f7 ff ff       	jmp    801064e0 <alltraps>

80106d0e <vector48>:
.globl vector48
vector48:
  pushl $0
80106d0e:	6a 00                	push   $0x0
  pushl $48
80106d10:	6a 30                	push   $0x30
  jmp alltraps
80106d12:	e9 c9 f7 ff ff       	jmp    801064e0 <alltraps>

80106d17 <vector49>:
.globl vector49
vector49:
  pushl $0
80106d17:	6a 00                	push   $0x0
  pushl $49
80106d19:	6a 31                	push   $0x31
  jmp alltraps
80106d1b:	e9 c0 f7 ff ff       	jmp    801064e0 <alltraps>

80106d20 <vector50>:
.globl vector50
vector50:
  pushl $0
80106d20:	6a 00                	push   $0x0
  pushl $50
80106d22:	6a 32                	push   $0x32
  jmp alltraps
80106d24:	e9 b7 f7 ff ff       	jmp    801064e0 <alltraps>

80106d29 <vector51>:
.globl vector51
vector51:
  pushl $0
80106d29:	6a 00                	push   $0x0
  pushl $51
80106d2b:	6a 33                	push   $0x33
  jmp alltraps
80106d2d:	e9 ae f7 ff ff       	jmp    801064e0 <alltraps>

80106d32 <vector52>:
.globl vector52
vector52:
  pushl $0
80106d32:	6a 00                	push   $0x0
  pushl $52
80106d34:	6a 34                	push   $0x34
  jmp alltraps
80106d36:	e9 a5 f7 ff ff       	jmp    801064e0 <alltraps>

80106d3b <vector53>:
.globl vector53
vector53:
  pushl $0
80106d3b:	6a 00                	push   $0x0
  pushl $53
80106d3d:	6a 35                	push   $0x35
  jmp alltraps
80106d3f:	e9 9c f7 ff ff       	jmp    801064e0 <alltraps>

80106d44 <vector54>:
.globl vector54
vector54:
  pushl $0
80106d44:	6a 00                	push   $0x0
  pushl $54
80106d46:	6a 36                	push   $0x36
  jmp alltraps
80106d48:	e9 93 f7 ff ff       	jmp    801064e0 <alltraps>

80106d4d <vector55>:
.globl vector55
vector55:
  pushl $0
80106d4d:	6a 00                	push   $0x0
  pushl $55
80106d4f:	6a 37                	push   $0x37
  jmp alltraps
80106d51:	e9 8a f7 ff ff       	jmp    801064e0 <alltraps>

80106d56 <vector56>:
.globl vector56
vector56:
  pushl $0
80106d56:	6a 00                	push   $0x0
  pushl $56
80106d58:	6a 38                	push   $0x38
  jmp alltraps
80106d5a:	e9 81 f7 ff ff       	jmp    801064e0 <alltraps>

80106d5f <vector57>:
.globl vector57
vector57:
  pushl $0
80106d5f:	6a 00                	push   $0x0
  pushl $57
80106d61:	6a 39                	push   $0x39
  jmp alltraps
80106d63:	e9 78 f7 ff ff       	jmp    801064e0 <alltraps>

80106d68 <vector58>:
.globl vector58
vector58:
  pushl $0
80106d68:	6a 00                	push   $0x0
  pushl $58
80106d6a:	6a 3a                	push   $0x3a
  jmp alltraps
80106d6c:	e9 6f f7 ff ff       	jmp    801064e0 <alltraps>

80106d71 <vector59>:
.globl vector59
vector59:
  pushl $0
80106d71:	6a 00                	push   $0x0
  pushl $59
80106d73:	6a 3b                	push   $0x3b
  jmp alltraps
80106d75:	e9 66 f7 ff ff       	jmp    801064e0 <alltraps>

80106d7a <vector60>:
.globl vector60
vector60:
  pushl $0
80106d7a:	6a 00                	push   $0x0
  pushl $60
80106d7c:	6a 3c                	push   $0x3c
  jmp alltraps
80106d7e:	e9 5d f7 ff ff       	jmp    801064e0 <alltraps>

80106d83 <vector61>:
.globl vector61
vector61:
  pushl $0
80106d83:	6a 00                	push   $0x0
  pushl $61
80106d85:	6a 3d                	push   $0x3d
  jmp alltraps
80106d87:	e9 54 f7 ff ff       	jmp    801064e0 <alltraps>

80106d8c <vector62>:
.globl vector62
vector62:
  pushl $0
80106d8c:	6a 00                	push   $0x0
  pushl $62
80106d8e:	6a 3e                	push   $0x3e
  jmp alltraps
80106d90:	e9 4b f7 ff ff       	jmp    801064e0 <alltraps>

80106d95 <vector63>:
.globl vector63
vector63:
  pushl $0
80106d95:	6a 00                	push   $0x0
  pushl $63
80106d97:	6a 3f                	push   $0x3f
  jmp alltraps
80106d99:	e9 42 f7 ff ff       	jmp    801064e0 <alltraps>

80106d9e <vector64>:
.globl vector64
vector64:
  pushl $0
80106d9e:	6a 00                	push   $0x0
  pushl $64
80106da0:	6a 40                	push   $0x40
  jmp alltraps
80106da2:	e9 39 f7 ff ff       	jmp    801064e0 <alltraps>

80106da7 <vector65>:
.globl vector65
vector65:
  pushl $0
80106da7:	6a 00                	push   $0x0
  pushl $65
80106da9:	6a 41                	push   $0x41
  jmp alltraps
80106dab:	e9 30 f7 ff ff       	jmp    801064e0 <alltraps>

80106db0 <vector66>:
.globl vector66
vector66:
  pushl $0
80106db0:	6a 00                	push   $0x0
  pushl $66
80106db2:	6a 42                	push   $0x42
  jmp alltraps
80106db4:	e9 27 f7 ff ff       	jmp    801064e0 <alltraps>

80106db9 <vector67>:
.globl vector67
vector67:
  pushl $0
80106db9:	6a 00                	push   $0x0
  pushl $67
80106dbb:	6a 43                	push   $0x43
  jmp alltraps
80106dbd:	e9 1e f7 ff ff       	jmp    801064e0 <alltraps>

80106dc2 <vector68>:
.globl vector68
vector68:
  pushl $0
80106dc2:	6a 00                	push   $0x0
  pushl $68
80106dc4:	6a 44                	push   $0x44
  jmp alltraps
80106dc6:	e9 15 f7 ff ff       	jmp    801064e0 <alltraps>

80106dcb <vector69>:
.globl vector69
vector69:
  pushl $0
80106dcb:	6a 00                	push   $0x0
  pushl $69
80106dcd:	6a 45                	push   $0x45
  jmp alltraps
80106dcf:	e9 0c f7 ff ff       	jmp    801064e0 <alltraps>

80106dd4 <vector70>:
.globl vector70
vector70:
  pushl $0
80106dd4:	6a 00                	push   $0x0
  pushl $70
80106dd6:	6a 46                	push   $0x46
  jmp alltraps
80106dd8:	e9 03 f7 ff ff       	jmp    801064e0 <alltraps>

80106ddd <vector71>:
.globl vector71
vector71:
  pushl $0
80106ddd:	6a 00                	push   $0x0
  pushl $71
80106ddf:	6a 47                	push   $0x47
  jmp alltraps
80106de1:	e9 fa f6 ff ff       	jmp    801064e0 <alltraps>

80106de6 <vector72>:
.globl vector72
vector72:
  pushl $0
80106de6:	6a 00                	push   $0x0
  pushl $72
80106de8:	6a 48                	push   $0x48
  jmp alltraps
80106dea:	e9 f1 f6 ff ff       	jmp    801064e0 <alltraps>

80106def <vector73>:
.globl vector73
vector73:
  pushl $0
80106def:	6a 00                	push   $0x0
  pushl $73
80106df1:	6a 49                	push   $0x49
  jmp alltraps
80106df3:	e9 e8 f6 ff ff       	jmp    801064e0 <alltraps>

80106df8 <vector74>:
.globl vector74
vector74:
  pushl $0
80106df8:	6a 00                	push   $0x0
  pushl $74
80106dfa:	6a 4a                	push   $0x4a
  jmp alltraps
80106dfc:	e9 df f6 ff ff       	jmp    801064e0 <alltraps>

80106e01 <vector75>:
.globl vector75
vector75:
  pushl $0
80106e01:	6a 00                	push   $0x0
  pushl $75
80106e03:	6a 4b                	push   $0x4b
  jmp alltraps
80106e05:	e9 d6 f6 ff ff       	jmp    801064e0 <alltraps>

80106e0a <vector76>:
.globl vector76
vector76:
  pushl $0
80106e0a:	6a 00                	push   $0x0
  pushl $76
80106e0c:	6a 4c                	push   $0x4c
  jmp alltraps
80106e0e:	e9 cd f6 ff ff       	jmp    801064e0 <alltraps>

80106e13 <vector77>:
.globl vector77
vector77:
  pushl $0
80106e13:	6a 00                	push   $0x0
  pushl $77
80106e15:	6a 4d                	push   $0x4d
  jmp alltraps
80106e17:	e9 c4 f6 ff ff       	jmp    801064e0 <alltraps>

80106e1c <vector78>:
.globl vector78
vector78:
  pushl $0
80106e1c:	6a 00                	push   $0x0
  pushl $78
80106e1e:	6a 4e                	push   $0x4e
  jmp alltraps
80106e20:	e9 bb f6 ff ff       	jmp    801064e0 <alltraps>

80106e25 <vector79>:
.globl vector79
vector79:
  pushl $0
80106e25:	6a 00                	push   $0x0
  pushl $79
80106e27:	6a 4f                	push   $0x4f
  jmp alltraps
80106e29:	e9 b2 f6 ff ff       	jmp    801064e0 <alltraps>

80106e2e <vector80>:
.globl vector80
vector80:
  pushl $0
80106e2e:	6a 00                	push   $0x0
  pushl $80
80106e30:	6a 50                	push   $0x50
  jmp alltraps
80106e32:	e9 a9 f6 ff ff       	jmp    801064e0 <alltraps>

80106e37 <vector81>:
.globl vector81
vector81:
  pushl $0
80106e37:	6a 00                	push   $0x0
  pushl $81
80106e39:	6a 51                	push   $0x51
  jmp alltraps
80106e3b:	e9 a0 f6 ff ff       	jmp    801064e0 <alltraps>

80106e40 <vector82>:
.globl vector82
vector82:
  pushl $0
80106e40:	6a 00                	push   $0x0
  pushl $82
80106e42:	6a 52                	push   $0x52
  jmp alltraps
80106e44:	e9 97 f6 ff ff       	jmp    801064e0 <alltraps>

80106e49 <vector83>:
.globl vector83
vector83:
  pushl $0
80106e49:	6a 00                	push   $0x0
  pushl $83
80106e4b:	6a 53                	push   $0x53
  jmp alltraps
80106e4d:	e9 8e f6 ff ff       	jmp    801064e0 <alltraps>

80106e52 <vector84>:
.globl vector84
vector84:
  pushl $0
80106e52:	6a 00                	push   $0x0
  pushl $84
80106e54:	6a 54                	push   $0x54
  jmp alltraps
80106e56:	e9 85 f6 ff ff       	jmp    801064e0 <alltraps>

80106e5b <vector85>:
.globl vector85
vector85:
  pushl $0
80106e5b:	6a 00                	push   $0x0
  pushl $85
80106e5d:	6a 55                	push   $0x55
  jmp alltraps
80106e5f:	e9 7c f6 ff ff       	jmp    801064e0 <alltraps>

80106e64 <vector86>:
.globl vector86
vector86:
  pushl $0
80106e64:	6a 00                	push   $0x0
  pushl $86
80106e66:	6a 56                	push   $0x56
  jmp alltraps
80106e68:	e9 73 f6 ff ff       	jmp    801064e0 <alltraps>

80106e6d <vector87>:
.globl vector87
vector87:
  pushl $0
80106e6d:	6a 00                	push   $0x0
  pushl $87
80106e6f:	6a 57                	push   $0x57
  jmp alltraps
80106e71:	e9 6a f6 ff ff       	jmp    801064e0 <alltraps>

80106e76 <vector88>:
.globl vector88
vector88:
  pushl $0
80106e76:	6a 00                	push   $0x0
  pushl $88
80106e78:	6a 58                	push   $0x58
  jmp alltraps
80106e7a:	e9 61 f6 ff ff       	jmp    801064e0 <alltraps>

80106e7f <vector89>:
.globl vector89
vector89:
  pushl $0
80106e7f:	6a 00                	push   $0x0
  pushl $89
80106e81:	6a 59                	push   $0x59
  jmp alltraps
80106e83:	e9 58 f6 ff ff       	jmp    801064e0 <alltraps>

80106e88 <vector90>:
.globl vector90
vector90:
  pushl $0
80106e88:	6a 00                	push   $0x0
  pushl $90
80106e8a:	6a 5a                	push   $0x5a
  jmp alltraps
80106e8c:	e9 4f f6 ff ff       	jmp    801064e0 <alltraps>

80106e91 <vector91>:
.globl vector91
vector91:
  pushl $0
80106e91:	6a 00                	push   $0x0
  pushl $91
80106e93:	6a 5b                	push   $0x5b
  jmp alltraps
80106e95:	e9 46 f6 ff ff       	jmp    801064e0 <alltraps>

80106e9a <vector92>:
.globl vector92
vector92:
  pushl $0
80106e9a:	6a 00                	push   $0x0
  pushl $92
80106e9c:	6a 5c                	push   $0x5c
  jmp alltraps
80106e9e:	e9 3d f6 ff ff       	jmp    801064e0 <alltraps>

80106ea3 <vector93>:
.globl vector93
vector93:
  pushl $0
80106ea3:	6a 00                	push   $0x0
  pushl $93
80106ea5:	6a 5d                	push   $0x5d
  jmp alltraps
80106ea7:	e9 34 f6 ff ff       	jmp    801064e0 <alltraps>

80106eac <vector94>:
.globl vector94
vector94:
  pushl $0
80106eac:	6a 00                	push   $0x0
  pushl $94
80106eae:	6a 5e                	push   $0x5e
  jmp alltraps
80106eb0:	e9 2b f6 ff ff       	jmp    801064e0 <alltraps>

80106eb5 <vector95>:
.globl vector95
vector95:
  pushl $0
80106eb5:	6a 00                	push   $0x0
  pushl $95
80106eb7:	6a 5f                	push   $0x5f
  jmp alltraps
80106eb9:	e9 22 f6 ff ff       	jmp    801064e0 <alltraps>

80106ebe <vector96>:
.globl vector96
vector96:
  pushl $0
80106ebe:	6a 00                	push   $0x0
  pushl $96
80106ec0:	6a 60                	push   $0x60
  jmp alltraps
80106ec2:	e9 19 f6 ff ff       	jmp    801064e0 <alltraps>

80106ec7 <vector97>:
.globl vector97
vector97:
  pushl $0
80106ec7:	6a 00                	push   $0x0
  pushl $97
80106ec9:	6a 61                	push   $0x61
  jmp alltraps
80106ecb:	e9 10 f6 ff ff       	jmp    801064e0 <alltraps>

80106ed0 <vector98>:
.globl vector98
vector98:
  pushl $0
80106ed0:	6a 00                	push   $0x0
  pushl $98
80106ed2:	6a 62                	push   $0x62
  jmp alltraps
80106ed4:	e9 07 f6 ff ff       	jmp    801064e0 <alltraps>

80106ed9 <vector99>:
.globl vector99
vector99:
  pushl $0
80106ed9:	6a 00                	push   $0x0
  pushl $99
80106edb:	6a 63                	push   $0x63
  jmp alltraps
80106edd:	e9 fe f5 ff ff       	jmp    801064e0 <alltraps>

80106ee2 <vector100>:
.globl vector100
vector100:
  pushl $0
80106ee2:	6a 00                	push   $0x0
  pushl $100
80106ee4:	6a 64                	push   $0x64
  jmp alltraps
80106ee6:	e9 f5 f5 ff ff       	jmp    801064e0 <alltraps>

80106eeb <vector101>:
.globl vector101
vector101:
  pushl $0
80106eeb:	6a 00                	push   $0x0
  pushl $101
80106eed:	6a 65                	push   $0x65
  jmp alltraps
80106eef:	e9 ec f5 ff ff       	jmp    801064e0 <alltraps>

80106ef4 <vector102>:
.globl vector102
vector102:
  pushl $0
80106ef4:	6a 00                	push   $0x0
  pushl $102
80106ef6:	6a 66                	push   $0x66
  jmp alltraps
80106ef8:	e9 e3 f5 ff ff       	jmp    801064e0 <alltraps>

80106efd <vector103>:
.globl vector103
vector103:
  pushl $0
80106efd:	6a 00                	push   $0x0
  pushl $103
80106eff:	6a 67                	push   $0x67
  jmp alltraps
80106f01:	e9 da f5 ff ff       	jmp    801064e0 <alltraps>

80106f06 <vector104>:
.globl vector104
vector104:
  pushl $0
80106f06:	6a 00                	push   $0x0
  pushl $104
80106f08:	6a 68                	push   $0x68
  jmp alltraps
80106f0a:	e9 d1 f5 ff ff       	jmp    801064e0 <alltraps>

80106f0f <vector105>:
.globl vector105
vector105:
  pushl $0
80106f0f:	6a 00                	push   $0x0
  pushl $105
80106f11:	6a 69                	push   $0x69
  jmp alltraps
80106f13:	e9 c8 f5 ff ff       	jmp    801064e0 <alltraps>

80106f18 <vector106>:
.globl vector106
vector106:
  pushl $0
80106f18:	6a 00                	push   $0x0
  pushl $106
80106f1a:	6a 6a                	push   $0x6a
  jmp alltraps
80106f1c:	e9 bf f5 ff ff       	jmp    801064e0 <alltraps>

80106f21 <vector107>:
.globl vector107
vector107:
  pushl $0
80106f21:	6a 00                	push   $0x0
  pushl $107
80106f23:	6a 6b                	push   $0x6b
  jmp alltraps
80106f25:	e9 b6 f5 ff ff       	jmp    801064e0 <alltraps>

80106f2a <vector108>:
.globl vector108
vector108:
  pushl $0
80106f2a:	6a 00                	push   $0x0
  pushl $108
80106f2c:	6a 6c                	push   $0x6c
  jmp alltraps
80106f2e:	e9 ad f5 ff ff       	jmp    801064e0 <alltraps>

80106f33 <vector109>:
.globl vector109
vector109:
  pushl $0
80106f33:	6a 00                	push   $0x0
  pushl $109
80106f35:	6a 6d                	push   $0x6d
  jmp alltraps
80106f37:	e9 a4 f5 ff ff       	jmp    801064e0 <alltraps>

80106f3c <vector110>:
.globl vector110
vector110:
  pushl $0
80106f3c:	6a 00                	push   $0x0
  pushl $110
80106f3e:	6a 6e                	push   $0x6e
  jmp alltraps
80106f40:	e9 9b f5 ff ff       	jmp    801064e0 <alltraps>

80106f45 <vector111>:
.globl vector111
vector111:
  pushl $0
80106f45:	6a 00                	push   $0x0
  pushl $111
80106f47:	6a 6f                	push   $0x6f
  jmp alltraps
80106f49:	e9 92 f5 ff ff       	jmp    801064e0 <alltraps>

80106f4e <vector112>:
.globl vector112
vector112:
  pushl $0
80106f4e:	6a 00                	push   $0x0
  pushl $112
80106f50:	6a 70                	push   $0x70
  jmp alltraps
80106f52:	e9 89 f5 ff ff       	jmp    801064e0 <alltraps>

80106f57 <vector113>:
.globl vector113
vector113:
  pushl $0
80106f57:	6a 00                	push   $0x0
  pushl $113
80106f59:	6a 71                	push   $0x71
  jmp alltraps
80106f5b:	e9 80 f5 ff ff       	jmp    801064e0 <alltraps>

80106f60 <vector114>:
.globl vector114
vector114:
  pushl $0
80106f60:	6a 00                	push   $0x0
  pushl $114
80106f62:	6a 72                	push   $0x72
  jmp alltraps
80106f64:	e9 77 f5 ff ff       	jmp    801064e0 <alltraps>

80106f69 <vector115>:
.globl vector115
vector115:
  pushl $0
80106f69:	6a 00                	push   $0x0
  pushl $115
80106f6b:	6a 73                	push   $0x73
  jmp alltraps
80106f6d:	e9 6e f5 ff ff       	jmp    801064e0 <alltraps>

80106f72 <vector116>:
.globl vector116
vector116:
  pushl $0
80106f72:	6a 00                	push   $0x0
  pushl $116
80106f74:	6a 74                	push   $0x74
  jmp alltraps
80106f76:	e9 65 f5 ff ff       	jmp    801064e0 <alltraps>

80106f7b <vector117>:
.globl vector117
vector117:
  pushl $0
80106f7b:	6a 00                	push   $0x0
  pushl $117
80106f7d:	6a 75                	push   $0x75
  jmp alltraps
80106f7f:	e9 5c f5 ff ff       	jmp    801064e0 <alltraps>

80106f84 <vector118>:
.globl vector118
vector118:
  pushl $0
80106f84:	6a 00                	push   $0x0
  pushl $118
80106f86:	6a 76                	push   $0x76
  jmp alltraps
80106f88:	e9 53 f5 ff ff       	jmp    801064e0 <alltraps>

80106f8d <vector119>:
.globl vector119
vector119:
  pushl $0
80106f8d:	6a 00                	push   $0x0
  pushl $119
80106f8f:	6a 77                	push   $0x77
  jmp alltraps
80106f91:	e9 4a f5 ff ff       	jmp    801064e0 <alltraps>

80106f96 <vector120>:
.globl vector120
vector120:
  pushl $0
80106f96:	6a 00                	push   $0x0
  pushl $120
80106f98:	6a 78                	push   $0x78
  jmp alltraps
80106f9a:	e9 41 f5 ff ff       	jmp    801064e0 <alltraps>

80106f9f <vector121>:
.globl vector121
vector121:
  pushl $0
80106f9f:	6a 00                	push   $0x0
  pushl $121
80106fa1:	6a 79                	push   $0x79
  jmp alltraps
80106fa3:	e9 38 f5 ff ff       	jmp    801064e0 <alltraps>

80106fa8 <vector122>:
.globl vector122
vector122:
  pushl $0
80106fa8:	6a 00                	push   $0x0
  pushl $122
80106faa:	6a 7a                	push   $0x7a
  jmp alltraps
80106fac:	e9 2f f5 ff ff       	jmp    801064e0 <alltraps>

80106fb1 <vector123>:
.globl vector123
vector123:
  pushl $0
80106fb1:	6a 00                	push   $0x0
  pushl $123
80106fb3:	6a 7b                	push   $0x7b
  jmp alltraps
80106fb5:	e9 26 f5 ff ff       	jmp    801064e0 <alltraps>

80106fba <vector124>:
.globl vector124
vector124:
  pushl $0
80106fba:	6a 00                	push   $0x0
  pushl $124
80106fbc:	6a 7c                	push   $0x7c
  jmp alltraps
80106fbe:	e9 1d f5 ff ff       	jmp    801064e0 <alltraps>

80106fc3 <vector125>:
.globl vector125
vector125:
  pushl $0
80106fc3:	6a 00                	push   $0x0
  pushl $125
80106fc5:	6a 7d                	push   $0x7d
  jmp alltraps
80106fc7:	e9 14 f5 ff ff       	jmp    801064e0 <alltraps>

80106fcc <vector126>:
.globl vector126
vector126:
  pushl $0
80106fcc:	6a 00                	push   $0x0
  pushl $126
80106fce:	6a 7e                	push   $0x7e
  jmp alltraps
80106fd0:	e9 0b f5 ff ff       	jmp    801064e0 <alltraps>

80106fd5 <vector127>:
.globl vector127
vector127:
  pushl $0
80106fd5:	6a 00                	push   $0x0
  pushl $127
80106fd7:	6a 7f                	push   $0x7f
  jmp alltraps
80106fd9:	e9 02 f5 ff ff       	jmp    801064e0 <alltraps>

80106fde <vector128>:
.globl vector128
vector128:
  pushl $0
80106fde:	6a 00                	push   $0x0
  pushl $128
80106fe0:	68 80 00 00 00       	push   $0x80
  jmp alltraps
80106fe5:	e9 f6 f4 ff ff       	jmp    801064e0 <alltraps>

80106fea <vector129>:
.globl vector129
vector129:
  pushl $0
80106fea:	6a 00                	push   $0x0
  pushl $129
80106fec:	68 81 00 00 00       	push   $0x81
  jmp alltraps
80106ff1:	e9 ea f4 ff ff       	jmp    801064e0 <alltraps>

80106ff6 <vector130>:
.globl vector130
vector130:
  pushl $0
80106ff6:	6a 00                	push   $0x0
  pushl $130
80106ff8:	68 82 00 00 00       	push   $0x82
  jmp alltraps
80106ffd:	e9 de f4 ff ff       	jmp    801064e0 <alltraps>

80107002 <vector131>:
.globl vector131
vector131:
  pushl $0
80107002:	6a 00                	push   $0x0
  pushl $131
80107004:	68 83 00 00 00       	push   $0x83
  jmp alltraps
80107009:	e9 d2 f4 ff ff       	jmp    801064e0 <alltraps>

8010700e <vector132>:
.globl vector132
vector132:
  pushl $0
8010700e:	6a 00                	push   $0x0
  pushl $132
80107010:	68 84 00 00 00       	push   $0x84
  jmp alltraps
80107015:	e9 c6 f4 ff ff       	jmp    801064e0 <alltraps>

8010701a <vector133>:
.globl vector133
vector133:
  pushl $0
8010701a:	6a 00                	push   $0x0
  pushl $133
8010701c:	68 85 00 00 00       	push   $0x85
  jmp alltraps
80107021:	e9 ba f4 ff ff       	jmp    801064e0 <alltraps>

80107026 <vector134>:
.globl vector134
vector134:
  pushl $0
80107026:	6a 00                	push   $0x0
  pushl $134
80107028:	68 86 00 00 00       	push   $0x86
  jmp alltraps
8010702d:	e9 ae f4 ff ff       	jmp    801064e0 <alltraps>

80107032 <vector135>:
.globl vector135
vector135:
  pushl $0
80107032:	6a 00                	push   $0x0
  pushl $135
80107034:	68 87 00 00 00       	push   $0x87
  jmp alltraps
80107039:	e9 a2 f4 ff ff       	jmp    801064e0 <alltraps>

8010703e <vector136>:
.globl vector136
vector136:
  pushl $0
8010703e:	6a 00                	push   $0x0
  pushl $136
80107040:	68 88 00 00 00       	push   $0x88
  jmp alltraps
80107045:	e9 96 f4 ff ff       	jmp    801064e0 <alltraps>

8010704a <vector137>:
.globl vector137
vector137:
  pushl $0
8010704a:	6a 00                	push   $0x0
  pushl $137
8010704c:	68 89 00 00 00       	push   $0x89
  jmp alltraps
80107051:	e9 8a f4 ff ff       	jmp    801064e0 <alltraps>

80107056 <vector138>:
.globl vector138
vector138:
  pushl $0
80107056:	6a 00                	push   $0x0
  pushl $138
80107058:	68 8a 00 00 00       	push   $0x8a
  jmp alltraps
8010705d:	e9 7e f4 ff ff       	jmp    801064e0 <alltraps>

80107062 <vector139>:
.globl vector139
vector139:
  pushl $0
80107062:	6a 00                	push   $0x0
  pushl $139
80107064:	68 8b 00 00 00       	push   $0x8b
  jmp alltraps
80107069:	e9 72 f4 ff ff       	jmp    801064e0 <alltraps>

8010706e <vector140>:
.globl vector140
vector140:
  pushl $0
8010706e:	6a 00                	push   $0x0
  pushl $140
80107070:	68 8c 00 00 00       	push   $0x8c
  jmp alltraps
80107075:	e9 66 f4 ff ff       	jmp    801064e0 <alltraps>

8010707a <vector141>:
.globl vector141
vector141:
  pushl $0
8010707a:	6a 00                	push   $0x0
  pushl $141
8010707c:	68 8d 00 00 00       	push   $0x8d
  jmp alltraps
80107081:	e9 5a f4 ff ff       	jmp    801064e0 <alltraps>

80107086 <vector142>:
.globl vector142
vector142:
  pushl $0
80107086:	6a 00                	push   $0x0
  pushl $142
80107088:	68 8e 00 00 00       	push   $0x8e
  jmp alltraps
8010708d:	e9 4e f4 ff ff       	jmp    801064e0 <alltraps>

80107092 <vector143>:
.globl vector143
vector143:
  pushl $0
80107092:	6a 00                	push   $0x0
  pushl $143
80107094:	68 8f 00 00 00       	push   $0x8f
  jmp alltraps
80107099:	e9 42 f4 ff ff       	jmp    801064e0 <alltraps>

8010709e <vector144>:
.globl vector144
vector144:
  pushl $0
8010709e:	6a 00                	push   $0x0
  pushl $144
801070a0:	68 90 00 00 00       	push   $0x90
  jmp alltraps
801070a5:	e9 36 f4 ff ff       	jmp    801064e0 <alltraps>

801070aa <vector145>:
.globl vector145
vector145:
  pushl $0
801070aa:	6a 00                	push   $0x0
  pushl $145
801070ac:	68 91 00 00 00       	push   $0x91
  jmp alltraps
801070b1:	e9 2a f4 ff ff       	jmp    801064e0 <alltraps>

801070b6 <vector146>:
.globl vector146
vector146:
  pushl $0
801070b6:	6a 00                	push   $0x0
  pushl $146
801070b8:	68 92 00 00 00       	push   $0x92
  jmp alltraps
801070bd:	e9 1e f4 ff ff       	jmp    801064e0 <alltraps>

801070c2 <vector147>:
.globl vector147
vector147:
  pushl $0
801070c2:	6a 00                	push   $0x0
  pushl $147
801070c4:	68 93 00 00 00       	push   $0x93
  jmp alltraps
801070c9:	e9 12 f4 ff ff       	jmp    801064e0 <alltraps>

801070ce <vector148>:
.globl vector148
vector148:
  pushl $0
801070ce:	6a 00                	push   $0x0
  pushl $148
801070d0:	68 94 00 00 00       	push   $0x94
  jmp alltraps
801070d5:	e9 06 f4 ff ff       	jmp    801064e0 <alltraps>

801070da <vector149>:
.globl vector149
vector149:
  pushl $0
801070da:	6a 00                	push   $0x0
  pushl $149
801070dc:	68 95 00 00 00       	push   $0x95
  jmp alltraps
801070e1:	e9 fa f3 ff ff       	jmp    801064e0 <alltraps>

801070e6 <vector150>:
.globl vector150
vector150:
  pushl $0
801070e6:	6a 00                	push   $0x0
  pushl $150
801070e8:	68 96 00 00 00       	push   $0x96
  jmp alltraps
801070ed:	e9 ee f3 ff ff       	jmp    801064e0 <alltraps>

801070f2 <vector151>:
.globl vector151
vector151:
  pushl $0
801070f2:	6a 00                	push   $0x0
  pushl $151
801070f4:	68 97 00 00 00       	push   $0x97
  jmp alltraps
801070f9:	e9 e2 f3 ff ff       	jmp    801064e0 <alltraps>

801070fe <vector152>:
.globl vector152
vector152:
  pushl $0
801070fe:	6a 00                	push   $0x0
  pushl $152
80107100:	68 98 00 00 00       	push   $0x98
  jmp alltraps
80107105:	e9 d6 f3 ff ff       	jmp    801064e0 <alltraps>

8010710a <vector153>:
.globl vector153
vector153:
  pushl $0
8010710a:	6a 00                	push   $0x0
  pushl $153
8010710c:	68 99 00 00 00       	push   $0x99
  jmp alltraps
80107111:	e9 ca f3 ff ff       	jmp    801064e0 <alltraps>

80107116 <vector154>:
.globl vector154
vector154:
  pushl $0
80107116:	6a 00                	push   $0x0
  pushl $154
80107118:	68 9a 00 00 00       	push   $0x9a
  jmp alltraps
8010711d:	e9 be f3 ff ff       	jmp    801064e0 <alltraps>

80107122 <vector155>:
.globl vector155
vector155:
  pushl $0
80107122:	6a 00                	push   $0x0
  pushl $155
80107124:	68 9b 00 00 00       	push   $0x9b
  jmp alltraps
80107129:	e9 b2 f3 ff ff       	jmp    801064e0 <alltraps>

8010712e <vector156>:
.globl vector156
vector156:
  pushl $0
8010712e:	6a 00                	push   $0x0
  pushl $156
80107130:	68 9c 00 00 00       	push   $0x9c
  jmp alltraps
80107135:	e9 a6 f3 ff ff       	jmp    801064e0 <alltraps>

8010713a <vector157>:
.globl vector157
vector157:
  pushl $0
8010713a:	6a 00                	push   $0x0
  pushl $157
8010713c:	68 9d 00 00 00       	push   $0x9d
  jmp alltraps
80107141:	e9 9a f3 ff ff       	jmp    801064e0 <alltraps>

80107146 <vector158>:
.globl vector158
vector158:
  pushl $0
80107146:	6a 00                	push   $0x0
  pushl $158
80107148:	68 9e 00 00 00       	push   $0x9e
  jmp alltraps
8010714d:	e9 8e f3 ff ff       	jmp    801064e0 <alltraps>

80107152 <vector159>:
.globl vector159
vector159:
  pushl $0
80107152:	6a 00                	push   $0x0
  pushl $159
80107154:	68 9f 00 00 00       	push   $0x9f
  jmp alltraps
80107159:	e9 82 f3 ff ff       	jmp    801064e0 <alltraps>

8010715e <vector160>:
.globl vector160
vector160:
  pushl $0
8010715e:	6a 00                	push   $0x0
  pushl $160
80107160:	68 a0 00 00 00       	push   $0xa0
  jmp alltraps
80107165:	e9 76 f3 ff ff       	jmp    801064e0 <alltraps>

8010716a <vector161>:
.globl vector161
vector161:
  pushl $0
8010716a:	6a 00                	push   $0x0
  pushl $161
8010716c:	68 a1 00 00 00       	push   $0xa1
  jmp alltraps
80107171:	e9 6a f3 ff ff       	jmp    801064e0 <alltraps>

80107176 <vector162>:
.globl vector162
vector162:
  pushl $0
80107176:	6a 00                	push   $0x0
  pushl $162
80107178:	68 a2 00 00 00       	push   $0xa2
  jmp alltraps
8010717d:	e9 5e f3 ff ff       	jmp    801064e0 <alltraps>

80107182 <vector163>:
.globl vector163
vector163:
  pushl $0
80107182:	6a 00                	push   $0x0
  pushl $163
80107184:	68 a3 00 00 00       	push   $0xa3
  jmp alltraps
80107189:	e9 52 f3 ff ff       	jmp    801064e0 <alltraps>

8010718e <vector164>:
.globl vector164
vector164:
  pushl $0
8010718e:	6a 00                	push   $0x0
  pushl $164
80107190:	68 a4 00 00 00       	push   $0xa4
  jmp alltraps
80107195:	e9 46 f3 ff ff       	jmp    801064e0 <alltraps>

8010719a <vector165>:
.globl vector165
vector165:
  pushl $0
8010719a:	6a 00                	push   $0x0
  pushl $165
8010719c:	68 a5 00 00 00       	push   $0xa5
  jmp alltraps
801071a1:	e9 3a f3 ff ff       	jmp    801064e0 <alltraps>

801071a6 <vector166>:
.globl vector166
vector166:
  pushl $0
801071a6:	6a 00                	push   $0x0
  pushl $166
801071a8:	68 a6 00 00 00       	push   $0xa6
  jmp alltraps
801071ad:	e9 2e f3 ff ff       	jmp    801064e0 <alltraps>

801071b2 <vector167>:
.globl vector167
vector167:
  pushl $0
801071b2:	6a 00                	push   $0x0
  pushl $167
801071b4:	68 a7 00 00 00       	push   $0xa7
  jmp alltraps
801071b9:	e9 22 f3 ff ff       	jmp    801064e0 <alltraps>

801071be <vector168>:
.globl vector168
vector168:
  pushl $0
801071be:	6a 00                	push   $0x0
  pushl $168
801071c0:	68 a8 00 00 00       	push   $0xa8
  jmp alltraps
801071c5:	e9 16 f3 ff ff       	jmp    801064e0 <alltraps>

801071ca <vector169>:
.globl vector169
vector169:
  pushl $0
801071ca:	6a 00                	push   $0x0
  pushl $169
801071cc:	68 a9 00 00 00       	push   $0xa9
  jmp alltraps
801071d1:	e9 0a f3 ff ff       	jmp    801064e0 <alltraps>

801071d6 <vector170>:
.globl vector170
vector170:
  pushl $0
801071d6:	6a 00                	push   $0x0
  pushl $170
801071d8:	68 aa 00 00 00       	push   $0xaa
  jmp alltraps
801071dd:	e9 fe f2 ff ff       	jmp    801064e0 <alltraps>

801071e2 <vector171>:
.globl vector171
vector171:
  pushl $0
801071e2:	6a 00                	push   $0x0
  pushl $171
801071e4:	68 ab 00 00 00       	push   $0xab
  jmp alltraps
801071e9:	e9 f2 f2 ff ff       	jmp    801064e0 <alltraps>

801071ee <vector172>:
.globl vector172
vector172:
  pushl $0
801071ee:	6a 00                	push   $0x0
  pushl $172
801071f0:	68 ac 00 00 00       	push   $0xac
  jmp alltraps
801071f5:	e9 e6 f2 ff ff       	jmp    801064e0 <alltraps>

801071fa <vector173>:
.globl vector173
vector173:
  pushl $0
801071fa:	6a 00                	push   $0x0
  pushl $173
801071fc:	68 ad 00 00 00       	push   $0xad
  jmp alltraps
80107201:	e9 da f2 ff ff       	jmp    801064e0 <alltraps>

80107206 <vector174>:
.globl vector174
vector174:
  pushl $0
80107206:	6a 00                	push   $0x0
  pushl $174
80107208:	68 ae 00 00 00       	push   $0xae
  jmp alltraps
8010720d:	e9 ce f2 ff ff       	jmp    801064e0 <alltraps>

80107212 <vector175>:
.globl vector175
vector175:
  pushl $0
80107212:	6a 00                	push   $0x0
  pushl $175
80107214:	68 af 00 00 00       	push   $0xaf
  jmp alltraps
80107219:	e9 c2 f2 ff ff       	jmp    801064e0 <alltraps>

8010721e <vector176>:
.globl vector176
vector176:
  pushl $0
8010721e:	6a 00                	push   $0x0
  pushl $176
80107220:	68 b0 00 00 00       	push   $0xb0
  jmp alltraps
80107225:	e9 b6 f2 ff ff       	jmp    801064e0 <alltraps>

8010722a <vector177>:
.globl vector177
vector177:
  pushl $0
8010722a:	6a 00                	push   $0x0
  pushl $177
8010722c:	68 b1 00 00 00       	push   $0xb1
  jmp alltraps
80107231:	e9 aa f2 ff ff       	jmp    801064e0 <alltraps>

80107236 <vector178>:
.globl vector178
vector178:
  pushl $0
80107236:	6a 00                	push   $0x0
  pushl $178
80107238:	68 b2 00 00 00       	push   $0xb2
  jmp alltraps
8010723d:	e9 9e f2 ff ff       	jmp    801064e0 <alltraps>

80107242 <vector179>:
.globl vector179
vector179:
  pushl $0
80107242:	6a 00                	push   $0x0
  pushl $179
80107244:	68 b3 00 00 00       	push   $0xb3
  jmp alltraps
80107249:	e9 92 f2 ff ff       	jmp    801064e0 <alltraps>

8010724e <vector180>:
.globl vector180
vector180:
  pushl $0
8010724e:	6a 00                	push   $0x0
  pushl $180
80107250:	68 b4 00 00 00       	push   $0xb4
  jmp alltraps
80107255:	e9 86 f2 ff ff       	jmp    801064e0 <alltraps>

8010725a <vector181>:
.globl vector181
vector181:
  pushl $0
8010725a:	6a 00                	push   $0x0
  pushl $181
8010725c:	68 b5 00 00 00       	push   $0xb5
  jmp alltraps
80107261:	e9 7a f2 ff ff       	jmp    801064e0 <alltraps>

80107266 <vector182>:
.globl vector182
vector182:
  pushl $0
80107266:	6a 00                	push   $0x0
  pushl $182
80107268:	68 b6 00 00 00       	push   $0xb6
  jmp alltraps
8010726d:	e9 6e f2 ff ff       	jmp    801064e0 <alltraps>

80107272 <vector183>:
.globl vector183
vector183:
  pushl $0
80107272:	6a 00                	push   $0x0
  pushl $183
80107274:	68 b7 00 00 00       	push   $0xb7
  jmp alltraps
80107279:	e9 62 f2 ff ff       	jmp    801064e0 <alltraps>

8010727e <vector184>:
.globl vector184
vector184:
  pushl $0
8010727e:	6a 00                	push   $0x0
  pushl $184
80107280:	68 b8 00 00 00       	push   $0xb8
  jmp alltraps
80107285:	e9 56 f2 ff ff       	jmp    801064e0 <alltraps>

8010728a <vector185>:
.globl vector185
vector185:
  pushl $0
8010728a:	6a 00                	push   $0x0
  pushl $185
8010728c:	68 b9 00 00 00       	push   $0xb9
  jmp alltraps
80107291:	e9 4a f2 ff ff       	jmp    801064e0 <alltraps>

80107296 <vector186>:
.globl vector186
vector186:
  pushl $0
80107296:	6a 00                	push   $0x0
  pushl $186
80107298:	68 ba 00 00 00       	push   $0xba
  jmp alltraps
8010729d:	e9 3e f2 ff ff       	jmp    801064e0 <alltraps>

801072a2 <vector187>:
.globl vector187
vector187:
  pushl $0
801072a2:	6a 00                	push   $0x0
  pushl $187
801072a4:	68 bb 00 00 00       	push   $0xbb
  jmp alltraps
801072a9:	e9 32 f2 ff ff       	jmp    801064e0 <alltraps>

801072ae <vector188>:
.globl vector188
vector188:
  pushl $0
801072ae:	6a 00                	push   $0x0
  pushl $188
801072b0:	68 bc 00 00 00       	push   $0xbc
  jmp alltraps
801072b5:	e9 26 f2 ff ff       	jmp    801064e0 <alltraps>

801072ba <vector189>:
.globl vector189
vector189:
  pushl $0
801072ba:	6a 00                	push   $0x0
  pushl $189
801072bc:	68 bd 00 00 00       	push   $0xbd
  jmp alltraps
801072c1:	e9 1a f2 ff ff       	jmp    801064e0 <alltraps>

801072c6 <vector190>:
.globl vector190
vector190:
  pushl $0
801072c6:	6a 00                	push   $0x0
  pushl $190
801072c8:	68 be 00 00 00       	push   $0xbe
  jmp alltraps
801072cd:	e9 0e f2 ff ff       	jmp    801064e0 <alltraps>

801072d2 <vector191>:
.globl vector191
vector191:
  pushl $0
801072d2:	6a 00                	push   $0x0
  pushl $191
801072d4:	68 bf 00 00 00       	push   $0xbf
  jmp alltraps
801072d9:	e9 02 f2 ff ff       	jmp    801064e0 <alltraps>

801072de <vector192>:
.globl vector192
vector192:
  pushl $0
801072de:	6a 00                	push   $0x0
  pushl $192
801072e0:	68 c0 00 00 00       	push   $0xc0
  jmp alltraps
801072e5:	e9 f6 f1 ff ff       	jmp    801064e0 <alltraps>

801072ea <vector193>:
.globl vector193
vector193:
  pushl $0
801072ea:	6a 00                	push   $0x0
  pushl $193
801072ec:	68 c1 00 00 00       	push   $0xc1
  jmp alltraps
801072f1:	e9 ea f1 ff ff       	jmp    801064e0 <alltraps>

801072f6 <vector194>:
.globl vector194
vector194:
  pushl $0
801072f6:	6a 00                	push   $0x0
  pushl $194
801072f8:	68 c2 00 00 00       	push   $0xc2
  jmp alltraps
801072fd:	e9 de f1 ff ff       	jmp    801064e0 <alltraps>

80107302 <vector195>:
.globl vector195
vector195:
  pushl $0
80107302:	6a 00                	push   $0x0
  pushl $195
80107304:	68 c3 00 00 00       	push   $0xc3
  jmp alltraps
80107309:	e9 d2 f1 ff ff       	jmp    801064e0 <alltraps>

8010730e <vector196>:
.globl vector196
vector196:
  pushl $0
8010730e:	6a 00                	push   $0x0
  pushl $196
80107310:	68 c4 00 00 00       	push   $0xc4
  jmp alltraps
80107315:	e9 c6 f1 ff ff       	jmp    801064e0 <alltraps>

8010731a <vector197>:
.globl vector197
vector197:
  pushl $0
8010731a:	6a 00                	push   $0x0
  pushl $197
8010731c:	68 c5 00 00 00       	push   $0xc5
  jmp alltraps
80107321:	e9 ba f1 ff ff       	jmp    801064e0 <alltraps>

80107326 <vector198>:
.globl vector198
vector198:
  pushl $0
80107326:	6a 00                	push   $0x0
  pushl $198
80107328:	68 c6 00 00 00       	push   $0xc6
  jmp alltraps
8010732d:	e9 ae f1 ff ff       	jmp    801064e0 <alltraps>

80107332 <vector199>:
.globl vector199
vector199:
  pushl $0
80107332:	6a 00                	push   $0x0
  pushl $199
80107334:	68 c7 00 00 00       	push   $0xc7
  jmp alltraps
80107339:	e9 a2 f1 ff ff       	jmp    801064e0 <alltraps>

8010733e <vector200>:
.globl vector200
vector200:
  pushl $0
8010733e:	6a 00                	push   $0x0
  pushl $200
80107340:	68 c8 00 00 00       	push   $0xc8
  jmp alltraps
80107345:	e9 96 f1 ff ff       	jmp    801064e0 <alltraps>

8010734a <vector201>:
.globl vector201
vector201:
  pushl $0
8010734a:	6a 00                	push   $0x0
  pushl $201
8010734c:	68 c9 00 00 00       	push   $0xc9
  jmp alltraps
80107351:	e9 8a f1 ff ff       	jmp    801064e0 <alltraps>

80107356 <vector202>:
.globl vector202
vector202:
  pushl $0
80107356:	6a 00                	push   $0x0
  pushl $202
80107358:	68 ca 00 00 00       	push   $0xca
  jmp alltraps
8010735d:	e9 7e f1 ff ff       	jmp    801064e0 <alltraps>

80107362 <vector203>:
.globl vector203
vector203:
  pushl $0
80107362:	6a 00                	push   $0x0
  pushl $203
80107364:	68 cb 00 00 00       	push   $0xcb
  jmp alltraps
80107369:	e9 72 f1 ff ff       	jmp    801064e0 <alltraps>

8010736e <vector204>:
.globl vector204
vector204:
  pushl $0
8010736e:	6a 00                	push   $0x0
  pushl $204
80107370:	68 cc 00 00 00       	push   $0xcc
  jmp alltraps
80107375:	e9 66 f1 ff ff       	jmp    801064e0 <alltraps>

8010737a <vector205>:
.globl vector205
vector205:
  pushl $0
8010737a:	6a 00                	push   $0x0
  pushl $205
8010737c:	68 cd 00 00 00       	push   $0xcd
  jmp alltraps
80107381:	e9 5a f1 ff ff       	jmp    801064e0 <alltraps>

80107386 <vector206>:
.globl vector206
vector206:
  pushl $0
80107386:	6a 00                	push   $0x0
  pushl $206
80107388:	68 ce 00 00 00       	push   $0xce
  jmp alltraps
8010738d:	e9 4e f1 ff ff       	jmp    801064e0 <alltraps>

80107392 <vector207>:
.globl vector207
vector207:
  pushl $0
80107392:	6a 00                	push   $0x0
  pushl $207
80107394:	68 cf 00 00 00       	push   $0xcf
  jmp alltraps
80107399:	e9 42 f1 ff ff       	jmp    801064e0 <alltraps>

8010739e <vector208>:
.globl vector208
vector208:
  pushl $0
8010739e:	6a 00                	push   $0x0
  pushl $208
801073a0:	68 d0 00 00 00       	push   $0xd0
  jmp alltraps
801073a5:	e9 36 f1 ff ff       	jmp    801064e0 <alltraps>

801073aa <vector209>:
.globl vector209
vector209:
  pushl $0
801073aa:	6a 00                	push   $0x0
  pushl $209
801073ac:	68 d1 00 00 00       	push   $0xd1
  jmp alltraps
801073b1:	e9 2a f1 ff ff       	jmp    801064e0 <alltraps>

801073b6 <vector210>:
.globl vector210
vector210:
  pushl $0
801073b6:	6a 00                	push   $0x0
  pushl $210
801073b8:	68 d2 00 00 00       	push   $0xd2
  jmp alltraps
801073bd:	e9 1e f1 ff ff       	jmp    801064e0 <alltraps>

801073c2 <vector211>:
.globl vector211
vector211:
  pushl $0
801073c2:	6a 00                	push   $0x0
  pushl $211
801073c4:	68 d3 00 00 00       	push   $0xd3
  jmp alltraps
801073c9:	e9 12 f1 ff ff       	jmp    801064e0 <alltraps>

801073ce <vector212>:
.globl vector212
vector212:
  pushl $0
801073ce:	6a 00                	push   $0x0
  pushl $212
801073d0:	68 d4 00 00 00       	push   $0xd4
  jmp alltraps
801073d5:	e9 06 f1 ff ff       	jmp    801064e0 <alltraps>

801073da <vector213>:
.globl vector213
vector213:
  pushl $0
801073da:	6a 00                	push   $0x0
  pushl $213
801073dc:	68 d5 00 00 00       	push   $0xd5
  jmp alltraps
801073e1:	e9 fa f0 ff ff       	jmp    801064e0 <alltraps>

801073e6 <vector214>:
.globl vector214
vector214:
  pushl $0
801073e6:	6a 00                	push   $0x0
  pushl $214
801073e8:	68 d6 00 00 00       	push   $0xd6
  jmp alltraps
801073ed:	e9 ee f0 ff ff       	jmp    801064e0 <alltraps>

801073f2 <vector215>:
.globl vector215
vector215:
  pushl $0
801073f2:	6a 00                	push   $0x0
  pushl $215
801073f4:	68 d7 00 00 00       	push   $0xd7
  jmp alltraps
801073f9:	e9 e2 f0 ff ff       	jmp    801064e0 <alltraps>

801073fe <vector216>:
.globl vector216
vector216:
  pushl $0
801073fe:	6a 00                	push   $0x0
  pushl $216
80107400:	68 d8 00 00 00       	push   $0xd8
  jmp alltraps
80107405:	e9 d6 f0 ff ff       	jmp    801064e0 <alltraps>

8010740a <vector217>:
.globl vector217
vector217:
  pushl $0
8010740a:	6a 00                	push   $0x0
  pushl $217
8010740c:	68 d9 00 00 00       	push   $0xd9
  jmp alltraps
80107411:	e9 ca f0 ff ff       	jmp    801064e0 <alltraps>

80107416 <vector218>:
.globl vector218
vector218:
  pushl $0
80107416:	6a 00                	push   $0x0
  pushl $218
80107418:	68 da 00 00 00       	push   $0xda
  jmp alltraps
8010741d:	e9 be f0 ff ff       	jmp    801064e0 <alltraps>

80107422 <vector219>:
.globl vector219
vector219:
  pushl $0
80107422:	6a 00                	push   $0x0
  pushl $219
80107424:	68 db 00 00 00       	push   $0xdb
  jmp alltraps
80107429:	e9 b2 f0 ff ff       	jmp    801064e0 <alltraps>

8010742e <vector220>:
.globl vector220
vector220:
  pushl $0
8010742e:	6a 00                	push   $0x0
  pushl $220
80107430:	68 dc 00 00 00       	push   $0xdc
  jmp alltraps
80107435:	e9 a6 f0 ff ff       	jmp    801064e0 <alltraps>

8010743a <vector221>:
.globl vector221
vector221:
  pushl $0
8010743a:	6a 00                	push   $0x0
  pushl $221
8010743c:	68 dd 00 00 00       	push   $0xdd
  jmp alltraps
80107441:	e9 9a f0 ff ff       	jmp    801064e0 <alltraps>

80107446 <vector222>:
.globl vector222
vector222:
  pushl $0
80107446:	6a 00                	push   $0x0
  pushl $222
80107448:	68 de 00 00 00       	push   $0xde
  jmp alltraps
8010744d:	e9 8e f0 ff ff       	jmp    801064e0 <alltraps>

80107452 <vector223>:
.globl vector223
vector223:
  pushl $0
80107452:	6a 00                	push   $0x0
  pushl $223
80107454:	68 df 00 00 00       	push   $0xdf
  jmp alltraps
80107459:	e9 82 f0 ff ff       	jmp    801064e0 <alltraps>

8010745e <vector224>:
.globl vector224
vector224:
  pushl $0
8010745e:	6a 00                	push   $0x0
  pushl $224
80107460:	68 e0 00 00 00       	push   $0xe0
  jmp alltraps
80107465:	e9 76 f0 ff ff       	jmp    801064e0 <alltraps>

8010746a <vector225>:
.globl vector225
vector225:
  pushl $0
8010746a:	6a 00                	push   $0x0
  pushl $225
8010746c:	68 e1 00 00 00       	push   $0xe1
  jmp alltraps
80107471:	e9 6a f0 ff ff       	jmp    801064e0 <alltraps>

80107476 <vector226>:
.globl vector226
vector226:
  pushl $0
80107476:	6a 00                	push   $0x0
  pushl $226
80107478:	68 e2 00 00 00       	push   $0xe2
  jmp alltraps
8010747d:	e9 5e f0 ff ff       	jmp    801064e0 <alltraps>

80107482 <vector227>:
.globl vector227
vector227:
  pushl $0
80107482:	6a 00                	push   $0x0
  pushl $227
80107484:	68 e3 00 00 00       	push   $0xe3
  jmp alltraps
80107489:	e9 52 f0 ff ff       	jmp    801064e0 <alltraps>

8010748e <vector228>:
.globl vector228
vector228:
  pushl $0
8010748e:	6a 00                	push   $0x0
  pushl $228
80107490:	68 e4 00 00 00       	push   $0xe4
  jmp alltraps
80107495:	e9 46 f0 ff ff       	jmp    801064e0 <alltraps>

8010749a <vector229>:
.globl vector229
vector229:
  pushl $0
8010749a:	6a 00                	push   $0x0
  pushl $229
8010749c:	68 e5 00 00 00       	push   $0xe5
  jmp alltraps
801074a1:	e9 3a f0 ff ff       	jmp    801064e0 <alltraps>

801074a6 <vector230>:
.globl vector230
vector230:
  pushl $0
801074a6:	6a 00                	push   $0x0
  pushl $230
801074a8:	68 e6 00 00 00       	push   $0xe6
  jmp alltraps
801074ad:	e9 2e f0 ff ff       	jmp    801064e0 <alltraps>

801074b2 <vector231>:
.globl vector231
vector231:
  pushl $0
801074b2:	6a 00                	push   $0x0
  pushl $231
801074b4:	68 e7 00 00 00       	push   $0xe7
  jmp alltraps
801074b9:	e9 22 f0 ff ff       	jmp    801064e0 <alltraps>

801074be <vector232>:
.globl vector232
vector232:
  pushl $0
801074be:	6a 00                	push   $0x0
  pushl $232
801074c0:	68 e8 00 00 00       	push   $0xe8
  jmp alltraps
801074c5:	e9 16 f0 ff ff       	jmp    801064e0 <alltraps>

801074ca <vector233>:
.globl vector233
vector233:
  pushl $0
801074ca:	6a 00                	push   $0x0
  pushl $233
801074cc:	68 e9 00 00 00       	push   $0xe9
  jmp alltraps
801074d1:	e9 0a f0 ff ff       	jmp    801064e0 <alltraps>

801074d6 <vector234>:
.globl vector234
vector234:
  pushl $0
801074d6:	6a 00                	push   $0x0
  pushl $234
801074d8:	68 ea 00 00 00       	push   $0xea
  jmp alltraps
801074dd:	e9 fe ef ff ff       	jmp    801064e0 <alltraps>

801074e2 <vector235>:
.globl vector235
vector235:
  pushl $0
801074e2:	6a 00                	push   $0x0
  pushl $235
801074e4:	68 eb 00 00 00       	push   $0xeb
  jmp alltraps
801074e9:	e9 f2 ef ff ff       	jmp    801064e0 <alltraps>

801074ee <vector236>:
.globl vector236
vector236:
  pushl $0
801074ee:	6a 00                	push   $0x0
  pushl $236
801074f0:	68 ec 00 00 00       	push   $0xec
  jmp alltraps
801074f5:	e9 e6 ef ff ff       	jmp    801064e0 <alltraps>

801074fa <vector237>:
.globl vector237
vector237:
  pushl $0
801074fa:	6a 00                	push   $0x0
  pushl $237
801074fc:	68 ed 00 00 00       	push   $0xed
  jmp alltraps
80107501:	e9 da ef ff ff       	jmp    801064e0 <alltraps>

80107506 <vector238>:
.globl vector238
vector238:
  pushl $0
80107506:	6a 00                	push   $0x0
  pushl $238
80107508:	68 ee 00 00 00       	push   $0xee
  jmp alltraps
8010750d:	e9 ce ef ff ff       	jmp    801064e0 <alltraps>

80107512 <vector239>:
.globl vector239
vector239:
  pushl $0
80107512:	6a 00                	push   $0x0
  pushl $239
80107514:	68 ef 00 00 00       	push   $0xef
  jmp alltraps
80107519:	e9 c2 ef ff ff       	jmp    801064e0 <alltraps>

8010751e <vector240>:
.globl vector240
vector240:
  pushl $0
8010751e:	6a 00                	push   $0x0
  pushl $240
80107520:	68 f0 00 00 00       	push   $0xf0
  jmp alltraps
80107525:	e9 b6 ef ff ff       	jmp    801064e0 <alltraps>

8010752a <vector241>:
.globl vector241
vector241:
  pushl $0
8010752a:	6a 00                	push   $0x0
  pushl $241
8010752c:	68 f1 00 00 00       	push   $0xf1
  jmp alltraps
80107531:	e9 aa ef ff ff       	jmp    801064e0 <alltraps>

80107536 <vector242>:
.globl vector242
vector242:
  pushl $0
80107536:	6a 00                	push   $0x0
  pushl $242
80107538:	68 f2 00 00 00       	push   $0xf2
  jmp alltraps
8010753d:	e9 9e ef ff ff       	jmp    801064e0 <alltraps>

80107542 <vector243>:
.globl vector243
vector243:
  pushl $0
80107542:	6a 00                	push   $0x0
  pushl $243
80107544:	68 f3 00 00 00       	push   $0xf3
  jmp alltraps
80107549:	e9 92 ef ff ff       	jmp    801064e0 <alltraps>

8010754e <vector244>:
.globl vector244
vector244:
  pushl $0
8010754e:	6a 00                	push   $0x0
  pushl $244
80107550:	68 f4 00 00 00       	push   $0xf4
  jmp alltraps
80107555:	e9 86 ef ff ff       	jmp    801064e0 <alltraps>

8010755a <vector245>:
.globl vector245
vector245:
  pushl $0
8010755a:	6a 00                	push   $0x0
  pushl $245
8010755c:	68 f5 00 00 00       	push   $0xf5
  jmp alltraps
80107561:	e9 7a ef ff ff       	jmp    801064e0 <alltraps>

80107566 <vector246>:
.globl vector246
vector246:
  pushl $0
80107566:	6a 00                	push   $0x0
  pushl $246
80107568:	68 f6 00 00 00       	push   $0xf6
  jmp alltraps
8010756d:	e9 6e ef ff ff       	jmp    801064e0 <alltraps>

80107572 <vector247>:
.globl vector247
vector247:
  pushl $0
80107572:	6a 00                	push   $0x0
  pushl $247
80107574:	68 f7 00 00 00       	push   $0xf7
  jmp alltraps
80107579:	e9 62 ef ff ff       	jmp    801064e0 <alltraps>

8010757e <vector248>:
.globl vector248
vector248:
  pushl $0
8010757e:	6a 00                	push   $0x0
  pushl $248
80107580:	68 f8 00 00 00       	push   $0xf8
  jmp alltraps
80107585:	e9 56 ef ff ff       	jmp    801064e0 <alltraps>

8010758a <vector249>:
.globl vector249
vector249:
  pushl $0
8010758a:	6a 00                	push   $0x0
  pushl $249
8010758c:	68 f9 00 00 00       	push   $0xf9
  jmp alltraps
80107591:	e9 4a ef ff ff       	jmp    801064e0 <alltraps>

80107596 <vector250>:
.globl vector250
vector250:
  pushl $0
80107596:	6a 00                	push   $0x0
  pushl $250
80107598:	68 fa 00 00 00       	push   $0xfa
  jmp alltraps
8010759d:	e9 3e ef ff ff       	jmp    801064e0 <alltraps>

801075a2 <vector251>:
.globl vector251
vector251:
  pushl $0
801075a2:	6a 00                	push   $0x0
  pushl $251
801075a4:	68 fb 00 00 00       	push   $0xfb
  jmp alltraps
801075a9:	e9 32 ef ff ff       	jmp    801064e0 <alltraps>

801075ae <vector252>:
.globl vector252
vector252:
  pushl $0
801075ae:	6a 00                	push   $0x0
  pushl $252
801075b0:	68 fc 00 00 00       	push   $0xfc
  jmp alltraps
801075b5:	e9 26 ef ff ff       	jmp    801064e0 <alltraps>

801075ba <vector253>:
.globl vector253
vector253:
  pushl $0
801075ba:	6a 00                	push   $0x0
  pushl $253
801075bc:	68 fd 00 00 00       	push   $0xfd
  jmp alltraps
801075c1:	e9 1a ef ff ff       	jmp    801064e0 <alltraps>

801075c6 <vector254>:
.globl vector254
vector254:
  pushl $0
801075c6:	6a 00                	push   $0x0
  pushl $254
801075c8:	68 fe 00 00 00       	push   $0xfe
  jmp alltraps
801075cd:	e9 0e ef ff ff       	jmp    801064e0 <alltraps>

801075d2 <vector255>:
.globl vector255
vector255:
  pushl $0
801075d2:	6a 00                	push   $0x0
  pushl $255
801075d4:	68 ff 00 00 00       	push   $0xff
  jmp alltraps
801075d9:	e9 02 ef ff ff       	jmp    801064e0 <alltraps>

801075de <lgdt>:
{
801075de:	55                   	push   %ebp
801075df:	89 e5                	mov    %esp,%ebp
801075e1:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
801075e4:	8b 45 0c             	mov    0xc(%ebp),%eax
801075e7:	83 e8 01             	sub    $0x1,%eax
801075ea:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
801075ee:	8b 45 08             	mov    0x8(%ebp),%eax
801075f1:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
801075f5:	8b 45 08             	mov    0x8(%ebp),%eax
801075f8:	c1 e8 10             	shr    $0x10,%eax
801075fb:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lgdt (%0)" : : "r" (pd));
801075ff:	8d 45 fa             	lea    -0x6(%ebp),%eax
80107602:	0f 01 10             	lgdtl  (%eax)
}
80107605:	90                   	nop
80107606:	c9                   	leave
80107607:	c3                   	ret

80107608 <ltr>:
{
80107608:	55                   	push   %ebp
80107609:	89 e5                	mov    %esp,%ebp
8010760b:	83 ec 04             	sub    $0x4,%esp
8010760e:	8b 45 08             	mov    0x8(%ebp),%eax
80107611:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("ltr %0" : : "r" (sel));
80107615:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80107619:	0f 00 d8             	ltr    %eax
}
8010761c:	90                   	nop
8010761d:	c9                   	leave
8010761e:	c3                   	ret

8010761f <lcr3>:

static inline void
lcr3(uint val)
{
8010761f:	55                   	push   %ebp
80107620:	89 e5                	mov    %esp,%ebp
  asm volatile("movl %0,%%cr3" : : "r" (val));
80107622:	8b 45 08             	mov    0x8(%ebp),%eax
80107625:	0f 22 d8             	mov    %eax,%cr3
}
80107628:	90                   	nop
80107629:	5d                   	pop    %ebp
8010762a:	c3                   	ret

8010762b <seginit>:
extern struct gpu gpu;
// Set up CPU's kernel segment descriptors.
// Run once on entry on each CPU.
void
seginit(void)
{
8010762b:	55                   	push   %ebp
8010762c:	89 e5                	mov    %esp,%ebp
8010762e:	83 ec 18             	sub    $0x18,%esp

  // Map "logical" addresses to virtual addresses using identity map.
  // Cannot share a CODE descriptor for both kernel and user
  // because it would have to have DPL_USR, but the CPU forbids
  // an interrupt from CPL=0 to DPL=3.
  c = &cpus[cpuid()];
80107631:	e8 49 c8 ff ff       	call   80103e7f <cpuid>
80107636:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
8010763c:	05 c0 9c 11 80       	add    $0x80119cc0,%eax
80107641:	89 45 f4             	mov    %eax,-0xc(%ebp)

  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
80107644:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107647:	66 c7 40 78 ff ff    	movw   $0xffff,0x78(%eax)
8010764d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107650:	66 c7 40 7a 00 00    	movw   $0x0,0x7a(%eax)
80107656:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107659:	c6 40 7c 00          	movb   $0x0,0x7c(%eax)
8010765d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107660:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107664:	83 e2 f0             	and    $0xfffffff0,%edx
80107667:	83 ca 0a             	or     $0xa,%edx
8010766a:	88 50 7d             	mov    %dl,0x7d(%eax)
8010766d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107670:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107674:	83 ca 10             	or     $0x10,%edx
80107677:	88 50 7d             	mov    %dl,0x7d(%eax)
8010767a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010767d:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107681:	83 e2 9f             	and    $0xffffff9f,%edx
80107684:	88 50 7d             	mov    %dl,0x7d(%eax)
80107687:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010768a:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
8010768e:	83 ca 80             	or     $0xffffff80,%edx
80107691:	88 50 7d             	mov    %dl,0x7d(%eax)
80107694:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107697:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
8010769b:	83 ca 0f             	or     $0xf,%edx
8010769e:	88 50 7e             	mov    %dl,0x7e(%eax)
801076a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076a4:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801076a8:	83 e2 ef             	and    $0xffffffef,%edx
801076ab:	88 50 7e             	mov    %dl,0x7e(%eax)
801076ae:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076b1:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801076b5:	83 e2 df             	and    $0xffffffdf,%edx
801076b8:	88 50 7e             	mov    %dl,0x7e(%eax)
801076bb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076be:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801076c2:	83 ca 40             	or     $0x40,%edx
801076c5:	88 50 7e             	mov    %dl,0x7e(%eax)
801076c8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076cb:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801076cf:	83 ca 80             	or     $0xffffff80,%edx
801076d2:	88 50 7e             	mov    %dl,0x7e(%eax)
801076d5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076d8:	c6 40 7f 00          	movb   $0x0,0x7f(%eax)
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
801076dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076df:	66 c7 80 80 00 00 00 	movw   $0xffff,0x80(%eax)
801076e6:	ff ff 
801076e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076eb:	66 c7 80 82 00 00 00 	movw   $0x0,0x82(%eax)
801076f2:	00 00 
801076f4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076f7:	c6 80 84 00 00 00 00 	movb   $0x0,0x84(%eax)
801076fe:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107701:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107708:	83 e2 f0             	and    $0xfffffff0,%edx
8010770b:	83 ca 02             	or     $0x2,%edx
8010770e:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107714:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107717:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
8010771e:	83 ca 10             	or     $0x10,%edx
80107721:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107727:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010772a:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107731:	83 e2 9f             	and    $0xffffff9f,%edx
80107734:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
8010773a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010773d:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107744:	83 ca 80             	or     $0xffffff80,%edx
80107747:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
8010774d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107750:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107757:	83 ca 0f             	or     $0xf,%edx
8010775a:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107760:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107763:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
8010776a:	83 e2 ef             	and    $0xffffffef,%edx
8010776d:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107773:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107776:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
8010777d:	83 e2 df             	and    $0xffffffdf,%edx
80107780:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107786:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107789:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107790:	83 ca 40             	or     $0x40,%edx
80107793:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107799:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010779c:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
801077a3:	83 ca 80             	or     $0xffffff80,%edx
801077a6:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
801077ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077af:	c6 80 87 00 00 00 00 	movb   $0x0,0x87(%eax)
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
801077b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077b9:	66 c7 80 88 00 00 00 	movw   $0xffff,0x88(%eax)
801077c0:	ff ff 
801077c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077c5:	66 c7 80 8a 00 00 00 	movw   $0x0,0x8a(%eax)
801077cc:	00 00 
801077ce:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077d1:	c6 80 8c 00 00 00 00 	movb   $0x0,0x8c(%eax)
801077d8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077db:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
801077e2:	83 e2 f0             	and    $0xfffffff0,%edx
801077e5:	83 ca 0a             	or     $0xa,%edx
801077e8:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
801077ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077f1:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
801077f8:	83 ca 10             	or     $0x10,%edx
801077fb:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107801:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107804:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
8010780b:	83 ca 60             	or     $0x60,%edx
8010780e:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107814:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107817:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
8010781e:	83 ca 80             	or     $0xffffff80,%edx
80107821:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107827:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010782a:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107831:	83 ca 0f             	or     $0xf,%edx
80107834:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
8010783a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010783d:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107844:	83 e2 ef             	and    $0xffffffef,%edx
80107847:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
8010784d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107850:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107857:	83 e2 df             	and    $0xffffffdf,%edx
8010785a:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107860:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107863:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
8010786a:	83 ca 40             	or     $0x40,%edx
8010786d:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107873:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107876:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
8010787d:	83 ca 80             	or     $0xffffff80,%edx
80107880:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107886:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107889:	c6 80 8f 00 00 00 00 	movb   $0x0,0x8f(%eax)
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
80107890:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107893:	66 c7 80 90 00 00 00 	movw   $0xffff,0x90(%eax)
8010789a:	ff ff 
8010789c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010789f:	66 c7 80 92 00 00 00 	movw   $0x0,0x92(%eax)
801078a6:	00 00 
801078a8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078ab:	c6 80 94 00 00 00 00 	movb   $0x0,0x94(%eax)
801078b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078b5:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801078bc:	83 e2 f0             	and    $0xfffffff0,%edx
801078bf:	83 ca 02             	or     $0x2,%edx
801078c2:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
801078c8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078cb:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801078d2:	83 ca 10             	or     $0x10,%edx
801078d5:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
801078db:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078de:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801078e5:	83 ca 60             	or     $0x60,%edx
801078e8:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
801078ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078f1:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801078f8:	83 ca 80             	or     $0xffffff80,%edx
801078fb:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107901:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107904:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
8010790b:	83 ca 0f             	or     $0xf,%edx
8010790e:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107914:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107917:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
8010791e:	83 e2 ef             	and    $0xffffffef,%edx
80107921:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107927:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010792a:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107931:	83 e2 df             	and    $0xffffffdf,%edx
80107934:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
8010793a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010793d:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107944:	83 ca 40             	or     $0x40,%edx
80107947:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
8010794d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107950:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107957:	83 ca 80             	or     $0xffffff80,%edx
8010795a:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107960:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107963:	c6 80 97 00 00 00 00 	movb   $0x0,0x97(%eax)
  lgdt(c->gdt, sizeof(c->gdt));
8010796a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010796d:	83 c0 70             	add    $0x70,%eax
80107970:	83 ec 08             	sub    $0x8,%esp
80107973:	6a 30                	push   $0x30
80107975:	50                   	push   %eax
80107976:	e8 63 fc ff ff       	call   801075de <lgdt>
8010797b:	83 c4 10             	add    $0x10,%esp
}
8010797e:	90                   	nop
8010797f:	c9                   	leave
80107980:	c3                   	ret

80107981 <walkpgdir>:
// Return the address of the PTE in page table pgdir
// that corresponds to virtual address va.  If alloc!=0,
// create any required page table pages.
static pte_t *
walkpgdir(pde_t *pgdir, const void *va, int alloc)
{
80107981:	55                   	push   %ebp
80107982:	89 e5                	mov    %esp,%ebp
80107984:	83 ec 18             	sub    $0x18,%esp
  pde_t *pde;
  pte_t *pgtab;

  pde = &pgdir[PDX(va)];
80107987:	8b 45 0c             	mov    0xc(%ebp),%eax
8010798a:	c1 e8 16             	shr    $0x16,%eax
8010798d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107994:	8b 45 08             	mov    0x8(%ebp),%eax
80107997:	01 d0                	add    %edx,%eax
80107999:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(*pde & PTE_P){
8010799c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010799f:	8b 00                	mov    (%eax),%eax
801079a1:	83 e0 01             	and    $0x1,%eax
801079a4:	85 c0                	test   %eax,%eax
801079a6:	74 14                	je     801079bc <walkpgdir+0x3b>
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
801079a8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801079ab:	8b 00                	mov    (%eax),%eax
801079ad:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801079b2:	05 00 00 00 80       	add    $0x80000000,%eax
801079b7:	89 45 f4             	mov    %eax,-0xc(%ebp)
801079ba:	eb 42                	jmp    801079fe <walkpgdir+0x7d>
  } else {
    if(!alloc || (pgtab = (pte_t*)kalloc()) == 0)
801079bc:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801079c0:	74 0e                	je     801079d0 <walkpgdir+0x4f>
801079c2:	e8 c3 b2 ff ff       	call   80102c8a <kalloc>
801079c7:	89 45 f4             	mov    %eax,-0xc(%ebp)
801079ca:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801079ce:	75 07                	jne    801079d7 <walkpgdir+0x56>
      return 0;
801079d0:	b8 00 00 00 00       	mov    $0x0,%eax
801079d5:	eb 3e                	jmp    80107a15 <walkpgdir+0x94>
    // Make sure all those PTE_P bits are zero.
    memset(pgtab, 0, PGSIZE);
801079d7:	83 ec 04             	sub    $0x4,%esp
801079da:	68 00 10 00 00       	push   $0x1000
801079df:	6a 00                	push   $0x0
801079e1:	ff 75 f4             	push   -0xc(%ebp)
801079e4:	e8 dc d6 ff ff       	call   801050c5 <memset>
801079e9:	83 c4 10             	add    $0x10,%esp
    // The permissions here are overly generous, but they can
    // be further restricted by the permissions in the page table
    // entries, if necessary.
    *pde = V2P(pgtab) | PTE_P | PTE_W | PTE_U;
801079ec:	8b 45 f4             	mov    -0xc(%ebp),%eax
801079ef:	05 00 00 00 80       	add    $0x80000000,%eax
801079f4:	83 c8 07             	or     $0x7,%eax
801079f7:	89 c2                	mov    %eax,%edx
801079f9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801079fc:	89 10                	mov    %edx,(%eax)
  }
  return &pgtab[PTX(va)];
801079fe:	8b 45 0c             	mov    0xc(%ebp),%eax
80107a01:	c1 e8 0c             	shr    $0xc,%eax
80107a04:	25 ff 03 00 00       	and    $0x3ff,%eax
80107a09:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107a10:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107a13:	01 d0                	add    %edx,%eax
}
80107a15:	c9                   	leave
80107a16:	c3                   	ret

80107a17 <mappages>:
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa. va and size might not
// be page-aligned.
static int
mappages(pde_t *pgdir, void *va, uint size, uint pa, int perm)
{
80107a17:	55                   	push   %ebp
80107a18:	89 e5                	mov    %esp,%ebp
80107a1a:	83 ec 18             	sub    $0x18,%esp
  char *a, *last;
  pte_t *pte;

  a = (char*)PGROUNDDOWN((uint)va);
80107a1d:	8b 45 0c             	mov    0xc(%ebp),%eax
80107a20:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107a25:	89 45 f4             	mov    %eax,-0xc(%ebp)
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
80107a28:	8b 55 0c             	mov    0xc(%ebp),%edx
80107a2b:	8b 45 10             	mov    0x10(%ebp),%eax
80107a2e:	01 d0                	add    %edx,%eax
80107a30:	83 e8 01             	sub    $0x1,%eax
80107a33:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107a38:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(;;){
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
80107a3b:	83 ec 04             	sub    $0x4,%esp
80107a3e:	6a 01                	push   $0x1
80107a40:	ff 75 f4             	push   -0xc(%ebp)
80107a43:	ff 75 08             	push   0x8(%ebp)
80107a46:	e8 36 ff ff ff       	call   80107981 <walkpgdir>
80107a4b:	83 c4 10             	add    $0x10,%esp
80107a4e:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107a51:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107a55:	75 07                	jne    80107a5e <mappages+0x47>
      return -1;
80107a57:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107a5c:	eb 47                	jmp    80107aa5 <mappages+0x8e>
    if(*pte & PTE_P)
80107a5e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107a61:	8b 00                	mov    (%eax),%eax
80107a63:	83 e0 01             	and    $0x1,%eax
80107a66:	85 c0                	test   %eax,%eax
80107a68:	74 0d                	je     80107a77 <mappages+0x60>
      panic("remap");
80107a6a:	83 ec 0c             	sub    $0xc,%esp
80107a6d:	68 ac ac 10 80       	push   $0x8010acac
80107a72:	e8 32 8b ff ff       	call   801005a9 <panic>
    *pte = pa | perm | PTE_P;
80107a77:	8b 45 18             	mov    0x18(%ebp),%eax
80107a7a:	0b 45 14             	or     0x14(%ebp),%eax
80107a7d:	83 c8 01             	or     $0x1,%eax
80107a80:	89 c2                	mov    %eax,%edx
80107a82:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107a85:	89 10                	mov    %edx,(%eax)
    if(a == last)
80107a87:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107a8a:	3b 45 f0             	cmp    -0x10(%ebp),%eax
80107a8d:	74 10                	je     80107a9f <mappages+0x88>
      break;
    a += PGSIZE;
80107a8f:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
    pa += PGSIZE;
80107a96:	81 45 14 00 10 00 00 	addl   $0x1000,0x14(%ebp)
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
80107a9d:	eb 9c                	jmp    80107a3b <mappages+0x24>
      break;
80107a9f:	90                   	nop
  }
  return 0;
80107aa0:	b8 00 00 00 00       	mov    $0x0,%eax
}
80107aa5:	c9                   	leave
80107aa6:	c3                   	ret

80107aa7 <setupkvm>:
};

// Set up kernel part of a page table.
pde_t*
setupkvm(void)
{
80107aa7:	55                   	push   %ebp
80107aa8:	89 e5                	mov    %esp,%ebp
80107aaa:	53                   	push   %ebx
80107aab:	83 ec 24             	sub    $0x24,%esp
  pde_t *pgdir;
  struct kmap *k;
  k = kmap;
80107aae:	c7 45 f4 a0 f4 10 80 	movl   $0x8010f4a0,-0xc(%ebp)
  struct kmap vram = { (void*)(DEVSPACE - gpu.vram_size),gpu.pvram_addr,gpu.pvram_addr+gpu.vram_size, PTE_W};
80107ab5:	a1 90 9f 11 80       	mov    0x80119f90,%eax
80107aba:	ba 00 00 00 fe       	mov    $0xfe000000,%edx
80107abf:	29 c2                	sub    %eax,%edx
80107ac1:	89 d0                	mov    %edx,%eax
80107ac3:	89 45 e0             	mov    %eax,-0x20(%ebp)
80107ac6:	a1 88 9f 11 80       	mov    0x80119f88,%eax
80107acb:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80107ace:	8b 15 88 9f 11 80    	mov    0x80119f88,%edx
80107ad4:	a1 90 9f 11 80       	mov    0x80119f90,%eax
80107ad9:	01 d0                	add    %edx,%eax
80107adb:	89 45 e8             	mov    %eax,-0x18(%ebp)
80107ade:	c7 45 ec 02 00 00 00 	movl   $0x2,-0x14(%ebp)
  k[3] = vram;
80107ae5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ae8:	83 c0 30             	add    $0x30,%eax
80107aeb:	8b 55 e0             	mov    -0x20(%ebp),%edx
80107aee:	89 10                	mov    %edx,(%eax)
80107af0:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80107af3:	89 50 04             	mov    %edx,0x4(%eax)
80107af6:	8b 55 e8             	mov    -0x18(%ebp),%edx
80107af9:	89 50 08             	mov    %edx,0x8(%eax)
80107afc:	8b 55 ec             	mov    -0x14(%ebp),%edx
80107aff:	89 50 0c             	mov    %edx,0xc(%eax)
  if((pgdir = (pde_t*)kalloc()) == 0){
80107b02:	e8 83 b1 ff ff       	call   80102c8a <kalloc>
80107b07:	89 45 f0             	mov    %eax,-0x10(%ebp)
80107b0a:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107b0e:	75 07                	jne    80107b17 <setupkvm+0x70>
    return 0;
80107b10:	b8 00 00 00 00       	mov    $0x0,%eax
80107b15:	eb 78                	jmp    80107b8f <setupkvm+0xe8>
  }
  memset(pgdir, 0, PGSIZE);
80107b17:	83 ec 04             	sub    $0x4,%esp
80107b1a:	68 00 10 00 00       	push   $0x1000
80107b1f:	6a 00                	push   $0x0
80107b21:	ff 75 f0             	push   -0x10(%ebp)
80107b24:	e8 9c d5 ff ff       	call   801050c5 <memset>
80107b29:	83 c4 10             	add    $0x10,%esp
  if (P2V(PHYSTOP) > (void*)DEVSPACE)
    panic("PHYSTOP too high");
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80107b2c:	c7 45 f4 a0 f4 10 80 	movl   $0x8010f4a0,-0xc(%ebp)
80107b33:	eb 4e                	jmp    80107b83 <setupkvm+0xdc>
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80107b35:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b38:	8b 48 0c             	mov    0xc(%eax),%ecx
                (uint)k->phys_start, k->perm) < 0) {
80107b3b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b3e:	8b 50 04             	mov    0x4(%eax),%edx
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80107b41:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b44:	8b 58 08             	mov    0x8(%eax),%ebx
80107b47:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b4a:	8b 40 04             	mov    0x4(%eax),%eax
80107b4d:	29 c3                	sub    %eax,%ebx
80107b4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b52:	8b 00                	mov    (%eax),%eax
80107b54:	83 ec 0c             	sub    $0xc,%esp
80107b57:	51                   	push   %ecx
80107b58:	52                   	push   %edx
80107b59:	53                   	push   %ebx
80107b5a:	50                   	push   %eax
80107b5b:	ff 75 f0             	push   -0x10(%ebp)
80107b5e:	e8 b4 fe ff ff       	call   80107a17 <mappages>
80107b63:	83 c4 20             	add    $0x20,%esp
80107b66:	85 c0                	test   %eax,%eax
80107b68:	79 15                	jns    80107b7f <setupkvm+0xd8>
      freevm(pgdir);
80107b6a:	83 ec 0c             	sub    $0xc,%esp
80107b6d:	ff 75 f0             	push   -0x10(%ebp)
80107b70:	e8 f5 04 00 00       	call   8010806a <freevm>
80107b75:	83 c4 10             	add    $0x10,%esp
      return 0;
80107b78:	b8 00 00 00 00       	mov    $0x0,%eax
80107b7d:	eb 10                	jmp    80107b8f <setupkvm+0xe8>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80107b7f:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80107b83:	81 7d f4 00 f5 10 80 	cmpl   $0x8010f500,-0xc(%ebp)
80107b8a:	72 a9                	jb     80107b35 <setupkvm+0x8e>
    }
  return pgdir;
80107b8c:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80107b8f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80107b92:	c9                   	leave
80107b93:	c3                   	ret

80107b94 <kvmalloc>:

// Allocate one page table for the machine for the kernel address
// space for scheduler processes.
void
kvmalloc(void)
{
80107b94:	55                   	push   %ebp
80107b95:	89 e5                	mov    %esp,%ebp
80107b97:	83 ec 08             	sub    $0x8,%esp
  kpgdir = setupkvm();
80107b9a:	e8 08 ff ff ff       	call   80107aa7 <setupkvm>
80107b9f:	a3 bc 9c 11 80       	mov    %eax,0x80119cbc
  switchkvm();
80107ba4:	e8 03 00 00 00       	call   80107bac <switchkvm>
}
80107ba9:	90                   	nop
80107baa:	c9                   	leave
80107bab:	c3                   	ret

80107bac <switchkvm>:

// Switch h/w page table register to the kernel-only page table,
// for when no process is running.
void
switchkvm(void)
{
80107bac:	55                   	push   %ebp
80107bad:	89 e5                	mov    %esp,%ebp
  lcr3(V2P(kpgdir));   // switch to the kernel page table
80107baf:	a1 bc 9c 11 80       	mov    0x80119cbc,%eax
80107bb4:	05 00 00 00 80       	add    $0x80000000,%eax
80107bb9:	50                   	push   %eax
80107bba:	e8 60 fa ff ff       	call   8010761f <lcr3>
80107bbf:	83 c4 04             	add    $0x4,%esp
}
80107bc2:	90                   	nop
80107bc3:	c9                   	leave
80107bc4:	c3                   	ret

80107bc5 <switchuvm>:

// Switch TSS and h/w page table to correspond to process p.
void
switchuvm(struct proc *p)
{
80107bc5:	55                   	push   %ebp
80107bc6:	89 e5                	mov    %esp,%ebp
80107bc8:	56                   	push   %esi
80107bc9:	53                   	push   %ebx
80107bca:	83 ec 10             	sub    $0x10,%esp
  if(p == 0)
80107bcd:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80107bd1:	75 0d                	jne    80107be0 <switchuvm+0x1b>
    panic("switchuvm: no process");
80107bd3:	83 ec 0c             	sub    $0xc,%esp
80107bd6:	68 b2 ac 10 80       	push   $0x8010acb2
80107bdb:	e8 c9 89 ff ff       	call   801005a9 <panic>
  if(p->kstack == 0)
80107be0:	8b 45 08             	mov    0x8(%ebp),%eax
80107be3:	8b 40 08             	mov    0x8(%eax),%eax
80107be6:	85 c0                	test   %eax,%eax
80107be8:	75 0d                	jne    80107bf7 <switchuvm+0x32>
    panic("switchuvm: no kstack");
80107bea:	83 ec 0c             	sub    $0xc,%esp
80107bed:	68 c8 ac 10 80       	push   $0x8010acc8
80107bf2:	e8 b2 89 ff ff       	call   801005a9 <panic>
  if(p->pgdir == 0)
80107bf7:	8b 45 08             	mov    0x8(%ebp),%eax
80107bfa:	8b 40 04             	mov    0x4(%eax),%eax
80107bfd:	85 c0                	test   %eax,%eax
80107bff:	75 0d                	jne    80107c0e <switchuvm+0x49>
    panic("switchuvm: no pgdir");
80107c01:	83 ec 0c             	sub    $0xc,%esp
80107c04:	68 dd ac 10 80       	push   $0x8010acdd
80107c09:	e8 9b 89 ff ff       	call   801005a9 <panic>

  pushcli();
80107c0e:	e8 a7 d3 ff ff       	call   80104fba <pushcli>
  mycpu()->gdt[SEG_TSS] = SEG16(STS_T32A, &mycpu()->ts,
80107c13:	e8 82 c2 ff ff       	call   80103e9a <mycpu>
80107c18:	89 c3                	mov    %eax,%ebx
80107c1a:	e8 7b c2 ff ff       	call   80103e9a <mycpu>
80107c1f:	83 c0 08             	add    $0x8,%eax
80107c22:	89 c6                	mov    %eax,%esi
80107c24:	e8 71 c2 ff ff       	call   80103e9a <mycpu>
80107c29:	83 c0 08             	add    $0x8,%eax
80107c2c:	c1 e8 10             	shr    $0x10,%eax
80107c2f:	88 45 f7             	mov    %al,-0x9(%ebp)
80107c32:	e8 63 c2 ff ff       	call   80103e9a <mycpu>
80107c37:	83 c0 08             	add    $0x8,%eax
80107c3a:	c1 e8 18             	shr    $0x18,%eax
80107c3d:	89 c2                	mov    %eax,%edx
80107c3f:	66 c7 83 98 00 00 00 	movw   $0x67,0x98(%ebx)
80107c46:	67 00 
80107c48:	66 89 b3 9a 00 00 00 	mov    %si,0x9a(%ebx)
80107c4f:	0f b6 45 f7          	movzbl -0x9(%ebp),%eax
80107c53:	88 83 9c 00 00 00    	mov    %al,0x9c(%ebx)
80107c59:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107c60:	83 e0 f0             	and    $0xfffffff0,%eax
80107c63:	83 c8 09             	or     $0x9,%eax
80107c66:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107c6c:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107c73:	83 c8 10             	or     $0x10,%eax
80107c76:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107c7c:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107c83:	83 e0 9f             	and    $0xffffff9f,%eax
80107c86:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107c8c:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107c93:	83 c8 80             	or     $0xffffff80,%eax
80107c96:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107c9c:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107ca3:	83 e0 f0             	and    $0xfffffff0,%eax
80107ca6:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107cac:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107cb3:	83 e0 ef             	and    $0xffffffef,%eax
80107cb6:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107cbc:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107cc3:	83 e0 df             	and    $0xffffffdf,%eax
80107cc6:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107ccc:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107cd3:	83 c8 40             	or     $0x40,%eax
80107cd6:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107cdc:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107ce3:	83 e0 7f             	and    $0x7f,%eax
80107ce6:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107cec:	88 93 9f 00 00 00    	mov    %dl,0x9f(%ebx)
                                sizeof(mycpu()->ts)-1, 0);
  mycpu()->gdt[SEG_TSS].s = 0;
80107cf2:	e8 a3 c1 ff ff       	call   80103e9a <mycpu>
80107cf7:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107cfe:	83 e2 ef             	and    $0xffffffef,%edx
80107d01:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
  mycpu()->ts.ss0 = SEG_KDATA << 3;
80107d07:	e8 8e c1 ff ff       	call   80103e9a <mycpu>
80107d0c:	66 c7 40 10 10 00    	movw   $0x10,0x10(%eax)
  mycpu()->ts.esp0 = (uint)p->kstack + KSTACKSIZE;
80107d12:	8b 45 08             	mov    0x8(%ebp),%eax
80107d15:	8b 40 08             	mov    0x8(%eax),%eax
80107d18:	89 c3                	mov    %eax,%ebx
80107d1a:	e8 7b c1 ff ff       	call   80103e9a <mycpu>
80107d1f:	8d 93 00 10 00 00    	lea    0x1000(%ebx),%edx
80107d25:	89 50 0c             	mov    %edx,0xc(%eax)
  // setting IOPL=0 in eflags *and* iomb beyond the tss segment limit
  // forbids I/O instructions (e.g., inb and outb) from user space
  mycpu()->ts.iomb = (ushort) 0xFFFF;
80107d28:	e8 6d c1 ff ff       	call   80103e9a <mycpu>
80107d2d:	66 c7 40 6e ff ff    	movw   $0xffff,0x6e(%eax)
  ltr(SEG_TSS << 3);
80107d33:	83 ec 0c             	sub    $0xc,%esp
80107d36:	6a 28                	push   $0x28
80107d38:	e8 cb f8 ff ff       	call   80107608 <ltr>
80107d3d:	83 c4 10             	add    $0x10,%esp
  lcr3(V2P(p->pgdir));  // switch to process's address space
80107d40:	8b 45 08             	mov    0x8(%ebp),%eax
80107d43:	8b 40 04             	mov    0x4(%eax),%eax
80107d46:	05 00 00 00 80       	add    $0x80000000,%eax
80107d4b:	83 ec 0c             	sub    $0xc,%esp
80107d4e:	50                   	push   %eax
80107d4f:	e8 cb f8 ff ff       	call   8010761f <lcr3>
80107d54:	83 c4 10             	add    $0x10,%esp
  popcli();
80107d57:	e8 ab d2 ff ff       	call   80105007 <popcli>
}
80107d5c:	90                   	nop
80107d5d:	8d 65 f8             	lea    -0x8(%ebp),%esp
80107d60:	5b                   	pop    %ebx
80107d61:	5e                   	pop    %esi
80107d62:	5d                   	pop    %ebp
80107d63:	c3                   	ret

80107d64 <inituvm>:

// Load the initcode into address 0 of pgdir.
// sz must be less than a page.
void
inituvm(pde_t *pgdir, char *init, uint sz)
{
80107d64:	55                   	push   %ebp
80107d65:	89 e5                	mov    %esp,%ebp
80107d67:	83 ec 18             	sub    $0x18,%esp
  char *mem;

  if(sz >= PGSIZE)
80107d6a:	81 7d 10 ff 0f 00 00 	cmpl   $0xfff,0x10(%ebp)
80107d71:	76 0d                	jbe    80107d80 <inituvm+0x1c>
    panic("inituvm: more than a page");
80107d73:	83 ec 0c             	sub    $0xc,%esp
80107d76:	68 f1 ac 10 80       	push   $0x8010acf1
80107d7b:	e8 29 88 ff ff       	call   801005a9 <panic>
  mem = kalloc();
80107d80:	e8 05 af ff ff       	call   80102c8a <kalloc>
80107d85:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(mem, 0, PGSIZE);
80107d88:	83 ec 04             	sub    $0x4,%esp
80107d8b:	68 00 10 00 00       	push   $0x1000
80107d90:	6a 00                	push   $0x0
80107d92:	ff 75 f4             	push   -0xc(%ebp)
80107d95:	e8 2b d3 ff ff       	call   801050c5 <memset>
80107d9a:	83 c4 10             	add    $0x10,%esp
  mappages(pgdir, 0, PGSIZE, V2P(mem), PTE_W|PTE_U);
80107d9d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107da0:	05 00 00 00 80       	add    $0x80000000,%eax
80107da5:	83 ec 0c             	sub    $0xc,%esp
80107da8:	6a 06                	push   $0x6
80107daa:	50                   	push   %eax
80107dab:	68 00 10 00 00       	push   $0x1000
80107db0:	6a 00                	push   $0x0
80107db2:	ff 75 08             	push   0x8(%ebp)
80107db5:	e8 5d fc ff ff       	call   80107a17 <mappages>
80107dba:	83 c4 20             	add    $0x20,%esp
  memmove(mem, init, sz);
80107dbd:	83 ec 04             	sub    $0x4,%esp
80107dc0:	ff 75 10             	push   0x10(%ebp)
80107dc3:	ff 75 0c             	push   0xc(%ebp)
80107dc6:	ff 75 f4             	push   -0xc(%ebp)
80107dc9:	e8 b6 d3 ff ff       	call   80105184 <memmove>
80107dce:	83 c4 10             	add    $0x10,%esp
}
80107dd1:	90                   	nop
80107dd2:	c9                   	leave
80107dd3:	c3                   	ret

80107dd4 <loaduvm>:

// Load a program segment into pgdir.  addr must be page-aligned
// and the pages from addr to addr+sz must already be mapped.
int
loaduvm(pde_t *pgdir, char *addr, struct inode *ip, uint offset, uint sz)
{
80107dd4:	55                   	push   %ebp
80107dd5:	89 e5                	mov    %esp,%ebp
80107dd7:	83 ec 18             	sub    $0x18,%esp
  uint i, pa, n;
  pte_t *pte;

  if((uint) addr % PGSIZE != 0)
80107dda:	8b 45 0c             	mov    0xc(%ebp),%eax
80107ddd:	25 ff 0f 00 00       	and    $0xfff,%eax
80107de2:	85 c0                	test   %eax,%eax
80107de4:	74 0d                	je     80107df3 <loaduvm+0x1f>
    panic("loaduvm: addr must be page aligned");
80107de6:	83 ec 0c             	sub    $0xc,%esp
80107de9:	68 0c ad 10 80       	push   $0x8010ad0c
80107dee:	e8 b6 87 ff ff       	call   801005a9 <panic>
  for(i = 0; i < sz; i += PGSIZE){
80107df3:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80107dfa:	e9 8f 00 00 00       	jmp    80107e8e <loaduvm+0xba>
    if((pte = walkpgdir(pgdir, addr+i, 0)) == 0)
80107dff:	8b 55 0c             	mov    0xc(%ebp),%edx
80107e02:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e05:	01 d0                	add    %edx,%eax
80107e07:	83 ec 04             	sub    $0x4,%esp
80107e0a:	6a 00                	push   $0x0
80107e0c:	50                   	push   %eax
80107e0d:	ff 75 08             	push   0x8(%ebp)
80107e10:	e8 6c fb ff ff       	call   80107981 <walkpgdir>
80107e15:	83 c4 10             	add    $0x10,%esp
80107e18:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107e1b:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107e1f:	75 0d                	jne    80107e2e <loaduvm+0x5a>
      panic("loaduvm: address should exist");
80107e21:	83 ec 0c             	sub    $0xc,%esp
80107e24:	68 2f ad 10 80       	push   $0x8010ad2f
80107e29:	e8 7b 87 ff ff       	call   801005a9 <panic>
    pa = PTE_ADDR(*pte);
80107e2e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107e31:	8b 00                	mov    (%eax),%eax
80107e33:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107e38:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(sz - i < PGSIZE)
80107e3b:	8b 45 18             	mov    0x18(%ebp),%eax
80107e3e:	2b 45 f4             	sub    -0xc(%ebp),%eax
80107e41:	3d ff 0f 00 00       	cmp    $0xfff,%eax
80107e46:	77 0b                	ja     80107e53 <loaduvm+0x7f>
      n = sz - i;
80107e48:	8b 45 18             	mov    0x18(%ebp),%eax
80107e4b:	2b 45 f4             	sub    -0xc(%ebp),%eax
80107e4e:	89 45 f0             	mov    %eax,-0x10(%ebp)
80107e51:	eb 07                	jmp    80107e5a <loaduvm+0x86>
    else
      n = PGSIZE;
80107e53:	c7 45 f0 00 10 00 00 	movl   $0x1000,-0x10(%ebp)
    if(readi(ip, P2V(pa), offset+i, n) != n)
80107e5a:	8b 55 14             	mov    0x14(%ebp),%edx
80107e5d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e60:	01 d0                	add    %edx,%eax
80107e62:	8b 55 e8             	mov    -0x18(%ebp),%edx
80107e65:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80107e6b:	ff 75 f0             	push   -0x10(%ebp)
80107e6e:	50                   	push   %eax
80107e6f:	52                   	push   %edx
80107e70:	ff 75 10             	push   0x10(%ebp)
80107e73:	e8 66 a0 ff ff       	call   80101ede <readi>
80107e78:	83 c4 10             	add    $0x10,%esp
80107e7b:	39 45 f0             	cmp    %eax,-0x10(%ebp)
80107e7e:	74 07                	je     80107e87 <loaduvm+0xb3>
      return -1;
80107e80:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107e85:	eb 18                	jmp    80107e9f <loaduvm+0xcb>
  for(i = 0; i < sz; i += PGSIZE){
80107e87:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107e8e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e91:	3b 45 18             	cmp    0x18(%ebp),%eax
80107e94:	0f 82 65 ff ff ff    	jb     80107dff <loaduvm+0x2b>
  }
  return 0;
80107e9a:	b8 00 00 00 00       	mov    $0x0,%eax
}
80107e9f:	c9                   	leave
80107ea0:	c3                   	ret

80107ea1 <allocuvm>:

// Allocate page tables and physical memory to grow process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
int
allocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
80107ea1:	55                   	push   %ebp
80107ea2:	89 e5                	mov    %esp,%ebp
80107ea4:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  uint a;

  if(newsz >= KERNBASE)
80107ea7:	8b 45 10             	mov    0x10(%ebp),%eax
80107eaa:	85 c0                	test   %eax,%eax
80107eac:	79 0a                	jns    80107eb8 <allocuvm+0x17>
    return 0;
80107eae:	b8 00 00 00 00       	mov    $0x0,%eax
80107eb3:	e9 ec 00 00 00       	jmp    80107fa4 <allocuvm+0x103>
  if(newsz < oldsz)
80107eb8:	8b 45 10             	mov    0x10(%ebp),%eax
80107ebb:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107ebe:	73 08                	jae    80107ec8 <allocuvm+0x27>
    return oldsz;
80107ec0:	8b 45 0c             	mov    0xc(%ebp),%eax
80107ec3:	e9 dc 00 00 00       	jmp    80107fa4 <allocuvm+0x103>

  a = PGROUNDUP(oldsz);
80107ec8:	8b 45 0c             	mov    0xc(%ebp),%eax
80107ecb:	05 ff 0f 00 00       	add    $0xfff,%eax
80107ed0:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107ed5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a < newsz; a += PGSIZE){
80107ed8:	e9 b8 00 00 00       	jmp    80107f95 <allocuvm+0xf4>
    mem = kalloc();
80107edd:	e8 a8 ad ff ff       	call   80102c8a <kalloc>
80107ee2:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(mem == 0){
80107ee5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107ee9:	75 2e                	jne    80107f19 <allocuvm+0x78>
      cprintf("allocuvm out of memory\n");
80107eeb:	83 ec 0c             	sub    $0xc,%esp
80107eee:	68 4d ad 10 80       	push   $0x8010ad4d
80107ef3:	e8 fc 84 ff ff       	call   801003f4 <cprintf>
80107ef8:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80107efb:	83 ec 04             	sub    $0x4,%esp
80107efe:	ff 75 0c             	push   0xc(%ebp)
80107f01:	ff 75 10             	push   0x10(%ebp)
80107f04:	ff 75 08             	push   0x8(%ebp)
80107f07:	e8 9a 00 00 00       	call   80107fa6 <deallocuvm>
80107f0c:	83 c4 10             	add    $0x10,%esp
      return 0;
80107f0f:	b8 00 00 00 00       	mov    $0x0,%eax
80107f14:	e9 8b 00 00 00       	jmp    80107fa4 <allocuvm+0x103>
    }
    memset(mem, 0, PGSIZE);
80107f19:	83 ec 04             	sub    $0x4,%esp
80107f1c:	68 00 10 00 00       	push   $0x1000
80107f21:	6a 00                	push   $0x0
80107f23:	ff 75 f0             	push   -0x10(%ebp)
80107f26:	e8 9a d1 ff ff       	call   801050c5 <memset>
80107f2b:	83 c4 10             	add    $0x10,%esp
    if(mappages(pgdir, (char*)a, PGSIZE, V2P(mem), PTE_W|PTE_U) < 0){
80107f2e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107f31:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80107f37:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f3a:	83 ec 0c             	sub    $0xc,%esp
80107f3d:	6a 06                	push   $0x6
80107f3f:	52                   	push   %edx
80107f40:	68 00 10 00 00       	push   $0x1000
80107f45:	50                   	push   %eax
80107f46:	ff 75 08             	push   0x8(%ebp)
80107f49:	e8 c9 fa ff ff       	call   80107a17 <mappages>
80107f4e:	83 c4 20             	add    $0x20,%esp
80107f51:	85 c0                	test   %eax,%eax
80107f53:	79 39                	jns    80107f8e <allocuvm+0xed>
      cprintf("allocuvm out of memory (2)\n");
80107f55:	83 ec 0c             	sub    $0xc,%esp
80107f58:	68 65 ad 10 80       	push   $0x8010ad65
80107f5d:	e8 92 84 ff ff       	call   801003f4 <cprintf>
80107f62:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80107f65:	83 ec 04             	sub    $0x4,%esp
80107f68:	ff 75 0c             	push   0xc(%ebp)
80107f6b:	ff 75 10             	push   0x10(%ebp)
80107f6e:	ff 75 08             	push   0x8(%ebp)
80107f71:	e8 30 00 00 00       	call   80107fa6 <deallocuvm>
80107f76:	83 c4 10             	add    $0x10,%esp
      kfree(mem);
80107f79:	83 ec 0c             	sub    $0xc,%esp
80107f7c:	ff 75 f0             	push   -0x10(%ebp)
80107f7f:	e8 6c ac ff ff       	call   80102bf0 <kfree>
80107f84:	83 c4 10             	add    $0x10,%esp
      return 0;
80107f87:	b8 00 00 00 00       	mov    $0x0,%eax
80107f8c:	eb 16                	jmp    80107fa4 <allocuvm+0x103>
  for(; a < newsz; a += PGSIZE){
80107f8e:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107f95:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f98:	3b 45 10             	cmp    0x10(%ebp),%eax
80107f9b:	0f 82 3c ff ff ff    	jb     80107edd <allocuvm+0x3c>
    }
  }
  return newsz;
80107fa1:	8b 45 10             	mov    0x10(%ebp),%eax
}
80107fa4:	c9                   	leave
80107fa5:	c3                   	ret

80107fa6 <deallocuvm>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
int
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
80107fa6:	55                   	push   %ebp
80107fa7:	89 e5                	mov    %esp,%ebp
80107fa9:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;
  uint a, pa;

  if(newsz >= oldsz)
80107fac:	8b 45 10             	mov    0x10(%ebp),%eax
80107faf:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107fb2:	72 08                	jb     80107fbc <deallocuvm+0x16>
    return oldsz;
80107fb4:	8b 45 0c             	mov    0xc(%ebp),%eax
80107fb7:	e9 ac 00 00 00       	jmp    80108068 <deallocuvm+0xc2>

  a = PGROUNDUP(newsz);
80107fbc:	8b 45 10             	mov    0x10(%ebp),%eax
80107fbf:	05 ff 0f 00 00       	add    $0xfff,%eax
80107fc4:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107fc9:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a  < oldsz; a += PGSIZE){
80107fcc:	e9 88 00 00 00       	jmp    80108059 <deallocuvm+0xb3>
    pte = walkpgdir(pgdir, (char*)a, 0);
80107fd1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fd4:	83 ec 04             	sub    $0x4,%esp
80107fd7:	6a 00                	push   $0x0
80107fd9:	50                   	push   %eax
80107fda:	ff 75 08             	push   0x8(%ebp)
80107fdd:	e8 9f f9 ff ff       	call   80107981 <walkpgdir>
80107fe2:	83 c4 10             	add    $0x10,%esp
80107fe5:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(!pte)
80107fe8:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107fec:	75 16                	jne    80108004 <deallocuvm+0x5e>
      a = PGADDR(PDX(a) + 1, 0, 0) - PGSIZE;
80107fee:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ff1:	c1 e8 16             	shr    $0x16,%eax
80107ff4:	83 c0 01             	add    $0x1,%eax
80107ff7:	c1 e0 16             	shl    $0x16,%eax
80107ffa:	2d 00 10 00 00       	sub    $0x1000,%eax
80107fff:	89 45 f4             	mov    %eax,-0xc(%ebp)
80108002:	eb 4e                	jmp    80108052 <deallocuvm+0xac>
    else if((*pte & PTE_P) != 0){
80108004:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108007:	8b 00                	mov    (%eax),%eax
80108009:	83 e0 01             	and    $0x1,%eax
8010800c:	85 c0                	test   %eax,%eax
8010800e:	74 42                	je     80108052 <deallocuvm+0xac>
      pa = PTE_ADDR(*pte);
80108010:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108013:	8b 00                	mov    (%eax),%eax
80108015:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010801a:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(pa == 0)
8010801d:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80108021:	75 0d                	jne    80108030 <deallocuvm+0x8a>
        panic("kfree");
80108023:	83 ec 0c             	sub    $0xc,%esp
80108026:	68 81 ad 10 80       	push   $0x8010ad81
8010802b:	e8 79 85 ff ff       	call   801005a9 <panic>
      char *v = P2V(pa);
80108030:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108033:	05 00 00 00 80       	add    $0x80000000,%eax
80108038:	89 45 e8             	mov    %eax,-0x18(%ebp)
      kfree(v);
8010803b:	83 ec 0c             	sub    $0xc,%esp
8010803e:	ff 75 e8             	push   -0x18(%ebp)
80108041:	e8 aa ab ff ff       	call   80102bf0 <kfree>
80108046:	83 c4 10             	add    $0x10,%esp
      *pte = 0;
80108049:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010804c:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; a  < oldsz; a += PGSIZE){
80108052:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80108059:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010805c:	3b 45 0c             	cmp    0xc(%ebp),%eax
8010805f:	0f 82 6c ff ff ff    	jb     80107fd1 <deallocuvm+0x2b>
    }
  }
  return newsz;
80108065:	8b 45 10             	mov    0x10(%ebp),%eax
}
80108068:	c9                   	leave
80108069:	c3                   	ret

8010806a <freevm>:

// Free a page table and all the physical memory pages
// in the user part.
void
freevm(pde_t *pgdir)
{
8010806a:	55                   	push   %ebp
8010806b:	89 e5                	mov    %esp,%ebp
8010806d:	83 ec 18             	sub    $0x18,%esp
  uint i;

  if(pgdir == 0)
80108070:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80108074:	75 0d                	jne    80108083 <freevm+0x19>
    panic("freevm: no pgdir");
80108076:	83 ec 0c             	sub    $0xc,%esp
80108079:	68 87 ad 10 80       	push   $0x8010ad87
8010807e:	e8 26 85 ff ff       	call   801005a9 <panic>
  deallocuvm(pgdir, KERNBASE, 0);
80108083:	83 ec 04             	sub    $0x4,%esp
80108086:	6a 00                	push   $0x0
80108088:	68 00 00 00 80       	push   $0x80000000
8010808d:	ff 75 08             	push   0x8(%ebp)
80108090:	e8 11 ff ff ff       	call   80107fa6 <deallocuvm>
80108095:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
80108098:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010809f:	eb 48                	jmp    801080e9 <freevm+0x7f>
    if(pgdir[i] & PTE_P){
801080a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080a4:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801080ab:	8b 45 08             	mov    0x8(%ebp),%eax
801080ae:	01 d0                	add    %edx,%eax
801080b0:	8b 00                	mov    (%eax),%eax
801080b2:	83 e0 01             	and    $0x1,%eax
801080b5:	85 c0                	test   %eax,%eax
801080b7:	74 2c                	je     801080e5 <freevm+0x7b>
      char * v = P2V(PTE_ADDR(pgdir[i]));
801080b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080bc:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801080c3:	8b 45 08             	mov    0x8(%ebp),%eax
801080c6:	01 d0                	add    %edx,%eax
801080c8:	8b 00                	mov    (%eax),%eax
801080ca:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801080cf:	05 00 00 00 80       	add    $0x80000000,%eax
801080d4:	89 45 f0             	mov    %eax,-0x10(%ebp)
      kfree(v);
801080d7:	83 ec 0c             	sub    $0xc,%esp
801080da:	ff 75 f0             	push   -0x10(%ebp)
801080dd:	e8 0e ab ff ff       	call   80102bf0 <kfree>
801080e2:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
801080e5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801080e9:	81 7d f4 ff 03 00 00 	cmpl   $0x3ff,-0xc(%ebp)
801080f0:	76 af                	jbe    801080a1 <freevm+0x37>
    }
  }
  kfree((char*)pgdir);
801080f2:	83 ec 0c             	sub    $0xc,%esp
801080f5:	ff 75 08             	push   0x8(%ebp)
801080f8:	e8 f3 aa ff ff       	call   80102bf0 <kfree>
801080fd:	83 c4 10             	add    $0x10,%esp
}
80108100:	90                   	nop
80108101:	c9                   	leave
80108102:	c3                   	ret

80108103 <clearpteu>:

// Clear PTE_U on a page. Used to create an inaccessible
// page beneath the user stack.
void
clearpteu(pde_t *pgdir, char *uva)
{
80108103:	55                   	push   %ebp
80108104:	89 e5                	mov    %esp,%ebp
80108106:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80108109:	83 ec 04             	sub    $0x4,%esp
8010810c:	6a 00                	push   $0x0
8010810e:	ff 75 0c             	push   0xc(%ebp)
80108111:	ff 75 08             	push   0x8(%ebp)
80108114:	e8 68 f8 ff ff       	call   80107981 <walkpgdir>
80108119:	83 c4 10             	add    $0x10,%esp
8010811c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(pte == 0)
8010811f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80108123:	75 0d                	jne    80108132 <clearpteu+0x2f>
    panic("clearpteu");
80108125:	83 ec 0c             	sub    $0xc,%esp
80108128:	68 98 ad 10 80       	push   $0x8010ad98
8010812d:	e8 77 84 ff ff       	call   801005a9 <panic>
  *pte &= ~PTE_U;
80108132:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108135:	8b 00                	mov    (%eax),%eax
80108137:	83 e0 fb             	and    $0xfffffffb,%eax
8010813a:	89 c2                	mov    %eax,%edx
8010813c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010813f:	89 10                	mov    %edx,(%eax)
}
80108141:	90                   	nop
80108142:	c9                   	leave
80108143:	c3                   	ret

80108144 <copyuvm>:

// Given a parent process's page table, create a copy
// of it for a child.
pde_t*
copyuvm(pde_t *pgdir, uint sz)
{
80108144:	55                   	push   %ebp
80108145:	89 e5                	mov    %esp,%ebp
80108147:	83 ec 28             	sub    $0x28,%esp
  pde_t *d;
  pte_t *pte;
  uint pa, i, flags;
  char *mem;

  if((d = setupkvm()) == 0)
8010814a:	e8 58 f9 ff ff       	call   80107aa7 <setupkvm>
8010814f:	89 45 f0             	mov    %eax,-0x10(%ebp)
80108152:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108156:	75 0a                	jne    80108162 <copyuvm+0x1e>
    return 0;
80108158:	b8 00 00 00 00       	mov    $0x0,%eax
8010815d:	e9 eb 00 00 00       	jmp    8010824d <copyuvm+0x109>
  for(i = 0; i < sz; i += PGSIZE){
80108162:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108169:	e9 b7 00 00 00       	jmp    80108225 <copyuvm+0xe1>
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
8010816e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108171:	83 ec 04             	sub    $0x4,%esp
80108174:	6a 00                	push   $0x0
80108176:	50                   	push   %eax
80108177:	ff 75 08             	push   0x8(%ebp)
8010817a:	e8 02 f8 ff ff       	call   80107981 <walkpgdir>
8010817f:	83 c4 10             	add    $0x10,%esp
80108182:	89 45 ec             	mov    %eax,-0x14(%ebp)
80108185:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80108189:	75 0d                	jne    80108198 <copyuvm+0x54>
      panic("copyuvm: pte should exist");
8010818b:	83 ec 0c             	sub    $0xc,%esp
8010818e:	68 a2 ad 10 80       	push   $0x8010ada2
80108193:	e8 11 84 ff ff       	call   801005a9 <panic>
    if(!(*pte & PTE_P))
80108198:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010819b:	8b 00                	mov    (%eax),%eax
8010819d:	83 e0 01             	and    $0x1,%eax
801081a0:	85 c0                	test   %eax,%eax
801081a2:	75 0d                	jne    801081b1 <copyuvm+0x6d>
      panic("copyuvm: page not present");
801081a4:	83 ec 0c             	sub    $0xc,%esp
801081a7:	68 bc ad 10 80       	push   $0x8010adbc
801081ac:	e8 f8 83 ff ff       	call   801005a9 <panic>
    pa = PTE_ADDR(*pte);
801081b1:	8b 45 ec             	mov    -0x14(%ebp),%eax
801081b4:	8b 00                	mov    (%eax),%eax
801081b6:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801081bb:	89 45 e8             	mov    %eax,-0x18(%ebp)
    flags = PTE_FLAGS(*pte);
801081be:	8b 45 ec             	mov    -0x14(%ebp),%eax
801081c1:	8b 00                	mov    (%eax),%eax
801081c3:	25 ff 0f 00 00       	and    $0xfff,%eax
801081c8:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if((mem = kalloc()) == 0)
801081cb:	e8 ba aa ff ff       	call   80102c8a <kalloc>
801081d0:	89 45 e0             	mov    %eax,-0x20(%ebp)
801081d3:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
801081d7:	74 5d                	je     80108236 <copyuvm+0xf2>
      goto bad;
    memmove(mem, (char*)P2V(pa), PGSIZE);
801081d9:	8b 45 e8             	mov    -0x18(%ebp),%eax
801081dc:	05 00 00 00 80       	add    $0x80000000,%eax
801081e1:	83 ec 04             	sub    $0x4,%esp
801081e4:	68 00 10 00 00       	push   $0x1000
801081e9:	50                   	push   %eax
801081ea:	ff 75 e0             	push   -0x20(%ebp)
801081ed:	e8 92 cf ff ff       	call   80105184 <memmove>
801081f2:	83 c4 10             	add    $0x10,%esp
    if(mappages(d, (void*)i, PGSIZE, V2P(mem), flags) < 0)
801081f5:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801081f8:	8b 45 e0             	mov    -0x20(%ebp),%eax
801081fb:	8d 88 00 00 00 80    	lea    -0x80000000(%eax),%ecx
80108201:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108204:	83 ec 0c             	sub    $0xc,%esp
80108207:	52                   	push   %edx
80108208:	51                   	push   %ecx
80108209:	68 00 10 00 00       	push   $0x1000
8010820e:	50                   	push   %eax
8010820f:	ff 75 f0             	push   -0x10(%ebp)
80108212:	e8 00 f8 ff ff       	call   80107a17 <mappages>
80108217:	83 c4 20             	add    $0x20,%esp
8010821a:	85 c0                	test   %eax,%eax
8010821c:	78 1b                	js     80108239 <copyuvm+0xf5>
  for(i = 0; i < sz; i += PGSIZE){
8010821e:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80108225:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108228:	3b 45 0c             	cmp    0xc(%ebp),%eax
8010822b:	0f 82 3d ff ff ff    	jb     8010816e <copyuvm+0x2a>
      goto bad;
  }
  return d;
80108231:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108234:	eb 17                	jmp    8010824d <copyuvm+0x109>
      goto bad;
80108236:	90                   	nop
80108237:	eb 01                	jmp    8010823a <copyuvm+0xf6>
      goto bad;
80108239:	90                   	nop

bad:
  freevm(d);
8010823a:	83 ec 0c             	sub    $0xc,%esp
8010823d:	ff 75 f0             	push   -0x10(%ebp)
80108240:	e8 25 fe ff ff       	call   8010806a <freevm>
80108245:	83 c4 10             	add    $0x10,%esp
  return 0;
80108248:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010824d:	c9                   	leave
8010824e:	c3                   	ret

8010824f <uva2ka>:

//PAGEBREAK!
// Map user virtual address to kernel address.
char*
uva2ka(pde_t *pgdir, char *uva)
{
8010824f:	55                   	push   %ebp
80108250:	89 e5                	mov    %esp,%ebp
80108252:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80108255:	83 ec 04             	sub    $0x4,%esp
80108258:	6a 00                	push   $0x0
8010825a:	ff 75 0c             	push   0xc(%ebp)
8010825d:	ff 75 08             	push   0x8(%ebp)
80108260:	e8 1c f7 ff ff       	call   80107981 <walkpgdir>
80108265:	83 c4 10             	add    $0x10,%esp
80108268:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((*pte & PTE_P) == 0)
8010826b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010826e:	8b 00                	mov    (%eax),%eax
80108270:	83 e0 01             	and    $0x1,%eax
80108273:	85 c0                	test   %eax,%eax
80108275:	75 07                	jne    8010827e <uva2ka+0x2f>
    return 0;
80108277:	b8 00 00 00 00       	mov    $0x0,%eax
8010827c:	eb 22                	jmp    801082a0 <uva2ka+0x51>
  if((*pte & PTE_U) == 0)
8010827e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108281:	8b 00                	mov    (%eax),%eax
80108283:	83 e0 04             	and    $0x4,%eax
80108286:	85 c0                	test   %eax,%eax
80108288:	75 07                	jne    80108291 <uva2ka+0x42>
    return 0;
8010828a:	b8 00 00 00 00       	mov    $0x0,%eax
8010828f:	eb 0f                	jmp    801082a0 <uva2ka+0x51>
  return (char*)P2V(PTE_ADDR(*pte));
80108291:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108294:	8b 00                	mov    (%eax),%eax
80108296:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010829b:	05 00 00 00 80       	add    $0x80000000,%eax
}
801082a0:	c9                   	leave
801082a1:	c3                   	ret

801082a2 <copyout>:
// Copy len bytes from p to user address va in page table pgdir.
// Most useful when pgdir is not the current page table.
// uva2ka ensures this only works for PTE_U pages.
int
copyout(pde_t *pgdir, uint va, void *p, uint len)
{
801082a2:	55                   	push   %ebp
801082a3:	89 e5                	mov    %esp,%ebp
801082a5:	83 ec 18             	sub    $0x18,%esp
  char *buf, *pa0;
  uint n, va0;

  buf = (char*)p;
801082a8:	8b 45 10             	mov    0x10(%ebp),%eax
801082ab:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(len > 0){
801082ae:	eb 7f                	jmp    8010832f <copyout+0x8d>
    va0 = (uint)PGROUNDDOWN(va);
801082b0:	8b 45 0c             	mov    0xc(%ebp),%eax
801082b3:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801082b8:	89 45 ec             	mov    %eax,-0x14(%ebp)
    pa0 = uva2ka(pgdir, (char*)va0);
801082bb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801082be:	83 ec 08             	sub    $0x8,%esp
801082c1:	50                   	push   %eax
801082c2:	ff 75 08             	push   0x8(%ebp)
801082c5:	e8 85 ff ff ff       	call   8010824f <uva2ka>
801082ca:	83 c4 10             	add    $0x10,%esp
801082cd:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(pa0 == 0)
801082d0:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
801082d4:	75 07                	jne    801082dd <copyout+0x3b>
      return -1;
801082d6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801082db:	eb 61                	jmp    8010833e <copyout+0x9c>
    n = PGSIZE - (va - va0);
801082dd:	8b 45 ec             	mov    -0x14(%ebp),%eax
801082e0:	2b 45 0c             	sub    0xc(%ebp),%eax
801082e3:	05 00 10 00 00       	add    $0x1000,%eax
801082e8:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(n > len)
801082eb:	8b 45 f0             	mov    -0x10(%ebp),%eax
801082ee:	39 45 14             	cmp    %eax,0x14(%ebp)
801082f1:	73 06                	jae    801082f9 <copyout+0x57>
      n = len;
801082f3:	8b 45 14             	mov    0x14(%ebp),%eax
801082f6:	89 45 f0             	mov    %eax,-0x10(%ebp)
    memmove(pa0 + (va - va0), buf, n);
801082f9:	8b 45 0c             	mov    0xc(%ebp),%eax
801082fc:	2b 45 ec             	sub    -0x14(%ebp),%eax
801082ff:	89 c2                	mov    %eax,%edx
80108301:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108304:	01 d0                	add    %edx,%eax
80108306:	83 ec 04             	sub    $0x4,%esp
80108309:	ff 75 f0             	push   -0x10(%ebp)
8010830c:	ff 75 f4             	push   -0xc(%ebp)
8010830f:	50                   	push   %eax
80108310:	e8 6f ce ff ff       	call   80105184 <memmove>
80108315:	83 c4 10             	add    $0x10,%esp
    len -= n;
80108318:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010831b:	29 45 14             	sub    %eax,0x14(%ebp)
    buf += n;
8010831e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108321:	01 45 f4             	add    %eax,-0xc(%ebp)
    va = va0 + PGSIZE;
80108324:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108327:	05 00 10 00 00       	add    $0x1000,%eax
8010832c:	89 45 0c             	mov    %eax,0xc(%ebp)
  while(len > 0){
8010832f:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
80108333:	0f 85 77 ff ff ff    	jne    801082b0 <copyout+0xe>
  }
  return 0;
80108339:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010833e:	c9                   	leave
8010833f:	c3                   	ret

80108340 <mpinit_uefi>:

struct cpu cpus[NCPU];
int ncpu;
uchar ioapicid;
void mpinit_uefi(void)
{
80108340:	55                   	push   %ebp
80108341:	89 e5                	mov    %esp,%ebp
80108343:	83 ec 20             	sub    $0x20,%esp
  struct boot_param *boot_param = (struct boot_param *)P2V_WO(BOOTPARAM);
80108346:	c7 45 f8 00 00 05 80 	movl   $0x80050000,-0x8(%ebp)
  struct uefi_madt *madt = (struct uefi_madt*)(P2V_WO(boot_param->madt_addr));
8010834d:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108350:	8b 40 08             	mov    0x8(%eax),%eax
80108353:	05 00 00 00 80       	add    $0x80000000,%eax
80108358:	89 45 f4             	mov    %eax,-0xc(%ebp)

  uint i=sizeof(struct uefi_madt);
8010835b:	c7 45 fc 2c 00 00 00 	movl   $0x2c,-0x4(%ebp)
  struct uefi_lapic *lapic_entry;
  struct uefi_ioapic *ioapic;
  struct uefi_iso *iso;
  struct uefi_non_maskable_intr *non_mask_intr; 
  
  lapic = (uint *)(madt->lapic_addr);
80108362:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108365:	8b 40 24             	mov    0x24(%eax),%eax
80108368:	a3 40 71 11 80       	mov    %eax,0x80117140
  ncpu = 0;
8010836d:	c7 05 80 9f 11 80 00 	movl   $0x0,0x80119f80
80108374:	00 00 00 

  while(i<madt->len){
80108377:	e9 bd 00 00 00       	jmp    80108439 <mpinit_uefi+0xf9>
    uchar *entry_type = ((uchar *)madt)+i;
8010837c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010837f:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108382:	01 d0                	add    %edx,%eax
80108384:	89 45 f0             	mov    %eax,-0x10(%ebp)
    switch(*entry_type){
80108387:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010838a:	0f b6 00             	movzbl (%eax),%eax
8010838d:	0f b6 c0             	movzbl %al,%eax
80108390:	83 f8 05             	cmp    $0x5,%eax
80108393:	0f 87 a0 00 00 00    	ja     80108439 <mpinit_uefi+0xf9>
80108399:	8b 04 85 d8 ad 10 80 	mov    -0x7fef5228(,%eax,4),%eax
801083a0:	ff e0                	jmp    *%eax
      case 0:
        lapic_entry = (struct uefi_lapic *)entry_type;
801083a2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801083a5:	89 45 e0             	mov    %eax,-0x20(%ebp)
        if(ncpu < NCPU) {
801083a8:	a1 80 9f 11 80       	mov    0x80119f80,%eax
801083ad:	83 f8 03             	cmp    $0x3,%eax
801083b0:	7f 28                	jg     801083da <mpinit_uefi+0x9a>
          cpus[ncpu].apicid = lapic_entry->lapic_id;
801083b2:	8b 15 80 9f 11 80    	mov    0x80119f80,%edx
801083b8:	8b 45 e0             	mov    -0x20(%ebp),%eax
801083bb:	0f b6 40 03          	movzbl 0x3(%eax),%eax
801083bf:	69 d2 b0 00 00 00    	imul   $0xb0,%edx,%edx
801083c5:	81 c2 c0 9c 11 80    	add    $0x80119cc0,%edx
801083cb:	88 02                	mov    %al,(%edx)
          ncpu++;
801083cd:	a1 80 9f 11 80       	mov    0x80119f80,%eax
801083d2:	83 c0 01             	add    $0x1,%eax
801083d5:	a3 80 9f 11 80       	mov    %eax,0x80119f80
        }
        i += lapic_entry->record_len;
801083da:	8b 45 e0             	mov    -0x20(%ebp),%eax
801083dd:	0f b6 40 01          	movzbl 0x1(%eax),%eax
801083e1:	0f b6 c0             	movzbl %al,%eax
801083e4:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
801083e7:	eb 50                	jmp    80108439 <mpinit_uefi+0xf9>

      case 1:
        ioapic = (struct uefi_ioapic *)entry_type;
801083e9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801083ec:	89 45 e4             	mov    %eax,-0x1c(%ebp)
        ioapicid = ioapic->ioapic_id;
801083ef:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801083f2:	0f b6 40 02          	movzbl 0x2(%eax),%eax
801083f6:	a2 84 9f 11 80       	mov    %al,0x80119f84
        i += ioapic->record_len;
801083fb:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801083fe:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108402:	0f b6 c0             	movzbl %al,%eax
80108405:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
80108408:	eb 2f                	jmp    80108439 <mpinit_uefi+0xf9>

      case 2:
        iso = (struct uefi_iso *)entry_type;
8010840a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010840d:	89 45 e8             	mov    %eax,-0x18(%ebp)
        i += iso->record_len;
80108410:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108413:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108417:	0f b6 c0             	movzbl %al,%eax
8010841a:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
8010841d:	eb 1a                	jmp    80108439 <mpinit_uefi+0xf9>

      case 4:
        non_mask_intr = (struct uefi_non_maskable_intr *)entry_type;
8010841f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108422:	89 45 ec             	mov    %eax,-0x14(%ebp)
        i += non_mask_intr->record_len;
80108425:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108428:	0f b6 40 01          	movzbl 0x1(%eax),%eax
8010842c:	0f b6 c0             	movzbl %al,%eax
8010842f:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
80108432:	eb 05                	jmp    80108439 <mpinit_uefi+0xf9>

      case 5:
        i = i + 0xC;
80108434:	83 45 fc 0c          	addl   $0xc,-0x4(%ebp)
        break;
80108438:	90                   	nop
  while(i<madt->len){
80108439:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010843c:	8b 40 04             	mov    0x4(%eax),%eax
8010843f:	39 45 fc             	cmp    %eax,-0x4(%ebp)
80108442:	0f 82 34 ff ff ff    	jb     8010837c <mpinit_uefi+0x3c>
    }
  }

}
80108448:	90                   	nop
80108449:	90                   	nop
8010844a:	c9                   	leave
8010844b:	c3                   	ret

8010844c <inb>:
{
8010844c:	55                   	push   %ebp
8010844d:	89 e5                	mov    %esp,%ebp
8010844f:	83 ec 14             	sub    $0x14,%esp
80108452:	8b 45 08             	mov    0x8(%ebp),%eax
80108455:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80108459:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
8010845d:	89 c2                	mov    %eax,%edx
8010845f:	ec                   	in     (%dx),%al
80108460:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80108463:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80108467:	c9                   	leave
80108468:	c3                   	ret

80108469 <outb>:
{
80108469:	55                   	push   %ebp
8010846a:	89 e5                	mov    %esp,%ebp
8010846c:	83 ec 08             	sub    $0x8,%esp
8010846f:	8b 55 08             	mov    0x8(%ebp),%edx
80108472:	8b 45 0c             	mov    0xc(%ebp),%eax
80108475:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
80108479:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010847c:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80108480:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80108484:	ee                   	out    %al,(%dx)
}
80108485:	90                   	nop
80108486:	c9                   	leave
80108487:	c3                   	ret

80108488 <uart_debug>:
#include "proc.h"
#include "x86.h"

#define COM1    0x3f8

void uart_debug(char p){
80108488:	55                   	push   %ebp
80108489:	89 e5                	mov    %esp,%ebp
8010848b:	83 ec 28             	sub    $0x28,%esp
8010848e:	8b 45 08             	mov    0x8(%ebp),%eax
80108491:	88 45 e4             	mov    %al,-0x1c(%ebp)
    // Turn off the FIFO
  outb(COM1+2, 0);
80108494:	6a 00                	push   $0x0
80108496:	68 fa 03 00 00       	push   $0x3fa
8010849b:	e8 c9 ff ff ff       	call   80108469 <outb>
801084a0:	83 c4 08             	add    $0x8,%esp

  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
801084a3:	68 80 00 00 00       	push   $0x80
801084a8:	68 fb 03 00 00       	push   $0x3fb
801084ad:	e8 b7 ff ff ff       	call   80108469 <outb>
801084b2:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
801084b5:	6a 0c                	push   $0xc
801084b7:	68 f8 03 00 00       	push   $0x3f8
801084bc:	e8 a8 ff ff ff       	call   80108469 <outb>
801084c1:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
801084c4:	6a 00                	push   $0x0
801084c6:	68 f9 03 00 00       	push   $0x3f9
801084cb:	e8 99 ff ff ff       	call   80108469 <outb>
801084d0:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
801084d3:	6a 03                	push   $0x3
801084d5:	68 fb 03 00 00       	push   $0x3fb
801084da:	e8 8a ff ff ff       	call   80108469 <outb>
801084df:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
801084e2:	6a 00                	push   $0x0
801084e4:	68 fc 03 00 00       	push   $0x3fc
801084e9:	e8 7b ff ff ff       	call   80108469 <outb>
801084ee:	83 c4 08             	add    $0x8,%esp

  for(int i=0;i<128 && !(inb(COM1+5) & 0x20); i++) microdelay(10);
801084f1:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801084f8:	eb 11                	jmp    8010850b <uart_debug+0x83>
801084fa:	83 ec 0c             	sub    $0xc,%esp
801084fd:	6a 0a                	push   $0xa
801084ff:	e8 17 ab ff ff       	call   8010301b <microdelay>
80108504:	83 c4 10             	add    $0x10,%esp
80108507:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010850b:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
8010850f:	7f 1a                	jg     8010852b <uart_debug+0xa3>
80108511:	83 ec 0c             	sub    $0xc,%esp
80108514:	68 fd 03 00 00       	push   $0x3fd
80108519:	e8 2e ff ff ff       	call   8010844c <inb>
8010851e:	83 c4 10             	add    $0x10,%esp
80108521:	0f b6 c0             	movzbl %al,%eax
80108524:	83 e0 20             	and    $0x20,%eax
80108527:	85 c0                	test   %eax,%eax
80108529:	74 cf                	je     801084fa <uart_debug+0x72>
  outb(COM1+0, p);
8010852b:	0f b6 45 e4          	movzbl -0x1c(%ebp),%eax
8010852f:	0f b6 c0             	movzbl %al,%eax
80108532:	83 ec 08             	sub    $0x8,%esp
80108535:	50                   	push   %eax
80108536:	68 f8 03 00 00       	push   $0x3f8
8010853b:	e8 29 ff ff ff       	call   80108469 <outb>
80108540:	83 c4 10             	add    $0x10,%esp
}
80108543:	90                   	nop
80108544:	c9                   	leave
80108545:	c3                   	ret

80108546 <uart_debugs>:

void uart_debugs(char *p){
80108546:	55                   	push   %ebp
80108547:	89 e5                	mov    %esp,%ebp
80108549:	83 ec 08             	sub    $0x8,%esp
  while(*p){
8010854c:	eb 1b                	jmp    80108569 <uart_debugs+0x23>
    uart_debug(*p++);
8010854e:	8b 45 08             	mov    0x8(%ebp),%eax
80108551:	8d 50 01             	lea    0x1(%eax),%edx
80108554:	89 55 08             	mov    %edx,0x8(%ebp)
80108557:	0f b6 00             	movzbl (%eax),%eax
8010855a:	0f be c0             	movsbl %al,%eax
8010855d:	83 ec 0c             	sub    $0xc,%esp
80108560:	50                   	push   %eax
80108561:	e8 22 ff ff ff       	call   80108488 <uart_debug>
80108566:	83 c4 10             	add    $0x10,%esp
  while(*p){
80108569:	8b 45 08             	mov    0x8(%ebp),%eax
8010856c:	0f b6 00             	movzbl (%eax),%eax
8010856f:	84 c0                	test   %al,%al
80108571:	75 db                	jne    8010854e <uart_debugs+0x8>
  }
}
80108573:	90                   	nop
80108574:	90                   	nop
80108575:	c9                   	leave
80108576:	c3                   	ret

80108577 <graphic_init>:
 * i%4 = 2 : red
 * i%4 = 3 : black
 */

struct gpu gpu;
void graphic_init(){
80108577:	55                   	push   %ebp
80108578:	89 e5                	mov    %esp,%ebp
8010857a:	83 ec 10             	sub    $0x10,%esp
  struct boot_param *boot_param = (struct boot_param *)P2V_WO(BOOTPARAM);
8010857d:	c7 45 fc 00 00 05 80 	movl   $0x80050000,-0x4(%ebp)
  gpu.pvram_addr = boot_param->graphic_config.frame_base;
80108584:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108587:	8b 50 14             	mov    0x14(%eax),%edx
8010858a:	8b 40 10             	mov    0x10(%eax),%eax
8010858d:	a3 88 9f 11 80       	mov    %eax,0x80119f88
  gpu.vram_size = boot_param->graphic_config.frame_size;
80108592:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108595:	8b 50 1c             	mov    0x1c(%eax),%edx
80108598:	8b 40 18             	mov    0x18(%eax),%eax
8010859b:	a3 90 9f 11 80       	mov    %eax,0x80119f90
  gpu.vvram_addr = DEVSPACE - gpu.vram_size;
801085a0:	a1 90 9f 11 80       	mov    0x80119f90,%eax
801085a5:	ba 00 00 00 fe       	mov    $0xfe000000,%edx
801085aa:	29 c2                	sub    %eax,%edx
801085ac:	89 15 8c 9f 11 80    	mov    %edx,0x80119f8c
  gpu.horizontal_resolution = (uint)(boot_param->graphic_config.horizontal_resolution & 0xFFFFFFFF);
801085b2:	8b 45 fc             	mov    -0x4(%ebp),%eax
801085b5:	8b 50 24             	mov    0x24(%eax),%edx
801085b8:	8b 40 20             	mov    0x20(%eax),%eax
801085bb:	a3 94 9f 11 80       	mov    %eax,0x80119f94
  gpu.vertical_resolution = (uint)(boot_param->graphic_config.vertical_resolution & 0xFFFFFFFF);
801085c0:	8b 45 fc             	mov    -0x4(%ebp),%eax
801085c3:	8b 50 2c             	mov    0x2c(%eax),%edx
801085c6:	8b 40 28             	mov    0x28(%eax),%eax
801085c9:	a3 98 9f 11 80       	mov    %eax,0x80119f98
  gpu.pixels_per_line = (uint)(boot_param->graphic_config.pixels_per_line & 0xFFFFFFFF);
801085ce:	8b 45 fc             	mov    -0x4(%ebp),%eax
801085d1:	8b 50 34             	mov    0x34(%eax),%edx
801085d4:	8b 40 30             	mov    0x30(%eax),%eax
801085d7:	a3 9c 9f 11 80       	mov    %eax,0x80119f9c
}
801085dc:	90                   	nop
801085dd:	c9                   	leave
801085de:	c3                   	ret

801085df <graphic_draw_pixel>:

void graphic_draw_pixel(int x,int y,struct graphic_pixel * buffer){
801085df:	55                   	push   %ebp
801085e0:	89 e5                	mov    %esp,%ebp
801085e2:	83 ec 10             	sub    $0x10,%esp
  int pixel_addr = (sizeof(struct graphic_pixel))*(y*gpu.pixels_per_line + x);
801085e5:	8b 15 9c 9f 11 80    	mov    0x80119f9c,%edx
801085eb:	8b 45 0c             	mov    0xc(%ebp),%eax
801085ee:	0f af d0             	imul   %eax,%edx
801085f1:	8b 45 08             	mov    0x8(%ebp),%eax
801085f4:	01 d0                	add    %edx,%eax
801085f6:	c1 e0 02             	shl    $0x2,%eax
801085f9:	89 45 fc             	mov    %eax,-0x4(%ebp)
  struct graphic_pixel *pixel = (struct graphic_pixel *)(gpu.vvram_addr + pixel_addr);
801085fc:	8b 15 8c 9f 11 80    	mov    0x80119f8c,%edx
80108602:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108605:	01 d0                	add    %edx,%eax
80108607:	89 45 f8             	mov    %eax,-0x8(%ebp)
  pixel->blue = buffer->blue;
8010860a:	8b 45 10             	mov    0x10(%ebp),%eax
8010860d:	0f b6 10             	movzbl (%eax),%edx
80108610:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108613:	88 10                	mov    %dl,(%eax)
  pixel->green = buffer->green;
80108615:	8b 45 10             	mov    0x10(%ebp),%eax
80108618:	0f b6 50 01          	movzbl 0x1(%eax),%edx
8010861c:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010861f:	88 50 01             	mov    %dl,0x1(%eax)
  pixel->red = buffer->red;
80108622:	8b 45 10             	mov    0x10(%ebp),%eax
80108625:	0f b6 50 02          	movzbl 0x2(%eax),%edx
80108629:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010862c:	88 50 02             	mov    %dl,0x2(%eax)
}
8010862f:	90                   	nop
80108630:	c9                   	leave
80108631:	c3                   	ret

80108632 <graphic_scroll_up>:

void graphic_scroll_up(int height){
80108632:	55                   	push   %ebp
80108633:	89 e5                	mov    %esp,%ebp
80108635:	83 ec 18             	sub    $0x18,%esp
  int addr_diff = (sizeof(struct graphic_pixel))*gpu.pixels_per_line*height;
80108638:	8b 15 9c 9f 11 80    	mov    0x80119f9c,%edx
8010863e:	8b 45 08             	mov    0x8(%ebp),%eax
80108641:	0f af c2             	imul   %edx,%eax
80108644:	c1 e0 02             	shl    $0x2,%eax
80108647:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memmove((unsigned int *)gpu.vvram_addr,(unsigned int *)(gpu.vvram_addr + addr_diff),gpu.vram_size - addr_diff);
8010864a:	8b 15 90 9f 11 80    	mov    0x80119f90,%edx
80108650:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108653:	29 c2                	sub    %eax,%edx
80108655:	8b 0d 8c 9f 11 80    	mov    0x80119f8c,%ecx
8010865b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010865e:	01 c8                	add    %ecx,%eax
80108660:	89 c1                	mov    %eax,%ecx
80108662:	a1 8c 9f 11 80       	mov    0x80119f8c,%eax
80108667:	83 ec 04             	sub    $0x4,%esp
8010866a:	52                   	push   %edx
8010866b:	51                   	push   %ecx
8010866c:	50                   	push   %eax
8010866d:	e8 12 cb ff ff       	call   80105184 <memmove>
80108672:	83 c4 10             	add    $0x10,%esp
  memset((unsigned int *)(gpu.vvram_addr + gpu.vram_size - addr_diff),0,addr_diff);
80108675:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108678:	8b 0d 8c 9f 11 80    	mov    0x80119f8c,%ecx
8010867e:	8b 15 90 9f 11 80    	mov    0x80119f90,%edx
80108684:	01 d1                	add    %edx,%ecx
80108686:	8b 55 f4             	mov    -0xc(%ebp),%edx
80108689:	29 d1                	sub    %edx,%ecx
8010868b:	89 ca                	mov    %ecx,%edx
8010868d:	83 ec 04             	sub    $0x4,%esp
80108690:	50                   	push   %eax
80108691:	6a 00                	push   $0x0
80108693:	52                   	push   %edx
80108694:	e8 2c ca ff ff       	call   801050c5 <memset>
80108699:	83 c4 10             	add    $0x10,%esp
}
8010869c:	90                   	nop
8010869d:	c9                   	leave
8010869e:	c3                   	ret

8010869f <font_render>:
#include "font.h"


struct graphic_pixel black_pixel = {0x0,0x0,0x0,0x0};
struct graphic_pixel white_pixel = {0xFF,0xFF,0xFF,0x0};
void font_render(int x,int y,int index){
8010869f:	55                   	push   %ebp
801086a0:	89 e5                	mov    %esp,%ebp
801086a2:	53                   	push   %ebx
801086a3:	83 ec 14             	sub    $0x14,%esp
  int bin;
  for(int i=0;i<30;i++){
801086a6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801086ad:	e9 b1 00 00 00       	jmp    80108763 <font_render+0xc4>
    for(int j=14;j>-1;j--){
801086b2:	c7 45 f0 0e 00 00 00 	movl   $0xe,-0x10(%ebp)
801086b9:	e9 97 00 00 00       	jmp    80108755 <font_render+0xb6>
      bin = (font_bin[index-0x20][i])&(1 << j);
801086be:	8b 45 10             	mov    0x10(%ebp),%eax
801086c1:	83 e8 20             	sub    $0x20,%eax
801086c4:	6b d0 1e             	imul   $0x1e,%eax,%edx
801086c7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801086ca:	01 d0                	add    %edx,%eax
801086cc:	0f b7 84 00 00 ae 10 	movzwl -0x7fef5200(%eax,%eax,1),%eax
801086d3:	80 
801086d4:	0f b7 d0             	movzwl %ax,%edx
801086d7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801086da:	bb 01 00 00 00       	mov    $0x1,%ebx
801086df:	89 c1                	mov    %eax,%ecx
801086e1:	d3 e3                	shl    %cl,%ebx
801086e3:	89 d8                	mov    %ebx,%eax
801086e5:	21 d0                	and    %edx,%eax
801086e7:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(bin == (1 << j)){
801086ea:	8b 45 f0             	mov    -0x10(%ebp),%eax
801086ed:	ba 01 00 00 00       	mov    $0x1,%edx
801086f2:	89 c1                	mov    %eax,%ecx
801086f4:	d3 e2                	shl    %cl,%edx
801086f6:	89 d0                	mov    %edx,%eax
801086f8:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801086fb:	75 2b                	jne    80108728 <font_render+0x89>
        graphic_draw_pixel(x+(14-j),y+i,&white_pixel);
801086fd:	8b 55 0c             	mov    0xc(%ebp),%edx
80108700:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108703:	01 c2                	add    %eax,%edx
80108705:	b8 0e 00 00 00       	mov    $0xe,%eax
8010870a:	2b 45 f0             	sub    -0x10(%ebp),%eax
8010870d:	89 c1                	mov    %eax,%ecx
8010870f:	8b 45 08             	mov    0x8(%ebp),%eax
80108712:	01 c8                	add    %ecx,%eax
80108714:	83 ec 04             	sub    $0x4,%esp
80108717:	68 00 f5 10 80       	push   $0x8010f500
8010871c:	52                   	push   %edx
8010871d:	50                   	push   %eax
8010871e:	e8 bc fe ff ff       	call   801085df <graphic_draw_pixel>
80108723:	83 c4 10             	add    $0x10,%esp
80108726:	eb 29                	jmp    80108751 <font_render+0xb2>
      } else {
        graphic_draw_pixel(x+(14-j),y+i,&black_pixel);
80108728:	8b 55 0c             	mov    0xc(%ebp),%edx
8010872b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010872e:	01 c2                	add    %eax,%edx
80108730:	b8 0e 00 00 00       	mov    $0xe,%eax
80108735:	2b 45 f0             	sub    -0x10(%ebp),%eax
80108738:	89 c1                	mov    %eax,%ecx
8010873a:	8b 45 08             	mov    0x8(%ebp),%eax
8010873d:	01 c8                	add    %ecx,%eax
8010873f:	83 ec 04             	sub    $0x4,%esp
80108742:	68 a0 9f 11 80       	push   $0x80119fa0
80108747:	52                   	push   %edx
80108748:	50                   	push   %eax
80108749:	e8 91 fe ff ff       	call   801085df <graphic_draw_pixel>
8010874e:	83 c4 10             	add    $0x10,%esp
    for(int j=14;j>-1;j--){
80108751:	83 6d f0 01          	subl   $0x1,-0x10(%ebp)
80108755:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108759:	0f 89 5f ff ff ff    	jns    801086be <font_render+0x1f>
  for(int i=0;i<30;i++){
8010875f:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80108763:	83 7d f4 1d          	cmpl   $0x1d,-0xc(%ebp)
80108767:	0f 8e 45 ff ff ff    	jle    801086b2 <font_render+0x13>
      }
    }
  }
}
8010876d:	90                   	nop
8010876e:	90                   	nop
8010876f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108772:	c9                   	leave
80108773:	c3                   	ret

80108774 <font_render_string>:

void font_render_string(char *string,int row){
80108774:	55                   	push   %ebp
80108775:	89 e5                	mov    %esp,%ebp
80108777:	53                   	push   %ebx
80108778:	83 ec 14             	sub    $0x14,%esp
  int i = 0;
8010877b:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  while(string[i] && i < 52){
80108782:	eb 33                	jmp    801087b7 <font_render_string+0x43>
    font_render(i*15+2,row*30,string[i]);
80108784:	8b 55 f4             	mov    -0xc(%ebp),%edx
80108787:	8b 45 08             	mov    0x8(%ebp),%eax
8010878a:	01 d0                	add    %edx,%eax
8010878c:	0f b6 00             	movzbl (%eax),%eax
8010878f:	0f be d8             	movsbl %al,%ebx
80108792:	8b 45 0c             	mov    0xc(%ebp),%eax
80108795:	6b c8 1e             	imul   $0x1e,%eax,%ecx
80108798:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010879b:	89 d0                	mov    %edx,%eax
8010879d:	c1 e0 04             	shl    $0x4,%eax
801087a0:	29 d0                	sub    %edx,%eax
801087a2:	83 c0 02             	add    $0x2,%eax
801087a5:	83 ec 04             	sub    $0x4,%esp
801087a8:	53                   	push   %ebx
801087a9:	51                   	push   %ecx
801087aa:	50                   	push   %eax
801087ab:	e8 ef fe ff ff       	call   8010869f <font_render>
801087b0:	83 c4 10             	add    $0x10,%esp
    i++;
801087b3:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
  while(string[i] && i < 52){
801087b7:	8b 55 f4             	mov    -0xc(%ebp),%edx
801087ba:	8b 45 08             	mov    0x8(%ebp),%eax
801087bd:	01 d0                	add    %edx,%eax
801087bf:	0f b6 00             	movzbl (%eax),%eax
801087c2:	84 c0                	test   %al,%al
801087c4:	74 06                	je     801087cc <font_render_string+0x58>
801087c6:	83 7d f4 33          	cmpl   $0x33,-0xc(%ebp)
801087ca:	7e b8                	jle    80108784 <font_render_string+0x10>
  }
}
801087cc:	90                   	nop
801087cd:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801087d0:	c9                   	leave
801087d1:	c3                   	ret

801087d2 <pci_init>:
#include "pci.h"
#include "defs.h"
#include "types.h"
#include "i8254.h"

void pci_init(){
801087d2:	55                   	push   %ebp
801087d3:	89 e5                	mov    %esp,%ebp
801087d5:	53                   	push   %ebx
801087d6:	83 ec 14             	sub    $0x14,%esp
  uint data;
  for(int i=0;i<256;i++){
801087d9:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801087e0:	eb 6b                	jmp    8010884d <pci_init+0x7b>
    for(int j=0;j<32;j++){
801087e2:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801087e9:	eb 58                	jmp    80108843 <pci_init+0x71>
      for(int k=0;k<8;k++){
801087eb:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
801087f2:	eb 45                	jmp    80108839 <pci_init+0x67>
      pci_access_config(i,j,k,0,&data);
801087f4:	8b 4d ec             	mov    -0x14(%ebp),%ecx
801087f7:	8b 55 f0             	mov    -0x10(%ebp),%edx
801087fa:	8b 45 f4             	mov    -0xc(%ebp),%eax
801087fd:	83 ec 0c             	sub    $0xc,%esp
80108800:	8d 5d e8             	lea    -0x18(%ebp),%ebx
80108803:	53                   	push   %ebx
80108804:	6a 00                	push   $0x0
80108806:	51                   	push   %ecx
80108807:	52                   	push   %edx
80108808:	50                   	push   %eax
80108809:	e8 b0 00 00 00       	call   801088be <pci_access_config>
8010880e:	83 c4 20             	add    $0x20,%esp
      if((data&0xFFFF) != 0xFFFF){
80108811:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108814:	0f b7 c0             	movzwl %ax,%eax
80108817:	3d ff ff 00 00       	cmp    $0xffff,%eax
8010881c:	74 17                	je     80108835 <pci_init+0x63>
        pci_init_device(i,j,k);
8010881e:	8b 4d ec             	mov    -0x14(%ebp),%ecx
80108821:	8b 55 f0             	mov    -0x10(%ebp),%edx
80108824:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108827:	83 ec 04             	sub    $0x4,%esp
8010882a:	51                   	push   %ecx
8010882b:	52                   	push   %edx
8010882c:	50                   	push   %eax
8010882d:	e8 37 01 00 00       	call   80108969 <pci_init_device>
80108832:	83 c4 10             	add    $0x10,%esp
      for(int k=0;k<8;k++){
80108835:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
80108839:	83 7d ec 07          	cmpl   $0x7,-0x14(%ebp)
8010883d:	7e b5                	jle    801087f4 <pci_init+0x22>
    for(int j=0;j<32;j++){
8010883f:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80108843:	83 7d f0 1f          	cmpl   $0x1f,-0x10(%ebp)
80108847:	7e a2                	jle    801087eb <pci_init+0x19>
  for(int i=0;i<256;i++){
80108849:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010884d:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80108854:	7e 8c                	jle    801087e2 <pci_init+0x10>
      }
      }
    }
  }
}
80108856:	90                   	nop
80108857:	90                   	nop
80108858:	8b 5d fc             	mov    -0x4(%ebp),%ebx
8010885b:	c9                   	leave
8010885c:	c3                   	ret

8010885d <pci_write_config>:

void pci_write_config(uint config){
8010885d:	55                   	push   %ebp
8010885e:	89 e5                	mov    %esp,%ebp
  asm("mov $0xCF8,%%edx\n\t"
80108860:	8b 45 08             	mov    0x8(%ebp),%eax
80108863:	ba f8 0c 00 00       	mov    $0xcf8,%edx
80108868:	89 c0                	mov    %eax,%eax
8010886a:	ef                   	out    %eax,(%dx)
      "mov %0,%%eax\n\t"
      "out %%eax,%%dx\n\t"
      : :"r"(config));
}
8010886b:	90                   	nop
8010886c:	5d                   	pop    %ebp
8010886d:	c3                   	ret

8010886e <pci_write_data>:

void pci_write_data(uint config){
8010886e:	55                   	push   %ebp
8010886f:	89 e5                	mov    %esp,%ebp
  asm("mov $0xCFC,%%edx\n\t"
80108871:	8b 45 08             	mov    0x8(%ebp),%eax
80108874:	ba fc 0c 00 00       	mov    $0xcfc,%edx
80108879:	89 c0                	mov    %eax,%eax
8010887b:	ef                   	out    %eax,(%dx)
      "mov %0,%%eax\n\t"
      "out %%eax,%%dx\n\t"
      : :"r"(config));
}
8010887c:	90                   	nop
8010887d:	5d                   	pop    %ebp
8010887e:	c3                   	ret

8010887f <pci_read_config>:
uint pci_read_config(){
8010887f:	55                   	push   %ebp
80108880:	89 e5                	mov    %esp,%ebp
80108882:	83 ec 18             	sub    $0x18,%esp
  uint data;
  asm("mov $0xCFC,%%edx\n\t"
80108885:	ba fc 0c 00 00       	mov    $0xcfc,%edx
8010888a:	ed                   	in     (%dx),%eax
8010888b:	89 45 f4             	mov    %eax,-0xc(%ebp)
      "in %%dx,%%eax\n\t"
      "mov %%eax,%0"
      :"=m"(data):);
  microdelay(200);
8010888e:	83 ec 0c             	sub    $0xc,%esp
80108891:	68 c8 00 00 00       	push   $0xc8
80108896:	e8 80 a7 ff ff       	call   8010301b <microdelay>
8010889b:	83 c4 10             	add    $0x10,%esp
  return data;
8010889e:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801088a1:	c9                   	leave
801088a2:	c3                   	ret

801088a3 <pci_test>:


void pci_test(){
801088a3:	55                   	push   %ebp
801088a4:	89 e5                	mov    %esp,%ebp
801088a6:	83 ec 10             	sub    $0x10,%esp
  uint data = 0x80001804;
801088a9:	c7 45 fc 04 18 00 80 	movl   $0x80001804,-0x4(%ebp)
  pci_write_config(data);
801088b0:	ff 75 fc             	push   -0x4(%ebp)
801088b3:	e8 a5 ff ff ff       	call   8010885d <pci_write_config>
801088b8:	83 c4 04             	add    $0x4,%esp
}
801088bb:	90                   	nop
801088bc:	c9                   	leave
801088bd:	c3                   	ret

801088be <pci_access_config>:

void pci_access_config(uint bus_num,uint device_num,uint function_num,uint reg_addr,uint *data){
801088be:	55                   	push   %ebp
801088bf:	89 e5                	mov    %esp,%ebp
801088c1:	83 ec 18             	sub    $0x18,%esp
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
801088c4:	8b 45 08             	mov    0x8(%ebp),%eax
801088c7:	c1 e0 10             	shl    $0x10,%eax
801088ca:	25 00 00 ff 00       	and    $0xff0000,%eax
801088cf:	89 c2                	mov    %eax,%edx
801088d1:	8b 45 0c             	mov    0xc(%ebp),%eax
801088d4:	c1 e0 0b             	shl    $0xb,%eax
801088d7:	0f b7 c0             	movzwl %ax,%eax
801088da:	09 c2                	or     %eax,%edx
801088dc:	8b 45 10             	mov    0x10(%ebp),%eax
801088df:	c1 e0 08             	shl    $0x8,%eax
801088e2:	25 00 07 00 00       	and    $0x700,%eax
801088e7:	09 c2                	or     %eax,%edx
    (reg_addr & 0xFC) | 0x80000000;
801088e9:	8b 45 14             	mov    0x14(%ebp),%eax
801088ec:	25 fc 00 00 00       	and    $0xfc,%eax
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
801088f1:	09 d0                	or     %edx,%eax
801088f3:	0d 00 00 00 80       	or     $0x80000000,%eax
801088f8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  pci_write_config(config_addr);
801088fb:	ff 75 f4             	push   -0xc(%ebp)
801088fe:	e8 5a ff ff ff       	call   8010885d <pci_write_config>
80108903:	83 c4 04             	add    $0x4,%esp
  *data = pci_read_config();
80108906:	e8 74 ff ff ff       	call   8010887f <pci_read_config>
8010890b:	8b 55 18             	mov    0x18(%ebp),%edx
8010890e:	89 02                	mov    %eax,(%edx)
}
80108910:	90                   	nop
80108911:	c9                   	leave
80108912:	c3                   	ret

80108913 <pci_write_config_register>:

void pci_write_config_register(uint bus_num,uint device_num,uint function_num,uint reg_addr,uint data){
80108913:	55                   	push   %ebp
80108914:	89 e5                	mov    %esp,%ebp
80108916:	83 ec 10             	sub    $0x10,%esp
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
80108919:	8b 45 08             	mov    0x8(%ebp),%eax
8010891c:	c1 e0 10             	shl    $0x10,%eax
8010891f:	25 00 00 ff 00       	and    $0xff0000,%eax
80108924:	89 c2                	mov    %eax,%edx
80108926:	8b 45 0c             	mov    0xc(%ebp),%eax
80108929:	c1 e0 0b             	shl    $0xb,%eax
8010892c:	0f b7 c0             	movzwl %ax,%eax
8010892f:	09 c2                	or     %eax,%edx
80108931:	8b 45 10             	mov    0x10(%ebp),%eax
80108934:	c1 e0 08             	shl    $0x8,%eax
80108937:	25 00 07 00 00       	and    $0x700,%eax
8010893c:	09 c2                	or     %eax,%edx
    (reg_addr & 0xFC) | 0x80000000;
8010893e:	8b 45 14             	mov    0x14(%ebp),%eax
80108941:	25 fc 00 00 00       	and    $0xfc,%eax
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
80108946:	09 d0                	or     %edx,%eax
80108948:	0d 00 00 00 80       	or     $0x80000000,%eax
8010894d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  pci_write_config(config_addr);
80108950:	ff 75 fc             	push   -0x4(%ebp)
80108953:	e8 05 ff ff ff       	call   8010885d <pci_write_config>
80108958:	83 c4 04             	add    $0x4,%esp
  pci_write_data(data);
8010895b:	ff 75 18             	push   0x18(%ebp)
8010895e:	e8 0b ff ff ff       	call   8010886e <pci_write_data>
80108963:	83 c4 04             	add    $0x4,%esp
}
80108966:	90                   	nop
80108967:	c9                   	leave
80108968:	c3                   	ret

80108969 <pci_init_device>:

struct pci_dev dev;
void pci_init_device(uint bus_num,uint device_num,uint function_num){
80108969:	55                   	push   %ebp
8010896a:	89 e5                	mov    %esp,%ebp
8010896c:	53                   	push   %ebx
8010896d:	83 ec 14             	sub    $0x14,%esp
  uint data;
  dev.bus_num = bus_num;
80108970:	8b 45 08             	mov    0x8(%ebp),%eax
80108973:	a2 a4 9f 11 80       	mov    %al,0x80119fa4
  dev.device_num = device_num;
80108978:	8b 45 0c             	mov    0xc(%ebp),%eax
8010897b:	a2 a5 9f 11 80       	mov    %al,0x80119fa5
  dev.function_num = function_num;
80108980:	8b 45 10             	mov    0x10(%ebp),%eax
80108983:	a2 a6 9f 11 80       	mov    %al,0x80119fa6
  cprintf("PCI Device Found Bus:0x%x Device:0x%x Function:%x\n",bus_num,device_num,function_num);
80108988:	ff 75 10             	push   0x10(%ebp)
8010898b:	ff 75 0c             	push   0xc(%ebp)
8010898e:	ff 75 08             	push   0x8(%ebp)
80108991:	68 44 c4 10 80       	push   $0x8010c444
80108996:	e8 59 7a ff ff       	call   801003f4 <cprintf>
8010899b:	83 c4 10             	add    $0x10,%esp
  
  pci_access_config(bus_num,device_num,function_num,0,&data);
8010899e:	83 ec 0c             	sub    $0xc,%esp
801089a1:	8d 45 ec             	lea    -0x14(%ebp),%eax
801089a4:	50                   	push   %eax
801089a5:	6a 00                	push   $0x0
801089a7:	ff 75 10             	push   0x10(%ebp)
801089aa:	ff 75 0c             	push   0xc(%ebp)
801089ad:	ff 75 08             	push   0x8(%ebp)
801089b0:	e8 09 ff ff ff       	call   801088be <pci_access_config>
801089b5:	83 c4 20             	add    $0x20,%esp
  uint device_id = data>>16;
801089b8:	8b 45 ec             	mov    -0x14(%ebp),%eax
801089bb:	c1 e8 10             	shr    $0x10,%eax
801089be:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint vendor_id = data&0xFFFF;
801089c1:	8b 45 ec             	mov    -0x14(%ebp),%eax
801089c4:	25 ff ff 00 00       	and    $0xffff,%eax
801089c9:	89 45 f0             	mov    %eax,-0x10(%ebp)
  dev.device_id = device_id;
801089cc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801089cf:	a3 a8 9f 11 80       	mov    %eax,0x80119fa8
  dev.vendor_id = vendor_id;
801089d4:	8b 45 f0             	mov    -0x10(%ebp),%eax
801089d7:	a3 ac 9f 11 80       	mov    %eax,0x80119fac
  cprintf("  Device ID:0x%x  Vendor ID:0x%x\n",device_id,vendor_id);
801089dc:	83 ec 04             	sub    $0x4,%esp
801089df:	ff 75 f0             	push   -0x10(%ebp)
801089e2:	ff 75 f4             	push   -0xc(%ebp)
801089e5:	68 78 c4 10 80       	push   $0x8010c478
801089ea:	e8 05 7a ff ff       	call   801003f4 <cprintf>
801089ef:	83 c4 10             	add    $0x10,%esp
  
  pci_access_config(bus_num,device_num,function_num,0x8,&data);
801089f2:	83 ec 0c             	sub    $0xc,%esp
801089f5:	8d 45 ec             	lea    -0x14(%ebp),%eax
801089f8:	50                   	push   %eax
801089f9:	6a 08                	push   $0x8
801089fb:	ff 75 10             	push   0x10(%ebp)
801089fe:	ff 75 0c             	push   0xc(%ebp)
80108a01:	ff 75 08             	push   0x8(%ebp)
80108a04:	e8 b5 fe ff ff       	call   801088be <pci_access_config>
80108a09:	83 c4 20             	add    $0x20,%esp
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108a0c:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a0f:	0f b6 c8             	movzbl %al,%ecx
      data>>24,(data>>16)&0xFF,(data>>8)&0xFF,data&0xFF);
80108a12:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a15:	c1 e8 08             	shr    $0x8,%eax
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108a18:	0f b6 d0             	movzbl %al,%edx
      data>>24,(data>>16)&0xFF,(data>>8)&0xFF,data&0xFF);
80108a1b:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a1e:	c1 e8 10             	shr    $0x10,%eax
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108a21:	0f b6 c0             	movzbl %al,%eax
80108a24:	8b 5d ec             	mov    -0x14(%ebp),%ebx
80108a27:	c1 eb 18             	shr    $0x18,%ebx
80108a2a:	83 ec 0c             	sub    $0xc,%esp
80108a2d:	51                   	push   %ecx
80108a2e:	52                   	push   %edx
80108a2f:	50                   	push   %eax
80108a30:	53                   	push   %ebx
80108a31:	68 9c c4 10 80       	push   $0x8010c49c
80108a36:	e8 b9 79 ff ff       	call   801003f4 <cprintf>
80108a3b:	83 c4 20             	add    $0x20,%esp
  dev.base_class = data>>24;
80108a3e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a41:	c1 e8 18             	shr    $0x18,%eax
80108a44:	a2 b0 9f 11 80       	mov    %al,0x80119fb0
  dev.sub_class = (data>>16)&0xFF;
80108a49:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a4c:	c1 e8 10             	shr    $0x10,%eax
80108a4f:	a2 b1 9f 11 80       	mov    %al,0x80119fb1
  dev.interface = (data>>8)&0xFF;
80108a54:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a57:	c1 e8 08             	shr    $0x8,%eax
80108a5a:	a2 b2 9f 11 80       	mov    %al,0x80119fb2
  dev.revision_id = data&0xFF;
80108a5f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a62:	a2 b3 9f 11 80       	mov    %al,0x80119fb3
  
  pci_access_config(bus_num,device_num,function_num,0x10,&data);
80108a67:	83 ec 0c             	sub    $0xc,%esp
80108a6a:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108a6d:	50                   	push   %eax
80108a6e:	6a 10                	push   $0x10
80108a70:	ff 75 10             	push   0x10(%ebp)
80108a73:	ff 75 0c             	push   0xc(%ebp)
80108a76:	ff 75 08             	push   0x8(%ebp)
80108a79:	e8 40 fe ff ff       	call   801088be <pci_access_config>
80108a7e:	83 c4 20             	add    $0x20,%esp
  dev.bar0 = data;
80108a81:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a84:	a3 b4 9f 11 80       	mov    %eax,0x80119fb4
  pci_access_config(bus_num,device_num,function_num,0x14,&data);
80108a89:	83 ec 0c             	sub    $0xc,%esp
80108a8c:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108a8f:	50                   	push   %eax
80108a90:	6a 14                	push   $0x14
80108a92:	ff 75 10             	push   0x10(%ebp)
80108a95:	ff 75 0c             	push   0xc(%ebp)
80108a98:	ff 75 08             	push   0x8(%ebp)
80108a9b:	e8 1e fe ff ff       	call   801088be <pci_access_config>
80108aa0:	83 c4 20             	add    $0x20,%esp
  dev.bar1 = data;
80108aa3:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108aa6:	a3 b8 9f 11 80       	mov    %eax,0x80119fb8
  if(device_id == I8254_DEVICE_ID && vendor_id == I8254_VENDOR_ID){
80108aab:	81 7d f4 0e 10 00 00 	cmpl   $0x100e,-0xc(%ebp)
80108ab2:	75 5a                	jne    80108b0e <pci_init_device+0x1a5>
80108ab4:	81 7d f0 86 80 00 00 	cmpl   $0x8086,-0x10(%ebp)
80108abb:	75 51                	jne    80108b0e <pci_init_device+0x1a5>
    cprintf("E1000 Ethernet NIC Found\n");
80108abd:	83 ec 0c             	sub    $0xc,%esp
80108ac0:	68 e1 c4 10 80       	push   $0x8010c4e1
80108ac5:	e8 2a 79 ff ff       	call   801003f4 <cprintf>
80108aca:	83 c4 10             	add    $0x10,%esp
    pci_access_config(bus_num,device_num,function_num,0xF0,&data);
80108acd:	83 ec 0c             	sub    $0xc,%esp
80108ad0:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108ad3:	50                   	push   %eax
80108ad4:	68 f0 00 00 00       	push   $0xf0
80108ad9:	ff 75 10             	push   0x10(%ebp)
80108adc:	ff 75 0c             	push   0xc(%ebp)
80108adf:	ff 75 08             	push   0x8(%ebp)
80108ae2:	e8 d7 fd ff ff       	call   801088be <pci_access_config>
80108ae7:	83 c4 20             	add    $0x20,%esp
    cprintf("Message Control:%x\n",data);
80108aea:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108aed:	83 ec 08             	sub    $0x8,%esp
80108af0:	50                   	push   %eax
80108af1:	68 fb c4 10 80       	push   $0x8010c4fb
80108af6:	e8 f9 78 ff ff       	call   801003f4 <cprintf>
80108afb:	83 c4 10             	add    $0x10,%esp
    i8254_init(&dev);
80108afe:	83 ec 0c             	sub    $0xc,%esp
80108b01:	68 a4 9f 11 80       	push   $0x80119fa4
80108b06:	e8 09 00 00 00       	call   80108b14 <i8254_init>
80108b0b:	83 c4 10             	add    $0x10,%esp
  }
}
80108b0e:	90                   	nop
80108b0f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108b12:	c9                   	leave
80108b13:	c3                   	ret

80108b14 <i8254_init>:

uint base_addr;
uchar mac_addr[6] = {0};
uchar my_ip[4] = {10,0,1,10}; 
uint *intr_addr;
void i8254_init(struct pci_dev *dev){
80108b14:	55                   	push   %ebp
80108b15:	89 e5                	mov    %esp,%ebp
80108b17:	53                   	push   %ebx
80108b18:	83 ec 14             	sub    $0x14,%esp
  uint cmd_reg;
  //Enable Bus Master
  pci_access_config(dev->bus_num,dev->device_num,dev->function_num,0x04,&cmd_reg);
80108b1b:	8b 45 08             	mov    0x8(%ebp),%eax
80108b1e:	0f b6 40 02          	movzbl 0x2(%eax),%eax
80108b22:	0f b6 c8             	movzbl %al,%ecx
80108b25:	8b 45 08             	mov    0x8(%ebp),%eax
80108b28:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108b2c:	0f b6 d0             	movzbl %al,%edx
80108b2f:	8b 45 08             	mov    0x8(%ebp),%eax
80108b32:	0f b6 00             	movzbl (%eax),%eax
80108b35:	0f b6 c0             	movzbl %al,%eax
80108b38:	83 ec 0c             	sub    $0xc,%esp
80108b3b:	8d 5d ec             	lea    -0x14(%ebp),%ebx
80108b3e:	53                   	push   %ebx
80108b3f:	6a 04                	push   $0x4
80108b41:	51                   	push   %ecx
80108b42:	52                   	push   %edx
80108b43:	50                   	push   %eax
80108b44:	e8 75 fd ff ff       	call   801088be <pci_access_config>
80108b49:	83 c4 20             	add    $0x20,%esp
  cmd_reg = cmd_reg | PCI_CMD_BUS_MASTER;
80108b4c:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108b4f:	83 c8 04             	or     $0x4,%eax
80108b52:	89 45 ec             	mov    %eax,-0x14(%ebp)
  pci_write_config_register(dev->bus_num,dev->device_num,dev->function_num,0x04,cmd_reg);
80108b55:	8b 5d ec             	mov    -0x14(%ebp),%ebx
80108b58:	8b 45 08             	mov    0x8(%ebp),%eax
80108b5b:	0f b6 40 02          	movzbl 0x2(%eax),%eax
80108b5f:	0f b6 c8             	movzbl %al,%ecx
80108b62:	8b 45 08             	mov    0x8(%ebp),%eax
80108b65:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108b69:	0f b6 d0             	movzbl %al,%edx
80108b6c:	8b 45 08             	mov    0x8(%ebp),%eax
80108b6f:	0f b6 00             	movzbl (%eax),%eax
80108b72:	0f b6 c0             	movzbl %al,%eax
80108b75:	83 ec 0c             	sub    $0xc,%esp
80108b78:	53                   	push   %ebx
80108b79:	6a 04                	push   $0x4
80108b7b:	51                   	push   %ecx
80108b7c:	52                   	push   %edx
80108b7d:	50                   	push   %eax
80108b7e:	e8 90 fd ff ff       	call   80108913 <pci_write_config_register>
80108b83:	83 c4 20             	add    $0x20,%esp
  
  base_addr = PCI_P2V(dev->bar0);
80108b86:	8b 45 08             	mov    0x8(%ebp),%eax
80108b89:	8b 40 10             	mov    0x10(%eax),%eax
80108b8c:	05 00 00 00 40       	add    $0x40000000,%eax
80108b91:	a3 bc 9f 11 80       	mov    %eax,0x80119fbc
  uint *ctrl = (uint *)base_addr;
80108b96:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108b9b:	89 45 f4             	mov    %eax,-0xc(%ebp)
  //Disable Interrupts
  uint *imc = (uint *)(base_addr+0xD8);
80108b9e:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108ba3:	05 d8 00 00 00       	add    $0xd8,%eax
80108ba8:	89 45 f0             	mov    %eax,-0x10(%ebp)
  *imc = 0xFFFFFFFF;
80108bab:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108bae:	c7 00 ff ff ff ff    	movl   $0xffffffff,(%eax)
  
  //Reset NIC
  *ctrl = *ctrl | I8254_CTRL_RST;
80108bb4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108bb7:	8b 00                	mov    (%eax),%eax
80108bb9:	0d 00 00 00 04       	or     $0x4000000,%eax
80108bbe:	89 c2                	mov    %eax,%edx
80108bc0:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108bc3:	89 10                	mov    %edx,(%eax)

  //Enable Interrupts
  *imc = 0xFFFFFFFF;
80108bc5:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108bc8:	c7 00 ff ff ff ff    	movl   $0xffffffff,(%eax)

  //Enable Link
  *ctrl |= I8254_CTRL_SLU;
80108bce:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108bd1:	8b 00                	mov    (%eax),%eax
80108bd3:	83 c8 40             	or     $0x40,%eax
80108bd6:	89 c2                	mov    %eax,%edx
80108bd8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108bdb:	89 10                	mov    %edx,(%eax)
  
  //General Configuration
  *ctrl &= (~I8254_CTRL_PHY_RST | ~I8254_CTRL_VME | ~I8254_CTRL_ILOS);
80108bdd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108be0:	8b 10                	mov    (%eax),%edx
80108be2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108be5:	89 10                	mov    %edx,(%eax)
  cprintf("E1000 General Configuration Done\n");
80108be7:	83 ec 0c             	sub    $0xc,%esp
80108bea:	68 10 c5 10 80       	push   $0x8010c510
80108bef:	e8 00 78 ff ff       	call   801003f4 <cprintf>
80108bf4:	83 c4 10             	add    $0x10,%esp
  intr_addr = (uint *)kalloc();
80108bf7:	e8 8e a0 ff ff       	call   80102c8a <kalloc>
80108bfc:	a3 c8 9f 11 80       	mov    %eax,0x80119fc8
  *intr_addr = 0;
80108c01:	a1 c8 9f 11 80       	mov    0x80119fc8,%eax
80108c06:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  cprintf("INTR_ADDR:%x\n",intr_addr);
80108c0c:	a1 c8 9f 11 80       	mov    0x80119fc8,%eax
80108c11:	83 ec 08             	sub    $0x8,%esp
80108c14:	50                   	push   %eax
80108c15:	68 32 c5 10 80       	push   $0x8010c532
80108c1a:	e8 d5 77 ff ff       	call   801003f4 <cprintf>
80108c1f:	83 c4 10             	add    $0x10,%esp
  i8254_init_recv();
80108c22:	e8 50 00 00 00       	call   80108c77 <i8254_init_recv>
  i8254_init_send();
80108c27:	e8 69 03 00 00       	call   80108f95 <i8254_init_send>
  cprintf("IP Address %d.%d.%d.%d\n",
      my_ip[0],
      my_ip[1],
      my_ip[2],
      my_ip[3]);
80108c2c:	0f b6 05 07 f5 10 80 	movzbl 0x8010f507,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108c33:	0f b6 d8             	movzbl %al,%ebx
      my_ip[2],
80108c36:	0f b6 05 06 f5 10 80 	movzbl 0x8010f506,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108c3d:	0f b6 c8             	movzbl %al,%ecx
      my_ip[1],
80108c40:	0f b6 05 05 f5 10 80 	movzbl 0x8010f505,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108c47:	0f b6 d0             	movzbl %al,%edx
      my_ip[0],
80108c4a:	0f b6 05 04 f5 10 80 	movzbl 0x8010f504,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108c51:	0f b6 c0             	movzbl %al,%eax
80108c54:	83 ec 0c             	sub    $0xc,%esp
80108c57:	53                   	push   %ebx
80108c58:	51                   	push   %ecx
80108c59:	52                   	push   %edx
80108c5a:	50                   	push   %eax
80108c5b:	68 40 c5 10 80       	push   $0x8010c540
80108c60:	e8 8f 77 ff ff       	call   801003f4 <cprintf>
80108c65:	83 c4 20             	add    $0x20,%esp
  *imc = 0x0;
80108c68:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108c6b:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
}
80108c71:	90                   	nop
80108c72:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108c75:	c9                   	leave
80108c76:	c3                   	ret

80108c77 <i8254_init_recv>:

void i8254_init_recv(){
80108c77:	55                   	push   %ebp
80108c78:	89 e5                	mov    %esp,%ebp
80108c7a:	57                   	push   %edi
80108c7b:	56                   	push   %esi
80108c7c:	53                   	push   %ebx
80108c7d:	83 ec 6c             	sub    $0x6c,%esp
  
  uint data_l = i8254_read_eeprom(0x0);
80108c80:	83 ec 0c             	sub    $0xc,%esp
80108c83:	6a 00                	push   $0x0
80108c85:	e8 e8 04 00 00       	call   80109172 <i8254_read_eeprom>
80108c8a:	83 c4 10             	add    $0x10,%esp
80108c8d:	89 45 d8             	mov    %eax,-0x28(%ebp)
  mac_addr[0] = data_l&0xFF;
80108c90:	8b 45 d8             	mov    -0x28(%ebp),%eax
80108c93:	a2 c0 9f 11 80       	mov    %al,0x80119fc0
  mac_addr[1] = data_l>>8;
80108c98:	8b 45 d8             	mov    -0x28(%ebp),%eax
80108c9b:	c1 e8 08             	shr    $0x8,%eax
80108c9e:	a2 c1 9f 11 80       	mov    %al,0x80119fc1
  uint data_m = i8254_read_eeprom(0x1);
80108ca3:	83 ec 0c             	sub    $0xc,%esp
80108ca6:	6a 01                	push   $0x1
80108ca8:	e8 c5 04 00 00       	call   80109172 <i8254_read_eeprom>
80108cad:	83 c4 10             	add    $0x10,%esp
80108cb0:	89 45 d4             	mov    %eax,-0x2c(%ebp)
  mac_addr[2] = data_m&0xFF;
80108cb3:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108cb6:	a2 c2 9f 11 80       	mov    %al,0x80119fc2
  mac_addr[3] = data_m>>8;
80108cbb:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108cbe:	c1 e8 08             	shr    $0x8,%eax
80108cc1:	a2 c3 9f 11 80       	mov    %al,0x80119fc3
  uint data_h = i8254_read_eeprom(0x2);
80108cc6:	83 ec 0c             	sub    $0xc,%esp
80108cc9:	6a 02                	push   $0x2
80108ccb:	e8 a2 04 00 00       	call   80109172 <i8254_read_eeprom>
80108cd0:	83 c4 10             	add    $0x10,%esp
80108cd3:	89 45 d0             	mov    %eax,-0x30(%ebp)
  mac_addr[4] = data_h&0xFF;
80108cd6:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108cd9:	a2 c4 9f 11 80       	mov    %al,0x80119fc4
  mac_addr[5] = data_h>>8;
80108cde:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108ce1:	c1 e8 08             	shr    $0x8,%eax
80108ce4:	a2 c5 9f 11 80       	mov    %al,0x80119fc5
      mac_addr[0],
      mac_addr[1],
      mac_addr[2],
      mac_addr[3],
      mac_addr[4],
      mac_addr[5]);
80108ce9:	0f b6 05 c5 9f 11 80 	movzbl 0x80119fc5,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108cf0:	0f b6 f8             	movzbl %al,%edi
      mac_addr[4],
80108cf3:	0f b6 05 c4 9f 11 80 	movzbl 0x80119fc4,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108cfa:	0f b6 f0             	movzbl %al,%esi
      mac_addr[3],
80108cfd:	0f b6 05 c3 9f 11 80 	movzbl 0x80119fc3,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d04:	0f b6 d8             	movzbl %al,%ebx
      mac_addr[2],
80108d07:	0f b6 05 c2 9f 11 80 	movzbl 0x80119fc2,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d0e:	0f b6 c8             	movzbl %al,%ecx
      mac_addr[1],
80108d11:	0f b6 05 c1 9f 11 80 	movzbl 0x80119fc1,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d18:	0f b6 d0             	movzbl %al,%edx
      mac_addr[0],
80108d1b:	0f b6 05 c0 9f 11 80 	movzbl 0x80119fc0,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d22:	0f b6 c0             	movzbl %al,%eax
80108d25:	83 ec 04             	sub    $0x4,%esp
80108d28:	57                   	push   %edi
80108d29:	56                   	push   %esi
80108d2a:	53                   	push   %ebx
80108d2b:	51                   	push   %ecx
80108d2c:	52                   	push   %edx
80108d2d:	50                   	push   %eax
80108d2e:	68 58 c5 10 80       	push   $0x8010c558
80108d33:	e8 bc 76 ff ff       	call   801003f4 <cprintf>
80108d38:	83 c4 20             	add    $0x20,%esp

  uint *ral = (uint *)(base_addr + 0x5400);
80108d3b:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108d40:	05 00 54 00 00       	add    $0x5400,%eax
80108d45:	89 45 cc             	mov    %eax,-0x34(%ebp)
  uint *rah = (uint *)(base_addr + 0x5404);
80108d48:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108d4d:	05 04 54 00 00       	add    $0x5404,%eax
80108d52:	89 45 c8             	mov    %eax,-0x38(%ebp)

  *ral = (data_l | (data_m << 16));
80108d55:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108d58:	c1 e0 10             	shl    $0x10,%eax
80108d5b:	0b 45 d8             	or     -0x28(%ebp),%eax
80108d5e:	89 c2                	mov    %eax,%edx
80108d60:	8b 45 cc             	mov    -0x34(%ebp),%eax
80108d63:	89 10                	mov    %edx,(%eax)
  *rah = (data_h | I8254_RAH_AS_DEST | I8254_RAH_AV);
80108d65:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d68:	0d 00 00 00 80       	or     $0x80000000,%eax
80108d6d:	89 c2                	mov    %eax,%edx
80108d6f:	8b 45 c8             	mov    -0x38(%ebp),%eax
80108d72:	89 10                	mov    %edx,(%eax)

  uint *mta = (uint *)(base_addr + 0x5200);
80108d74:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108d79:	05 00 52 00 00       	add    $0x5200,%eax
80108d7e:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  for(int i=0;i<128;i++){
80108d81:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80108d88:	eb 19                	jmp    80108da3 <i8254_init_recv+0x12c>
    mta[i] = 0;
80108d8a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108d8d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80108d94:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80108d97:	01 d0                	add    %edx,%eax
80108d99:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(int i=0;i<128;i++){
80108d9f:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80108da3:	83 7d e4 7f          	cmpl   $0x7f,-0x1c(%ebp)
80108da7:	7e e1                	jle    80108d8a <i8254_init_recv+0x113>
  }

  uint *ims = (uint *)(base_addr + 0xD0);
80108da9:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108dae:	05 d0 00 00 00       	add    $0xd0,%eax
80108db3:	89 45 c0             	mov    %eax,-0x40(%ebp)
  *ims = (I8254_IMS_RXT0 | I8254_IMS_RXDMT0 | I8254_IMS_RXSEQ | I8254_IMS_LSC | I8254_IMS_RXO);
80108db6:	8b 45 c0             	mov    -0x40(%ebp),%eax
80108db9:	c7 00 dc 00 00 00    	movl   $0xdc,(%eax)
  uint *ics = (uint *)(base_addr + 0xC8);
80108dbf:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108dc4:	05 c8 00 00 00       	add    $0xc8,%eax
80108dc9:	89 45 bc             	mov    %eax,-0x44(%ebp)
  *ics = (I8254_IMS_RXT0 | I8254_IMS_RXDMT0 | I8254_IMS_RXSEQ | I8254_IMS_LSC | I8254_IMS_RXO);
80108dcc:	8b 45 bc             	mov    -0x44(%ebp),%eax
80108dcf:	c7 00 dc 00 00 00    	movl   $0xdc,(%eax)



  uint *rxdctl = (uint *)(base_addr + 0x2828);
80108dd5:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108dda:	05 28 28 00 00       	add    $0x2828,%eax
80108ddf:	89 45 b8             	mov    %eax,-0x48(%ebp)
  *rxdctl = 0;
80108de2:	8b 45 b8             	mov    -0x48(%ebp),%eax
80108de5:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  uint *rctl = (uint *)(base_addr + 0x100);
80108deb:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108df0:	05 00 01 00 00       	add    $0x100,%eax
80108df5:	89 45 b4             	mov    %eax,-0x4c(%ebp)
  *rctl = (I8254_RCTL_UPE | I8254_RCTL_MPE | I8254_RCTL_BAM | I8254_RCTL_BSIZE | I8254_RCTL_SECRC);
80108df8:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108dfb:	c7 00 18 80 00 04    	movl   $0x4008018,(%eax)

  uint recv_desc_addr = (uint)kalloc();
80108e01:	e8 84 9e ff ff       	call   80102c8a <kalloc>
80108e06:	89 45 b0             	mov    %eax,-0x50(%ebp)
  uint *rdbal = (uint *)(base_addr + 0x2800);
80108e09:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e0e:	05 00 28 00 00       	add    $0x2800,%eax
80108e13:	89 45 ac             	mov    %eax,-0x54(%ebp)
  uint *rdbah = (uint *)(base_addr + 0x2804);
80108e16:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e1b:	05 04 28 00 00       	add    $0x2804,%eax
80108e20:	89 45 a8             	mov    %eax,-0x58(%ebp)
  uint *rdlen = (uint *)(base_addr + 0x2808);
80108e23:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e28:	05 08 28 00 00       	add    $0x2808,%eax
80108e2d:	89 45 a4             	mov    %eax,-0x5c(%ebp)
  uint *rdh = (uint *)(base_addr + 0x2810);
80108e30:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e35:	05 10 28 00 00       	add    $0x2810,%eax
80108e3a:	89 45 a0             	mov    %eax,-0x60(%ebp)
  uint *rdt = (uint *)(base_addr + 0x2818);
80108e3d:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e42:	05 18 28 00 00       	add    $0x2818,%eax
80108e47:	89 45 9c             	mov    %eax,-0x64(%ebp)

  *rdbal = V2P(recv_desc_addr);
80108e4a:	8b 45 b0             	mov    -0x50(%ebp),%eax
80108e4d:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80108e53:	8b 45 ac             	mov    -0x54(%ebp),%eax
80108e56:	89 10                	mov    %edx,(%eax)
  *rdbah = 0;
80108e58:	8b 45 a8             	mov    -0x58(%ebp),%eax
80108e5b:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *rdlen = sizeof(struct i8254_recv_desc)*I8254_RECV_DESC_NUM;
80108e61:	8b 45 a4             	mov    -0x5c(%ebp),%eax
80108e64:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  *rdh = 0;
80108e6a:	8b 45 a0             	mov    -0x60(%ebp),%eax
80108e6d:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *rdt = I8254_RECV_DESC_NUM;
80108e73:	8b 45 9c             	mov    -0x64(%ebp),%eax
80108e76:	c7 00 00 01 00 00    	movl   $0x100,(%eax)

  struct i8254_recv_desc *recv_desc = (struct i8254_recv_desc *)recv_desc_addr;
80108e7c:	8b 45 b0             	mov    -0x50(%ebp),%eax
80108e7f:	89 45 98             	mov    %eax,-0x68(%ebp)
  for(int i=0;i<I8254_RECV_DESC_NUM;i++){
80108e82:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
80108e89:	eb 73                	jmp    80108efe <i8254_init_recv+0x287>
    recv_desc[i].padding = 0;
80108e8b:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108e8e:	c1 e0 04             	shl    $0x4,%eax
80108e91:	89 c2                	mov    %eax,%edx
80108e93:	8b 45 98             	mov    -0x68(%ebp),%eax
80108e96:	01 d0                	add    %edx,%eax
80108e98:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
    recv_desc[i].len = 0;
80108e9f:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108ea2:	c1 e0 04             	shl    $0x4,%eax
80108ea5:	89 c2                	mov    %eax,%edx
80108ea7:	8b 45 98             	mov    -0x68(%ebp),%eax
80108eaa:	01 d0                	add    %edx,%eax
80108eac:	66 c7 40 08 00 00    	movw   $0x0,0x8(%eax)
    recv_desc[i].chk_sum = 0;
80108eb2:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108eb5:	c1 e0 04             	shl    $0x4,%eax
80108eb8:	89 c2                	mov    %eax,%edx
80108eba:	8b 45 98             	mov    -0x68(%ebp),%eax
80108ebd:	01 d0                	add    %edx,%eax
80108ebf:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
    recv_desc[i].status = 0;
80108ec5:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108ec8:	c1 e0 04             	shl    $0x4,%eax
80108ecb:	89 c2                	mov    %eax,%edx
80108ecd:	8b 45 98             	mov    -0x68(%ebp),%eax
80108ed0:	01 d0                	add    %edx,%eax
80108ed2:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    recv_desc[i].errors = 0;
80108ed6:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108ed9:	c1 e0 04             	shl    $0x4,%eax
80108edc:	89 c2                	mov    %eax,%edx
80108ede:	8b 45 98             	mov    -0x68(%ebp),%eax
80108ee1:	01 d0                	add    %edx,%eax
80108ee3:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    recv_desc[i].special = 0;
80108ee7:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108eea:	c1 e0 04             	shl    $0x4,%eax
80108eed:	89 c2                	mov    %eax,%edx
80108eef:	8b 45 98             	mov    -0x68(%ebp),%eax
80108ef2:	01 d0                	add    %edx,%eax
80108ef4:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
  for(int i=0;i<I8254_RECV_DESC_NUM;i++){
80108efa:	83 45 e0 01          	addl   $0x1,-0x20(%ebp)
80108efe:	81 7d e0 ff 00 00 00 	cmpl   $0xff,-0x20(%ebp)
80108f05:	7e 84                	jle    80108e8b <i8254_init_recv+0x214>
  }

  for(int i=0;i<(I8254_RECV_DESC_NUM)/2;i++){
80108f07:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
80108f0e:	eb 57                	jmp    80108f67 <i8254_init_recv+0x2f0>
    uint buf_addr = (uint)kalloc();
80108f10:	e8 75 9d ff ff       	call   80102c8a <kalloc>
80108f15:	89 45 94             	mov    %eax,-0x6c(%ebp)
    if(buf_addr == 0){
80108f18:	83 7d 94 00          	cmpl   $0x0,-0x6c(%ebp)
80108f1c:	75 12                	jne    80108f30 <i8254_init_recv+0x2b9>
      cprintf("failed to allocate buffer area\n");
80108f1e:	83 ec 0c             	sub    $0xc,%esp
80108f21:	68 78 c5 10 80       	push   $0x8010c578
80108f26:	e8 c9 74 ff ff       	call   801003f4 <cprintf>
80108f2b:	83 c4 10             	add    $0x10,%esp
      break;
80108f2e:	eb 3d                	jmp    80108f6d <i8254_init_recv+0x2f6>
    }
    recv_desc[i].buf_addr = V2P(buf_addr);
80108f30:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108f33:	c1 e0 04             	shl    $0x4,%eax
80108f36:	89 c2                	mov    %eax,%edx
80108f38:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f3b:	01 d0                	add    %edx,%eax
80108f3d:	8b 55 94             	mov    -0x6c(%ebp),%edx
80108f40:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80108f46:	89 10                	mov    %edx,(%eax)
    recv_desc[i+1].buf_addr = V2P(buf_addr + 0x800);
80108f48:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108f4b:	83 c0 01             	add    $0x1,%eax
80108f4e:	c1 e0 04             	shl    $0x4,%eax
80108f51:	89 c2                	mov    %eax,%edx
80108f53:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f56:	01 d0                	add    %edx,%eax
80108f58:	8b 55 94             	mov    -0x6c(%ebp),%edx
80108f5b:	81 ea 00 f8 ff 7f    	sub    $0x7ffff800,%edx
80108f61:	89 10                	mov    %edx,(%eax)
  for(int i=0;i<(I8254_RECV_DESC_NUM)/2;i++){
80108f63:	83 45 dc 01          	addl   $0x1,-0x24(%ebp)
80108f67:	83 7d dc 7f          	cmpl   $0x7f,-0x24(%ebp)
80108f6b:	7e a3                	jle    80108f10 <i8254_init_recv+0x299>
  }

  *rctl |= I8254_RCTL_EN;
80108f6d:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108f70:	8b 00                	mov    (%eax),%eax
80108f72:	83 c8 02             	or     $0x2,%eax
80108f75:	89 c2                	mov    %eax,%edx
80108f77:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108f7a:	89 10                	mov    %edx,(%eax)
  cprintf("E1000 Recieve Initialize Done\n");
80108f7c:	83 ec 0c             	sub    $0xc,%esp
80108f7f:	68 98 c5 10 80       	push   $0x8010c598
80108f84:	e8 6b 74 ff ff       	call   801003f4 <cprintf>
80108f89:	83 c4 10             	add    $0x10,%esp
}
80108f8c:	90                   	nop
80108f8d:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108f90:	5b                   	pop    %ebx
80108f91:	5e                   	pop    %esi
80108f92:	5f                   	pop    %edi
80108f93:	5d                   	pop    %ebp
80108f94:	c3                   	ret

80108f95 <i8254_init_send>:

void i8254_init_send(){
80108f95:	55                   	push   %ebp
80108f96:	89 e5                	mov    %esp,%ebp
80108f98:	83 ec 48             	sub    $0x48,%esp
  uint *txdctl = (uint *)(base_addr + 0x3828);
80108f9b:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108fa0:	05 28 38 00 00       	add    $0x3828,%eax
80108fa5:	89 45 ec             	mov    %eax,-0x14(%ebp)
  *txdctl = (I8254_TXDCTL_WTHRESH | I8254_TXDCTL_GRAN_DESC);
80108fa8:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108fab:	c7 00 00 00 01 01    	movl   $0x1010000,(%eax)

  uint tx_desc_addr = (uint)kalloc();
80108fb1:	e8 d4 9c ff ff       	call   80102c8a <kalloc>
80108fb6:	89 45 e8             	mov    %eax,-0x18(%ebp)
  uint *tdbal = (uint *)(base_addr + 0x3800);
80108fb9:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108fbe:	05 00 38 00 00       	add    $0x3800,%eax
80108fc3:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  uint *tdbah = (uint *)(base_addr + 0x3804);
80108fc6:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108fcb:	05 04 38 00 00       	add    $0x3804,%eax
80108fd0:	89 45 e0             	mov    %eax,-0x20(%ebp)
  uint *tdlen = (uint *)(base_addr + 0x3808);
80108fd3:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108fd8:	05 08 38 00 00       	add    $0x3808,%eax
80108fdd:	89 45 dc             	mov    %eax,-0x24(%ebp)

  *tdbal = V2P(tx_desc_addr);
80108fe0:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108fe3:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80108fe9:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108fec:	89 10                	mov    %edx,(%eax)
  *tdbah = 0;
80108fee:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108ff1:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *tdlen = sizeof(struct i8254_send_desc)*I8254_SEND_DESC_NUM;
80108ff7:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108ffa:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  uint *tdh = (uint *)(base_addr + 0x3810);
80109000:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109005:	05 10 38 00 00       	add    $0x3810,%eax
8010900a:	89 45 d8             	mov    %eax,-0x28(%ebp)
  uint *tdt = (uint *)(base_addr + 0x3818);
8010900d:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109012:	05 18 38 00 00       	add    $0x3818,%eax
80109017:	89 45 d4             	mov    %eax,-0x2c(%ebp)
  
  *tdh = 0;
8010901a:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010901d:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *tdt = 0;
80109023:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80109026:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  struct i8254_send_desc *send_desc = (struct i8254_send_desc *)tx_desc_addr;
8010902c:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010902f:	89 45 d0             	mov    %eax,-0x30(%ebp)
  for(int i=0;i<I8254_SEND_DESC_NUM;i++){
80109032:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80109039:	e9 82 00 00 00       	jmp    801090c0 <i8254_init_send+0x12b>
    send_desc[i].padding = 0;
8010903e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109041:	c1 e0 04             	shl    $0x4,%eax
80109044:	89 c2                	mov    %eax,%edx
80109046:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109049:	01 d0                	add    %edx,%eax
8010904b:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
    send_desc[i].len = 0;
80109052:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109055:	c1 e0 04             	shl    $0x4,%eax
80109058:	89 c2                	mov    %eax,%edx
8010905a:	8b 45 d0             	mov    -0x30(%ebp),%eax
8010905d:	01 d0                	add    %edx,%eax
8010905f:	66 c7 40 08 00 00    	movw   $0x0,0x8(%eax)
    send_desc[i].cso = 0;
80109065:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109068:	c1 e0 04             	shl    $0x4,%eax
8010906b:	89 c2                	mov    %eax,%edx
8010906d:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109070:	01 d0                	add    %edx,%eax
80109072:	c6 40 0a 00          	movb   $0x0,0xa(%eax)
    send_desc[i].cmd = 0;
80109076:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109079:	c1 e0 04             	shl    $0x4,%eax
8010907c:	89 c2                	mov    %eax,%edx
8010907e:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109081:	01 d0                	add    %edx,%eax
80109083:	c6 40 0b 00          	movb   $0x0,0xb(%eax)
    send_desc[i].sta = 0;
80109087:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010908a:	c1 e0 04             	shl    $0x4,%eax
8010908d:	89 c2                	mov    %eax,%edx
8010908f:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109092:	01 d0                	add    %edx,%eax
80109094:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    send_desc[i].css = 0;
80109098:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010909b:	c1 e0 04             	shl    $0x4,%eax
8010909e:	89 c2                	mov    %eax,%edx
801090a0:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090a3:	01 d0                	add    %edx,%eax
801090a5:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    send_desc[i].special = 0;
801090a9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090ac:	c1 e0 04             	shl    $0x4,%eax
801090af:	89 c2                	mov    %eax,%edx
801090b1:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090b4:	01 d0                	add    %edx,%eax
801090b6:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
  for(int i=0;i<I8254_SEND_DESC_NUM;i++){
801090bc:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801090c0:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
801090c7:	0f 8e 71 ff ff ff    	jle    8010903e <i8254_init_send+0xa9>
  }

  for(int i=0;i<(I8254_SEND_DESC_NUM)/2;i++){
801090cd:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801090d4:	eb 57                	jmp    8010912d <i8254_init_send+0x198>
    uint buf_addr = (uint)kalloc();
801090d6:	e8 af 9b ff ff       	call   80102c8a <kalloc>
801090db:	89 45 cc             	mov    %eax,-0x34(%ebp)
    if(buf_addr == 0){
801090de:	83 7d cc 00          	cmpl   $0x0,-0x34(%ebp)
801090e2:	75 12                	jne    801090f6 <i8254_init_send+0x161>
      cprintf("failed to allocate buffer area\n");
801090e4:	83 ec 0c             	sub    $0xc,%esp
801090e7:	68 78 c5 10 80       	push   $0x8010c578
801090ec:	e8 03 73 ff ff       	call   801003f4 <cprintf>
801090f1:	83 c4 10             	add    $0x10,%esp
      break;
801090f4:	eb 3d                	jmp    80109133 <i8254_init_send+0x19e>
    }
    send_desc[i].buf_addr = V2P(buf_addr);
801090f6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801090f9:	c1 e0 04             	shl    $0x4,%eax
801090fc:	89 c2                	mov    %eax,%edx
801090fe:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109101:	01 d0                	add    %edx,%eax
80109103:	8b 55 cc             	mov    -0x34(%ebp),%edx
80109106:	81 c2 00 00 00 80    	add    $0x80000000,%edx
8010910c:	89 10                	mov    %edx,(%eax)
    send_desc[i+1].buf_addr = V2P(buf_addr + 0x800);
8010910e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109111:	83 c0 01             	add    $0x1,%eax
80109114:	c1 e0 04             	shl    $0x4,%eax
80109117:	89 c2                	mov    %eax,%edx
80109119:	8b 45 d0             	mov    -0x30(%ebp),%eax
8010911c:	01 d0                	add    %edx,%eax
8010911e:	8b 55 cc             	mov    -0x34(%ebp),%edx
80109121:	81 ea 00 f8 ff 7f    	sub    $0x7ffff800,%edx
80109127:	89 10                	mov    %edx,(%eax)
  for(int i=0;i<(I8254_SEND_DESC_NUM)/2;i++){
80109129:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
8010912d:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
80109131:	7e a3                	jle    801090d6 <i8254_init_send+0x141>
  }

  uint *tctl = (uint *)(base_addr + 0x400);
80109133:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109138:	05 00 04 00 00       	add    $0x400,%eax
8010913d:	89 45 c8             	mov    %eax,-0x38(%ebp)
  *tctl = (I8254_TCTL_EN | I8254_TCTL_PSP | I8254_TCTL_COLD | I8254_TCTL_CT);
80109140:	8b 45 c8             	mov    -0x38(%ebp),%eax
80109143:	c7 00 fa 00 04 00    	movl   $0x400fa,(%eax)

  uint *tipg = (uint *)(base_addr + 0x410);
80109149:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010914e:	05 10 04 00 00       	add    $0x410,%eax
80109153:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  *tipg = (10 | (10<<10) | (10<<20));
80109156:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80109159:	c7 00 0a 28 a0 00    	movl   $0xa0280a,(%eax)
  cprintf("E1000 Transmit Initialize Done\n");
8010915f:	83 ec 0c             	sub    $0xc,%esp
80109162:	68 b8 c5 10 80       	push   $0x8010c5b8
80109167:	e8 88 72 ff ff       	call   801003f4 <cprintf>
8010916c:	83 c4 10             	add    $0x10,%esp

}
8010916f:	90                   	nop
80109170:	c9                   	leave
80109171:	c3                   	ret

80109172 <i8254_read_eeprom>:
uint i8254_read_eeprom(uint addr){
80109172:	55                   	push   %ebp
80109173:	89 e5                	mov    %esp,%ebp
80109175:	83 ec 18             	sub    $0x18,%esp
  uint *eerd = (uint *)(base_addr + 0x14);
80109178:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010917d:	83 c0 14             	add    $0x14,%eax
80109180:	89 45 f4             	mov    %eax,-0xc(%ebp)
  *eerd = (((addr & 0xFF) << 8) | 1);
80109183:	8b 45 08             	mov    0x8(%ebp),%eax
80109186:	c1 e0 08             	shl    $0x8,%eax
80109189:	0f b7 c0             	movzwl %ax,%eax
8010918c:	83 c8 01             	or     $0x1,%eax
8010918f:	89 c2                	mov    %eax,%edx
80109191:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109194:	89 10                	mov    %edx,(%eax)
  while(1){
    cprintf("");
80109196:	83 ec 0c             	sub    $0xc,%esp
80109199:	68 d8 c5 10 80       	push   $0x8010c5d8
8010919e:	e8 51 72 ff ff       	call   801003f4 <cprintf>
801091a3:	83 c4 10             	add    $0x10,%esp
    volatile uint data = *eerd;
801091a6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801091a9:	8b 00                	mov    (%eax),%eax
801091ab:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if((data & (1<<4)) != 0){
801091ae:	8b 45 f0             	mov    -0x10(%ebp),%eax
801091b1:	83 e0 10             	and    $0x10,%eax
801091b4:	85 c0                	test   %eax,%eax
801091b6:	75 02                	jne    801091ba <i8254_read_eeprom+0x48>
  while(1){
801091b8:	eb dc                	jmp    80109196 <i8254_read_eeprom+0x24>
      break;
801091ba:	90                   	nop
    }
  }

  return (*eerd >> 16) & 0xFFFF;
801091bb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801091be:	8b 00                	mov    (%eax),%eax
801091c0:	c1 e8 10             	shr    $0x10,%eax
}
801091c3:	c9                   	leave
801091c4:	c3                   	ret

801091c5 <i8254_recv>:
void i8254_recv(){
801091c5:	55                   	push   %ebp
801091c6:	89 e5                	mov    %esp,%ebp
801091c8:	83 ec 28             	sub    $0x28,%esp
  uint *rdh = (uint *)(base_addr + 0x2810);
801091cb:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801091d0:	05 10 28 00 00       	add    $0x2810,%eax
801091d5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint *rdt = (uint *)(base_addr + 0x2818);
801091d8:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801091dd:	05 18 28 00 00       	add    $0x2818,%eax
801091e2:	89 45 f0             	mov    %eax,-0x10(%ebp)
//  uint *torl = (uint *)(base_addr + 0x40C0);
//  uint *tpr = (uint *)(base_addr + 0x40D0);
//  uint *icr = (uint *)(base_addr + 0xC0);
  uint *rdbal = (uint *)(base_addr + 0x2800);
801091e5:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801091ea:	05 00 28 00 00       	add    $0x2800,%eax
801091ef:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct i8254_recv_desc *recv_desc = (struct i8254_recv_desc *)(P2V(*rdbal));
801091f2:	8b 45 ec             	mov    -0x14(%ebp),%eax
801091f5:	8b 00                	mov    (%eax),%eax
801091f7:	05 00 00 00 80       	add    $0x80000000,%eax
801091fc:	89 45 e8             	mov    %eax,-0x18(%ebp)
  while(1){
    int rx_available = (I8254_RECV_DESC_NUM - *rdt + *rdh)%I8254_RECV_DESC_NUM;
801091ff:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109202:	8b 10                	mov    (%eax),%edx
80109204:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109207:	8b 00                	mov    (%eax),%eax
80109209:	29 c2                	sub    %eax,%edx
8010920b:	89 d0                	mov    %edx,%eax
8010920d:	25 ff 00 00 00       	and    $0xff,%eax
80109212:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(rx_available > 0){
80109215:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80109219:	7e 37                	jle    80109252 <i8254_recv+0x8d>
      uint buffer_addr = P2V_WO(recv_desc[*rdt].buf_addr);
8010921b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010921e:	8b 00                	mov    (%eax),%eax
80109220:	c1 e0 04             	shl    $0x4,%eax
80109223:	89 c2                	mov    %eax,%edx
80109225:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109228:	01 d0                	add    %edx,%eax
8010922a:	8b 00                	mov    (%eax),%eax
8010922c:	05 00 00 00 80       	add    $0x80000000,%eax
80109231:	89 45 e0             	mov    %eax,-0x20(%ebp)
      *rdt = (*rdt + 1)%I8254_RECV_DESC_NUM;
80109234:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109237:	8b 00                	mov    (%eax),%eax
80109239:	83 c0 01             	add    $0x1,%eax
8010923c:	0f b6 d0             	movzbl %al,%edx
8010923f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109242:	89 10                	mov    %edx,(%eax)
      eth_proc(buffer_addr);
80109244:	83 ec 0c             	sub    $0xc,%esp
80109247:	ff 75 e0             	push   -0x20(%ebp)
8010924a:	e8 13 09 00 00       	call   80109b62 <eth_proc>
8010924f:	83 c4 10             	add    $0x10,%esp
    }
    if(*rdt == *rdh) {
80109252:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109255:	8b 10                	mov    (%eax),%edx
80109257:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010925a:	8b 00                	mov    (%eax),%eax
8010925c:	39 c2                	cmp    %eax,%edx
8010925e:	75 9f                	jne    801091ff <i8254_recv+0x3a>
      (*rdt)--;
80109260:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109263:	8b 00                	mov    (%eax),%eax
80109265:	8d 50 ff             	lea    -0x1(%eax),%edx
80109268:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010926b:	89 10                	mov    %edx,(%eax)
  while(1){
8010926d:	eb 90                	jmp    801091ff <i8254_recv+0x3a>

8010926f <i8254_send>:
    }
  }
}

int i8254_send(const uint pkt_addr,uint len){
8010926f:	55                   	push   %ebp
80109270:	89 e5                	mov    %esp,%ebp
80109272:	83 ec 28             	sub    $0x28,%esp
  uint *tdh = (uint *)(base_addr + 0x3810);
80109275:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010927a:	05 10 38 00 00       	add    $0x3810,%eax
8010927f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint *tdt = (uint *)(base_addr + 0x3818);
80109282:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109287:	05 18 38 00 00       	add    $0x3818,%eax
8010928c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  uint *tdbal = (uint *)(base_addr + 0x3800);
8010928f:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109294:	05 00 38 00 00       	add    $0x3800,%eax
80109299:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct i8254_send_desc *txdesc = (struct i8254_send_desc *)P2V_WO(*tdbal);
8010929c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010929f:	8b 00                	mov    (%eax),%eax
801092a1:	05 00 00 00 80       	add    $0x80000000,%eax
801092a6:	89 45 e8             	mov    %eax,-0x18(%ebp)
  int tx_available = I8254_SEND_DESC_NUM - ((I8254_SEND_DESC_NUM - *tdh + *tdt) % I8254_SEND_DESC_NUM);
801092a9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801092ac:	8b 10                	mov    (%eax),%edx
801092ae:	8b 45 f4             	mov    -0xc(%ebp),%eax
801092b1:	8b 00                	mov    (%eax),%eax
801092b3:	29 c2                	sub    %eax,%edx
801092b5:	0f b6 c2             	movzbl %dl,%eax
801092b8:	ba 00 01 00 00       	mov    $0x100,%edx
801092bd:	29 c2                	sub    %eax,%edx
801092bf:	89 55 e4             	mov    %edx,-0x1c(%ebp)
  uint index = *tdt%I8254_SEND_DESC_NUM;
801092c2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801092c5:	8b 00                	mov    (%eax),%eax
801092c7:	25 ff 00 00 00       	and    $0xff,%eax
801092cc:	89 45 e0             	mov    %eax,-0x20(%ebp)
  if(tx_available > 0) {
801092cf:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
801092d3:	0f 8e a8 00 00 00    	jle    80109381 <i8254_send+0x112>
    memmove(P2V_WO((void *)txdesc[index].buf_addr),(void *)pkt_addr,len);
801092d9:	8b 45 08             	mov    0x8(%ebp),%eax
801092dc:	8b 55 e0             	mov    -0x20(%ebp),%edx
801092df:	89 d1                	mov    %edx,%ecx
801092e1:	c1 e1 04             	shl    $0x4,%ecx
801092e4:	8b 55 e8             	mov    -0x18(%ebp),%edx
801092e7:	01 ca                	add    %ecx,%edx
801092e9:	8b 12                	mov    (%edx),%edx
801092eb:	81 c2 00 00 00 80    	add    $0x80000000,%edx
801092f1:	83 ec 04             	sub    $0x4,%esp
801092f4:	ff 75 0c             	push   0xc(%ebp)
801092f7:	50                   	push   %eax
801092f8:	52                   	push   %edx
801092f9:	e8 86 be ff ff       	call   80105184 <memmove>
801092fe:	83 c4 10             	add    $0x10,%esp
    txdesc[index].len = len;
80109301:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109304:	c1 e0 04             	shl    $0x4,%eax
80109307:	89 c2                	mov    %eax,%edx
80109309:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010930c:	01 d0                	add    %edx,%eax
8010930e:	8b 55 0c             	mov    0xc(%ebp),%edx
80109311:	66 89 50 08          	mov    %dx,0x8(%eax)
    txdesc[index].sta = 0;
80109315:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109318:	c1 e0 04             	shl    $0x4,%eax
8010931b:	89 c2                	mov    %eax,%edx
8010931d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109320:	01 d0                	add    %edx,%eax
80109322:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    txdesc[index].css = 0;
80109326:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109329:	c1 e0 04             	shl    $0x4,%eax
8010932c:	89 c2                	mov    %eax,%edx
8010932e:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109331:	01 d0                	add    %edx,%eax
80109333:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    txdesc[index].cmd = 0xb;
80109337:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010933a:	c1 e0 04             	shl    $0x4,%eax
8010933d:	89 c2                	mov    %eax,%edx
8010933f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109342:	01 d0                	add    %edx,%eax
80109344:	c6 40 0b 0b          	movb   $0xb,0xb(%eax)
    txdesc[index].special = 0;
80109348:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010934b:	c1 e0 04             	shl    $0x4,%eax
8010934e:	89 c2                	mov    %eax,%edx
80109350:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109353:	01 d0                	add    %edx,%eax
80109355:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
    txdesc[index].cso = 0;
8010935b:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010935e:	c1 e0 04             	shl    $0x4,%eax
80109361:	89 c2                	mov    %eax,%edx
80109363:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109366:	01 d0                	add    %edx,%eax
80109368:	c6 40 0a 00          	movb   $0x0,0xa(%eax)
    *tdt = (*tdt + 1)%I8254_SEND_DESC_NUM;
8010936c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010936f:	8b 00                	mov    (%eax),%eax
80109371:	83 c0 01             	add    $0x1,%eax
80109374:	0f b6 d0             	movzbl %al,%edx
80109377:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010937a:	89 10                	mov    %edx,(%eax)
    return len;
8010937c:	8b 45 0c             	mov    0xc(%ebp),%eax
8010937f:	eb 05                	jmp    80109386 <i8254_send+0x117>
  }else{
    return -1;
80109381:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
  return 0;
}
80109386:	c9                   	leave
80109387:	c3                   	ret

80109388 <i8254_intr>:

void i8254_intr(){
80109388:	55                   	push   %ebp
80109389:	89 e5                	mov    %esp,%ebp
  *intr_addr = 0xEEEEEE;
8010938b:	a1 c8 9f 11 80       	mov    0x80119fc8,%eax
80109390:	c7 00 ee ee ee 00    	movl   $0xeeeeee,(%eax)
}
80109396:	90                   	nop
80109397:	5d                   	pop    %ebp
80109398:	c3                   	ret

80109399 <arp_proc>:
extern uchar mac_addr[6];
extern uchar my_ip[4];

struct arp_entry arp_table[ARP_TABLE_MAX] = {0};

int arp_proc(uint buffer_addr){
80109399:	55                   	push   %ebp
8010939a:	89 e5                	mov    %esp,%ebp
8010939c:	83 ec 18             	sub    $0x18,%esp
  struct arp_pkt *arp_p = (struct arp_pkt *)(buffer_addr);
8010939f:	8b 45 08             	mov    0x8(%ebp),%eax
801093a2:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(arp_p->hrd_type != ARP_HARDWARE_TYPE) return -1;
801093a5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801093a8:	0f b7 00             	movzwl (%eax),%eax
801093ab:	66 3d 00 01          	cmp    $0x100,%ax
801093af:	74 0a                	je     801093bb <arp_proc+0x22>
801093b1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801093b6:	e9 4f 01 00 00       	jmp    8010950a <arp_proc+0x171>
  if(arp_p->pro_type != ARP_PROTOCOL_TYPE) return -1;
801093bb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801093be:	0f b7 40 02          	movzwl 0x2(%eax),%eax
801093c2:	66 83 f8 08          	cmp    $0x8,%ax
801093c6:	74 0a                	je     801093d2 <arp_proc+0x39>
801093c8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801093cd:	e9 38 01 00 00       	jmp    8010950a <arp_proc+0x171>
  if(arp_p->hrd_len != 6) return -1;
801093d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801093d5:	0f b6 40 04          	movzbl 0x4(%eax),%eax
801093d9:	3c 06                	cmp    $0x6,%al
801093db:	74 0a                	je     801093e7 <arp_proc+0x4e>
801093dd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801093e2:	e9 23 01 00 00       	jmp    8010950a <arp_proc+0x171>
  if(arp_p->pro_len != 4) return -1;
801093e7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801093ea:	0f b6 40 05          	movzbl 0x5(%eax),%eax
801093ee:	3c 04                	cmp    $0x4,%al
801093f0:	74 0a                	je     801093fc <arp_proc+0x63>
801093f2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801093f7:	e9 0e 01 00 00       	jmp    8010950a <arp_proc+0x171>
  if(memcmp(my_ip,arp_p->dst_ip,4) != 0 && memcmp(my_ip,arp_p->src_ip,4) != 0) return -1;
801093fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801093ff:	83 c0 18             	add    $0x18,%eax
80109402:	83 ec 04             	sub    $0x4,%esp
80109405:	6a 04                	push   $0x4
80109407:	50                   	push   %eax
80109408:	68 04 f5 10 80       	push   $0x8010f504
8010940d:	e8 1a bd ff ff       	call   8010512c <memcmp>
80109412:	83 c4 10             	add    $0x10,%esp
80109415:	85 c0                	test   %eax,%eax
80109417:	74 27                	je     80109440 <arp_proc+0xa7>
80109419:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010941c:	83 c0 0e             	add    $0xe,%eax
8010941f:	83 ec 04             	sub    $0x4,%esp
80109422:	6a 04                	push   $0x4
80109424:	50                   	push   %eax
80109425:	68 04 f5 10 80       	push   $0x8010f504
8010942a:	e8 fd bc ff ff       	call   8010512c <memcmp>
8010942f:	83 c4 10             	add    $0x10,%esp
80109432:	85 c0                	test   %eax,%eax
80109434:	74 0a                	je     80109440 <arp_proc+0xa7>
80109436:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010943b:	e9 ca 00 00 00       	jmp    8010950a <arp_proc+0x171>
  if(arp_p->op == ARP_OPS_REQUEST && memcmp(my_ip,arp_p->dst_ip,4) == 0){
80109440:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109443:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109447:	66 3d 00 01          	cmp    $0x100,%ax
8010944b:	75 69                	jne    801094b6 <arp_proc+0x11d>
8010944d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109450:	83 c0 18             	add    $0x18,%eax
80109453:	83 ec 04             	sub    $0x4,%esp
80109456:	6a 04                	push   $0x4
80109458:	50                   	push   %eax
80109459:	68 04 f5 10 80       	push   $0x8010f504
8010945e:	e8 c9 bc ff ff       	call   8010512c <memcmp>
80109463:	83 c4 10             	add    $0x10,%esp
80109466:	85 c0                	test   %eax,%eax
80109468:	75 4c                	jne    801094b6 <arp_proc+0x11d>
    uint send = (uint)kalloc();
8010946a:	e8 1b 98 ff ff       	call   80102c8a <kalloc>
8010946f:	89 45 f0             	mov    %eax,-0x10(%ebp)
    uint send_size=0;
80109472:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
    arp_reply_pkt_create(arp_p,send,&send_size);
80109479:	83 ec 04             	sub    $0x4,%esp
8010947c:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010947f:	50                   	push   %eax
80109480:	ff 75 f0             	push   -0x10(%ebp)
80109483:	ff 75 f4             	push   -0xc(%ebp)
80109486:	e8 1f 04 00 00       	call   801098aa <arp_reply_pkt_create>
8010948b:	83 c4 10             	add    $0x10,%esp
    i8254_send(send,send_size);
8010948e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109491:	83 ec 08             	sub    $0x8,%esp
80109494:	50                   	push   %eax
80109495:	ff 75 f0             	push   -0x10(%ebp)
80109498:	e8 d2 fd ff ff       	call   8010926f <i8254_send>
8010949d:	83 c4 10             	add    $0x10,%esp
    kfree((char *)send);
801094a0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801094a3:	83 ec 0c             	sub    $0xc,%esp
801094a6:	50                   	push   %eax
801094a7:	e8 44 97 ff ff       	call   80102bf0 <kfree>
801094ac:	83 c4 10             	add    $0x10,%esp
    return ARP_CREATED_REPLY;
801094af:	b8 02 00 00 00       	mov    $0x2,%eax
801094b4:	eb 54                	jmp    8010950a <arp_proc+0x171>
  }else if(arp_p->op == ARP_OPS_REPLY && memcmp(my_ip,arp_p->dst_ip,4) == 0){
801094b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801094b9:	0f b7 40 06          	movzwl 0x6(%eax),%eax
801094bd:	66 3d 00 02          	cmp    $0x200,%ax
801094c1:	75 42                	jne    80109505 <arp_proc+0x16c>
801094c3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801094c6:	83 c0 18             	add    $0x18,%eax
801094c9:	83 ec 04             	sub    $0x4,%esp
801094cc:	6a 04                	push   $0x4
801094ce:	50                   	push   %eax
801094cf:	68 04 f5 10 80       	push   $0x8010f504
801094d4:	e8 53 bc ff ff       	call   8010512c <memcmp>
801094d9:	83 c4 10             	add    $0x10,%esp
801094dc:	85 c0                	test   %eax,%eax
801094de:	75 25                	jne    80109505 <arp_proc+0x16c>
    cprintf("ARP TABLE UPDATED\n");
801094e0:	83 ec 0c             	sub    $0xc,%esp
801094e3:	68 dc c5 10 80       	push   $0x8010c5dc
801094e8:	e8 07 6f ff ff       	call   801003f4 <cprintf>
801094ed:	83 c4 10             	add    $0x10,%esp
    arp_table_update(arp_p);
801094f0:	83 ec 0c             	sub    $0xc,%esp
801094f3:	ff 75 f4             	push   -0xc(%ebp)
801094f6:	e8 af 01 00 00       	call   801096aa <arp_table_update>
801094fb:	83 c4 10             	add    $0x10,%esp
    return ARP_UPDATED_TABLE;
801094fe:	b8 01 00 00 00       	mov    $0x1,%eax
80109503:	eb 05                	jmp    8010950a <arp_proc+0x171>
  }else{
    return -1;
80109505:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
}
8010950a:	c9                   	leave
8010950b:	c3                   	ret

8010950c <arp_scan>:

void arp_scan(){
8010950c:	55                   	push   %ebp
8010950d:	89 e5                	mov    %esp,%ebp
8010950f:	83 ec 18             	sub    $0x18,%esp
  uint send_size;
  for(int i=0;i<256;i++){
80109512:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80109519:	eb 6f                	jmp    8010958a <arp_scan+0x7e>
    uint send = (uint)kalloc();
8010951b:	e8 6a 97 ff ff       	call   80102c8a <kalloc>
80109520:	89 45 ec             	mov    %eax,-0x14(%ebp)
    arp_broadcast(send,&send_size,i);
80109523:	83 ec 04             	sub    $0x4,%esp
80109526:	ff 75 f4             	push   -0xc(%ebp)
80109529:	8d 45 e8             	lea    -0x18(%ebp),%eax
8010952c:	50                   	push   %eax
8010952d:	ff 75 ec             	push   -0x14(%ebp)
80109530:	e8 62 00 00 00       	call   80109597 <arp_broadcast>
80109535:	83 c4 10             	add    $0x10,%esp
    uint res = i8254_send(send,send_size);
80109538:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010953b:	83 ec 08             	sub    $0x8,%esp
8010953e:	50                   	push   %eax
8010953f:	ff 75 ec             	push   -0x14(%ebp)
80109542:	e8 28 fd ff ff       	call   8010926f <i8254_send>
80109547:	83 c4 10             	add    $0x10,%esp
8010954a:	89 45 f0             	mov    %eax,-0x10(%ebp)
    while(res == -1){
8010954d:	eb 22                	jmp    80109571 <arp_scan+0x65>
      microdelay(1);
8010954f:	83 ec 0c             	sub    $0xc,%esp
80109552:	6a 01                	push   $0x1
80109554:	e8 c2 9a ff ff       	call   8010301b <microdelay>
80109559:	83 c4 10             	add    $0x10,%esp
      res = i8254_send(send,send_size);
8010955c:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010955f:	83 ec 08             	sub    $0x8,%esp
80109562:	50                   	push   %eax
80109563:	ff 75 ec             	push   -0x14(%ebp)
80109566:	e8 04 fd ff ff       	call   8010926f <i8254_send>
8010956b:	83 c4 10             	add    $0x10,%esp
8010956e:	89 45 f0             	mov    %eax,-0x10(%ebp)
    while(res == -1){
80109571:	83 7d f0 ff          	cmpl   $0xffffffff,-0x10(%ebp)
80109575:	74 d8                	je     8010954f <arp_scan+0x43>
    }
    kfree((char *)send);
80109577:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010957a:	83 ec 0c             	sub    $0xc,%esp
8010957d:	50                   	push   %eax
8010957e:	e8 6d 96 ff ff       	call   80102bf0 <kfree>
80109583:	83 c4 10             	add    $0x10,%esp
  for(int i=0;i<256;i++){
80109586:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010958a:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80109591:	7e 88                	jle    8010951b <arp_scan+0xf>
  }
}
80109593:	90                   	nop
80109594:	90                   	nop
80109595:	c9                   	leave
80109596:	c3                   	ret

80109597 <arp_broadcast>:

void arp_broadcast(uint send,uint *send_size,uint ip){
80109597:	55                   	push   %ebp
80109598:	89 e5                	mov    %esp,%ebp
8010959a:	83 ec 28             	sub    $0x28,%esp
  uchar dst_ip[4] = {10,0,1,ip};
8010959d:	c6 45 ec 0a          	movb   $0xa,-0x14(%ebp)
801095a1:	c6 45 ed 00          	movb   $0x0,-0x13(%ebp)
801095a5:	c6 45 ee 01          	movb   $0x1,-0x12(%ebp)
801095a9:	8b 45 10             	mov    0x10(%ebp),%eax
801095ac:	88 45 ef             	mov    %al,-0x11(%ebp)
  uchar dst_mac_eth[6] = {0xff,0xff,0xff,0xff,0xff,0xff};
801095af:	c7 45 e6 ff ff ff ff 	movl   $0xffffffff,-0x1a(%ebp)
801095b6:	66 c7 45 ea ff ff    	movw   $0xffff,-0x16(%ebp)
  uchar dst_mac_arp[6] = {0,0,0,0,0,0};
801095bc:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
801095c3:	66 c7 45 e4 00 00    	movw   $0x0,-0x1c(%ebp)
  
  *send_size = sizeof(struct eth_pkt) + sizeof(struct arp_pkt);
801095c9:	8b 45 0c             	mov    0xc(%ebp),%eax
801095cc:	c7 00 2c 00 00 00    	movl   $0x2c,(%eax)

  struct eth_pkt *reply_eth = (struct eth_pkt *)send;
801095d2:	8b 45 08             	mov    0x8(%ebp),%eax
801095d5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct arp_pkt *reply_arp = (struct arp_pkt *)(send + sizeof(struct eth_pkt));
801095d8:	8b 45 08             	mov    0x8(%ebp),%eax
801095db:	83 c0 0e             	add    $0xe,%eax
801095de:	89 45 f0             	mov    %eax,-0x10(%ebp)
  
  reply_eth->type[0] = 0x08;
801095e1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095e4:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  reply_eth->type[1] = 0x06;
801095e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095eb:	c6 40 0d 06          	movb   $0x6,0xd(%eax)
  memmove(reply_eth->dst_mac,dst_mac_eth,6);
801095ef:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095f2:	83 ec 04             	sub    $0x4,%esp
801095f5:	6a 06                	push   $0x6
801095f7:	8d 55 e6             	lea    -0x1a(%ebp),%edx
801095fa:	52                   	push   %edx
801095fb:	50                   	push   %eax
801095fc:	e8 83 bb ff ff       	call   80105184 <memmove>
80109601:	83 c4 10             	add    $0x10,%esp
  memmove(reply_eth->src_mac,mac_addr,6);
80109604:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109607:	83 c0 06             	add    $0x6,%eax
8010960a:	83 ec 04             	sub    $0x4,%esp
8010960d:	6a 06                	push   $0x6
8010960f:	68 c0 9f 11 80       	push   $0x80119fc0
80109614:	50                   	push   %eax
80109615:	e8 6a bb ff ff       	call   80105184 <memmove>
8010961a:	83 c4 10             	add    $0x10,%esp

  reply_arp->hrd_type = ARP_HARDWARE_TYPE;
8010961d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109620:	66 c7 00 00 01       	movw   $0x100,(%eax)
  reply_arp->pro_type = ARP_PROTOCOL_TYPE;
80109625:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109628:	66 c7 40 02 08 00    	movw   $0x8,0x2(%eax)
  reply_arp->hrd_len = 6;
8010962e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109631:	c6 40 04 06          	movb   $0x6,0x4(%eax)
  reply_arp->pro_len = 4;
80109635:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109638:	c6 40 05 04          	movb   $0x4,0x5(%eax)
  reply_arp->op = ARP_OPS_REQUEST;
8010963c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010963f:	66 c7 40 06 00 01    	movw   $0x100,0x6(%eax)
  memmove(reply_arp->dst_mac,dst_mac_arp,6);
80109645:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109648:	8d 50 12             	lea    0x12(%eax),%edx
8010964b:	83 ec 04             	sub    $0x4,%esp
8010964e:	6a 06                	push   $0x6
80109650:	8d 45 e0             	lea    -0x20(%ebp),%eax
80109653:	50                   	push   %eax
80109654:	52                   	push   %edx
80109655:	e8 2a bb ff ff       	call   80105184 <memmove>
8010965a:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->dst_ip,dst_ip,4);
8010965d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109660:	8d 50 18             	lea    0x18(%eax),%edx
80109663:	83 ec 04             	sub    $0x4,%esp
80109666:	6a 04                	push   $0x4
80109668:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010966b:	50                   	push   %eax
8010966c:	52                   	push   %edx
8010966d:	e8 12 bb ff ff       	call   80105184 <memmove>
80109672:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_mac,mac_addr,6);
80109675:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109678:	83 c0 08             	add    $0x8,%eax
8010967b:	83 ec 04             	sub    $0x4,%esp
8010967e:	6a 06                	push   $0x6
80109680:	68 c0 9f 11 80       	push   $0x80119fc0
80109685:	50                   	push   %eax
80109686:	e8 f9 ba ff ff       	call   80105184 <memmove>
8010968b:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_ip,my_ip,4);
8010968e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109691:	83 c0 0e             	add    $0xe,%eax
80109694:	83 ec 04             	sub    $0x4,%esp
80109697:	6a 04                	push   $0x4
80109699:	68 04 f5 10 80       	push   $0x8010f504
8010969e:	50                   	push   %eax
8010969f:	e8 e0 ba ff ff       	call   80105184 <memmove>
801096a4:	83 c4 10             	add    $0x10,%esp
}
801096a7:	90                   	nop
801096a8:	c9                   	leave
801096a9:	c3                   	ret

801096aa <arp_table_update>:

void arp_table_update(struct arp_pkt *recv_arp){
801096aa:	55                   	push   %ebp
801096ab:	89 e5                	mov    %esp,%ebp
801096ad:	83 ec 18             	sub    $0x18,%esp
  int index = arp_table_search(recv_arp->src_ip);
801096b0:	8b 45 08             	mov    0x8(%ebp),%eax
801096b3:	83 c0 0e             	add    $0xe,%eax
801096b6:	83 ec 0c             	sub    $0xc,%esp
801096b9:	50                   	push   %eax
801096ba:	e8 bc 00 00 00       	call   8010977b <arp_table_search>
801096bf:	83 c4 10             	add    $0x10,%esp
801096c2:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(index > -1){
801096c5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801096c9:	78 2d                	js     801096f8 <arp_table_update+0x4e>
    memmove(arp_table[index].mac,recv_arp->src_mac,6);
801096cb:	8b 45 08             	mov    0x8(%ebp),%eax
801096ce:	8d 48 08             	lea    0x8(%eax),%ecx
801096d1:	8b 55 f4             	mov    -0xc(%ebp),%edx
801096d4:	89 d0                	mov    %edx,%eax
801096d6:	c1 e0 02             	shl    $0x2,%eax
801096d9:	01 d0                	add    %edx,%eax
801096db:	01 c0                	add    %eax,%eax
801096dd:	01 d0                	add    %edx,%eax
801096df:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
801096e4:	83 c0 04             	add    $0x4,%eax
801096e7:	83 ec 04             	sub    $0x4,%esp
801096ea:	6a 06                	push   $0x6
801096ec:	51                   	push   %ecx
801096ed:	50                   	push   %eax
801096ee:	e8 91 ba ff ff       	call   80105184 <memmove>
801096f3:	83 c4 10             	add    $0x10,%esp
801096f6:	eb 70                	jmp    80109768 <arp_table_update+0xbe>
  }else{
    index += 1;
801096f8:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    index = -index;
801096fc:	f7 5d f4             	negl   -0xc(%ebp)
    memmove(arp_table[index].mac,recv_arp->src_mac,6);
801096ff:	8b 45 08             	mov    0x8(%ebp),%eax
80109702:	8d 48 08             	lea    0x8(%eax),%ecx
80109705:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109708:	89 d0                	mov    %edx,%eax
8010970a:	c1 e0 02             	shl    $0x2,%eax
8010970d:	01 d0                	add    %edx,%eax
8010970f:	01 c0                	add    %eax,%eax
80109711:	01 d0                	add    %edx,%eax
80109713:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
80109718:	83 c0 04             	add    $0x4,%eax
8010971b:	83 ec 04             	sub    $0x4,%esp
8010971e:	6a 06                	push   $0x6
80109720:	51                   	push   %ecx
80109721:	50                   	push   %eax
80109722:	e8 5d ba ff ff       	call   80105184 <memmove>
80109727:	83 c4 10             	add    $0x10,%esp
    memmove(arp_table[index].ip,recv_arp->src_ip,4);
8010972a:	8b 45 08             	mov    0x8(%ebp),%eax
8010972d:	8d 48 0e             	lea    0xe(%eax),%ecx
80109730:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109733:	89 d0                	mov    %edx,%eax
80109735:	c1 e0 02             	shl    $0x2,%eax
80109738:	01 d0                	add    %edx,%eax
8010973a:	01 c0                	add    %eax,%eax
8010973c:	01 d0                	add    %edx,%eax
8010973e:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
80109743:	83 ec 04             	sub    $0x4,%esp
80109746:	6a 04                	push   $0x4
80109748:	51                   	push   %ecx
80109749:	50                   	push   %eax
8010974a:	e8 35 ba ff ff       	call   80105184 <memmove>
8010974f:	83 c4 10             	add    $0x10,%esp
    arp_table[index].use = 1;
80109752:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109755:	89 d0                	mov    %edx,%eax
80109757:	c1 e0 02             	shl    $0x2,%eax
8010975a:	01 d0                	add    %edx,%eax
8010975c:	01 c0                	add    %eax,%eax
8010975e:	01 d0                	add    %edx,%eax
80109760:	05 ea 9f 11 80       	add    $0x80119fea,%eax
80109765:	c6 00 01             	movb   $0x1,(%eax)
  }
  print_arp_table(arp_table);
80109768:	83 ec 0c             	sub    $0xc,%esp
8010976b:	68 e0 9f 11 80       	push   $0x80119fe0
80109770:	e8 83 00 00 00       	call   801097f8 <print_arp_table>
80109775:	83 c4 10             	add    $0x10,%esp
}
80109778:	90                   	nop
80109779:	c9                   	leave
8010977a:	c3                   	ret

8010977b <arp_table_search>:

int arp_table_search(uchar *ip){
8010977b:	55                   	push   %ebp
8010977c:	89 e5                	mov    %esp,%ebp
8010977e:	83 ec 18             	sub    $0x18,%esp
  int empty=1;
80109781:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
  for(int i=0;i<ARP_TABLE_MAX;i++){
80109788:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
8010978f:	eb 59                	jmp    801097ea <arp_table_search+0x6f>
    if(memcmp(arp_table[i].ip,ip,4) == 0){
80109791:	8b 55 f0             	mov    -0x10(%ebp),%edx
80109794:	89 d0                	mov    %edx,%eax
80109796:	c1 e0 02             	shl    $0x2,%eax
80109799:	01 d0                	add    %edx,%eax
8010979b:	01 c0                	add    %eax,%eax
8010979d:	01 d0                	add    %edx,%eax
8010979f:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
801097a4:	83 ec 04             	sub    $0x4,%esp
801097a7:	6a 04                	push   $0x4
801097a9:	ff 75 08             	push   0x8(%ebp)
801097ac:	50                   	push   %eax
801097ad:	e8 7a b9 ff ff       	call   8010512c <memcmp>
801097b2:	83 c4 10             	add    $0x10,%esp
801097b5:	85 c0                	test   %eax,%eax
801097b7:	75 05                	jne    801097be <arp_table_search+0x43>
      return i;
801097b9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801097bc:	eb 38                	jmp    801097f6 <arp_table_search+0x7b>
    }
    if(arp_table[i].use == 0 && empty == 1){
801097be:	8b 55 f0             	mov    -0x10(%ebp),%edx
801097c1:	89 d0                	mov    %edx,%eax
801097c3:	c1 e0 02             	shl    $0x2,%eax
801097c6:	01 d0                	add    %edx,%eax
801097c8:	01 c0                	add    %eax,%eax
801097ca:	01 d0                	add    %edx,%eax
801097cc:	05 ea 9f 11 80       	add    $0x80119fea,%eax
801097d1:	0f b6 00             	movzbl (%eax),%eax
801097d4:	84 c0                	test   %al,%al
801097d6:	75 0e                	jne    801097e6 <arp_table_search+0x6b>
801097d8:	83 7d f4 01          	cmpl   $0x1,-0xc(%ebp)
801097dc:	75 08                	jne    801097e6 <arp_table_search+0x6b>
      empty = -i;
801097de:	8b 45 f0             	mov    -0x10(%ebp),%eax
801097e1:	f7 d8                	neg    %eax
801097e3:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(int i=0;i<ARP_TABLE_MAX;i++){
801097e6:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
801097ea:	83 7d f0 3f          	cmpl   $0x3f,-0x10(%ebp)
801097ee:	7e a1                	jle    80109791 <arp_table_search+0x16>
    }
  }
  return empty-1;
801097f0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801097f3:	83 e8 01             	sub    $0x1,%eax
}
801097f6:	c9                   	leave
801097f7:	c3                   	ret

801097f8 <print_arp_table>:

void print_arp_table(){
801097f8:	55                   	push   %ebp
801097f9:	89 e5                	mov    %esp,%ebp
801097fb:	83 ec 18             	sub    $0x18,%esp
  for(int i=0;i < ARP_TABLE_MAX;i++){
801097fe:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80109805:	e9 92 00 00 00       	jmp    8010989c <print_arp_table+0xa4>
    if(arp_table[i].use != 0){
8010980a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010980d:	89 d0                	mov    %edx,%eax
8010980f:	c1 e0 02             	shl    $0x2,%eax
80109812:	01 d0                	add    %edx,%eax
80109814:	01 c0                	add    %eax,%eax
80109816:	01 d0                	add    %edx,%eax
80109818:	05 ea 9f 11 80       	add    $0x80119fea,%eax
8010981d:	0f b6 00             	movzbl (%eax),%eax
80109820:	84 c0                	test   %al,%al
80109822:	74 74                	je     80109898 <print_arp_table+0xa0>
      cprintf("Entry Num: %d ",i);
80109824:	83 ec 08             	sub    $0x8,%esp
80109827:	ff 75 f4             	push   -0xc(%ebp)
8010982a:	68 ef c5 10 80       	push   $0x8010c5ef
8010982f:	e8 c0 6b ff ff       	call   801003f4 <cprintf>
80109834:	83 c4 10             	add    $0x10,%esp
      print_ipv4(arp_table[i].ip);
80109837:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010983a:	89 d0                	mov    %edx,%eax
8010983c:	c1 e0 02             	shl    $0x2,%eax
8010983f:	01 d0                	add    %edx,%eax
80109841:	01 c0                	add    %eax,%eax
80109843:	01 d0                	add    %edx,%eax
80109845:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
8010984a:	83 ec 0c             	sub    $0xc,%esp
8010984d:	50                   	push   %eax
8010984e:	e8 54 02 00 00       	call   80109aa7 <print_ipv4>
80109853:	83 c4 10             	add    $0x10,%esp
      cprintf(" ");
80109856:	83 ec 0c             	sub    $0xc,%esp
80109859:	68 fe c5 10 80       	push   $0x8010c5fe
8010985e:	e8 91 6b ff ff       	call   801003f4 <cprintf>
80109863:	83 c4 10             	add    $0x10,%esp
      print_mac(arp_table[i].mac);
80109866:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109869:	89 d0                	mov    %edx,%eax
8010986b:	c1 e0 02             	shl    $0x2,%eax
8010986e:	01 d0                	add    %edx,%eax
80109870:	01 c0                	add    %eax,%eax
80109872:	01 d0                	add    %edx,%eax
80109874:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
80109879:	83 c0 04             	add    $0x4,%eax
8010987c:	83 ec 0c             	sub    $0xc,%esp
8010987f:	50                   	push   %eax
80109880:	e8 70 02 00 00       	call   80109af5 <print_mac>
80109885:	83 c4 10             	add    $0x10,%esp
      cprintf("\n");
80109888:	83 ec 0c             	sub    $0xc,%esp
8010988b:	68 00 c6 10 80       	push   $0x8010c600
80109890:	e8 5f 6b ff ff       	call   801003f4 <cprintf>
80109895:	83 c4 10             	add    $0x10,%esp
  for(int i=0;i < ARP_TABLE_MAX;i++){
80109898:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010989c:	83 7d f4 3f          	cmpl   $0x3f,-0xc(%ebp)
801098a0:	0f 8e 64 ff ff ff    	jle    8010980a <print_arp_table+0x12>
    }
  }
}
801098a6:	90                   	nop
801098a7:	90                   	nop
801098a8:	c9                   	leave
801098a9:	c3                   	ret

801098aa <arp_reply_pkt_create>:


void arp_reply_pkt_create(struct arp_pkt *arp_recv,uint send,uint *send_size){
801098aa:	55                   	push   %ebp
801098ab:	89 e5                	mov    %esp,%ebp
801098ad:	83 ec 18             	sub    $0x18,%esp
  *send_size = sizeof(struct eth_pkt) + sizeof(struct arp_pkt);
801098b0:	8b 45 10             	mov    0x10(%ebp),%eax
801098b3:	c7 00 2c 00 00 00    	movl   $0x2c,(%eax)
  
  struct eth_pkt *reply_eth = (struct eth_pkt *)send;
801098b9:	8b 45 0c             	mov    0xc(%ebp),%eax
801098bc:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct arp_pkt *reply_arp = (struct arp_pkt *)(send + sizeof(struct eth_pkt));
801098bf:	8b 45 0c             	mov    0xc(%ebp),%eax
801098c2:	83 c0 0e             	add    $0xe,%eax
801098c5:	89 45 f0             	mov    %eax,-0x10(%ebp)

  reply_eth->type[0] = 0x08;
801098c8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801098cb:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  reply_eth->type[1] = 0x06;
801098cf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801098d2:	c6 40 0d 06          	movb   $0x6,0xd(%eax)
  memmove(reply_eth->dst_mac,arp_recv->src_mac,6);
801098d6:	8b 45 08             	mov    0x8(%ebp),%eax
801098d9:	8d 50 08             	lea    0x8(%eax),%edx
801098dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801098df:	83 ec 04             	sub    $0x4,%esp
801098e2:	6a 06                	push   $0x6
801098e4:	52                   	push   %edx
801098e5:	50                   	push   %eax
801098e6:	e8 99 b8 ff ff       	call   80105184 <memmove>
801098eb:	83 c4 10             	add    $0x10,%esp
  memmove(reply_eth->src_mac,mac_addr,6);
801098ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801098f1:	83 c0 06             	add    $0x6,%eax
801098f4:	83 ec 04             	sub    $0x4,%esp
801098f7:	6a 06                	push   $0x6
801098f9:	68 c0 9f 11 80       	push   $0x80119fc0
801098fe:	50                   	push   %eax
801098ff:	e8 80 b8 ff ff       	call   80105184 <memmove>
80109904:	83 c4 10             	add    $0x10,%esp

  reply_arp->hrd_type = ARP_HARDWARE_TYPE;
80109907:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010990a:	66 c7 00 00 01       	movw   $0x100,(%eax)
  reply_arp->pro_type = ARP_PROTOCOL_TYPE;
8010990f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109912:	66 c7 40 02 08 00    	movw   $0x8,0x2(%eax)
  reply_arp->hrd_len = 6;
80109918:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010991b:	c6 40 04 06          	movb   $0x6,0x4(%eax)
  reply_arp->pro_len = 4;
8010991f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109922:	c6 40 05 04          	movb   $0x4,0x5(%eax)
  reply_arp->op = ARP_OPS_REPLY;
80109926:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109929:	66 c7 40 06 00 02    	movw   $0x200,0x6(%eax)
  memmove(reply_arp->dst_mac,arp_recv->src_mac,6);
8010992f:	8b 45 08             	mov    0x8(%ebp),%eax
80109932:	8d 50 08             	lea    0x8(%eax),%edx
80109935:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109938:	83 c0 12             	add    $0x12,%eax
8010993b:	83 ec 04             	sub    $0x4,%esp
8010993e:	6a 06                	push   $0x6
80109940:	52                   	push   %edx
80109941:	50                   	push   %eax
80109942:	e8 3d b8 ff ff       	call   80105184 <memmove>
80109947:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->dst_ip,arp_recv->src_ip,4);
8010994a:	8b 45 08             	mov    0x8(%ebp),%eax
8010994d:	8d 50 0e             	lea    0xe(%eax),%edx
80109950:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109953:	83 c0 18             	add    $0x18,%eax
80109956:	83 ec 04             	sub    $0x4,%esp
80109959:	6a 04                	push   $0x4
8010995b:	52                   	push   %edx
8010995c:	50                   	push   %eax
8010995d:	e8 22 b8 ff ff       	call   80105184 <memmove>
80109962:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_mac,mac_addr,6);
80109965:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109968:	83 c0 08             	add    $0x8,%eax
8010996b:	83 ec 04             	sub    $0x4,%esp
8010996e:	6a 06                	push   $0x6
80109970:	68 c0 9f 11 80       	push   $0x80119fc0
80109975:	50                   	push   %eax
80109976:	e8 09 b8 ff ff       	call   80105184 <memmove>
8010997b:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_ip,my_ip,4);
8010997e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109981:	83 c0 0e             	add    $0xe,%eax
80109984:	83 ec 04             	sub    $0x4,%esp
80109987:	6a 04                	push   $0x4
80109989:	68 04 f5 10 80       	push   $0x8010f504
8010998e:	50                   	push   %eax
8010998f:	e8 f0 b7 ff ff       	call   80105184 <memmove>
80109994:	83 c4 10             	add    $0x10,%esp
}
80109997:	90                   	nop
80109998:	c9                   	leave
80109999:	c3                   	ret

8010999a <print_arp_info>:

void print_arp_info(struct arp_pkt* arp_p){
8010999a:	55                   	push   %ebp
8010999b:	89 e5                	mov    %esp,%ebp
8010999d:	83 ec 08             	sub    $0x8,%esp
  cprintf("--------Source-------\n");
801099a0:	83 ec 0c             	sub    $0xc,%esp
801099a3:	68 02 c6 10 80       	push   $0x8010c602
801099a8:	e8 47 6a ff ff       	call   801003f4 <cprintf>
801099ad:	83 c4 10             	add    $0x10,%esp
  print_ipv4(arp_p->src_ip);
801099b0:	8b 45 08             	mov    0x8(%ebp),%eax
801099b3:	83 c0 0e             	add    $0xe,%eax
801099b6:	83 ec 0c             	sub    $0xc,%esp
801099b9:	50                   	push   %eax
801099ba:	e8 e8 00 00 00       	call   80109aa7 <print_ipv4>
801099bf:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
801099c2:	83 ec 0c             	sub    $0xc,%esp
801099c5:	68 00 c6 10 80       	push   $0x8010c600
801099ca:	e8 25 6a ff ff       	call   801003f4 <cprintf>
801099cf:	83 c4 10             	add    $0x10,%esp
  print_mac(arp_p->src_mac);
801099d2:	8b 45 08             	mov    0x8(%ebp),%eax
801099d5:	83 c0 08             	add    $0x8,%eax
801099d8:	83 ec 0c             	sub    $0xc,%esp
801099db:	50                   	push   %eax
801099dc:	e8 14 01 00 00       	call   80109af5 <print_mac>
801099e1:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
801099e4:	83 ec 0c             	sub    $0xc,%esp
801099e7:	68 00 c6 10 80       	push   $0x8010c600
801099ec:	e8 03 6a ff ff       	call   801003f4 <cprintf>
801099f1:	83 c4 10             	add    $0x10,%esp
  cprintf("-----Destination-----\n");
801099f4:	83 ec 0c             	sub    $0xc,%esp
801099f7:	68 19 c6 10 80       	push   $0x8010c619
801099fc:	e8 f3 69 ff ff       	call   801003f4 <cprintf>
80109a01:	83 c4 10             	add    $0x10,%esp
  print_ipv4(arp_p->dst_ip);
80109a04:	8b 45 08             	mov    0x8(%ebp),%eax
80109a07:	83 c0 18             	add    $0x18,%eax
80109a0a:	83 ec 0c             	sub    $0xc,%esp
80109a0d:	50                   	push   %eax
80109a0e:	e8 94 00 00 00       	call   80109aa7 <print_ipv4>
80109a13:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109a16:	83 ec 0c             	sub    $0xc,%esp
80109a19:	68 00 c6 10 80       	push   $0x8010c600
80109a1e:	e8 d1 69 ff ff       	call   801003f4 <cprintf>
80109a23:	83 c4 10             	add    $0x10,%esp
  print_mac(arp_p->dst_mac);
80109a26:	8b 45 08             	mov    0x8(%ebp),%eax
80109a29:	83 c0 12             	add    $0x12,%eax
80109a2c:	83 ec 0c             	sub    $0xc,%esp
80109a2f:	50                   	push   %eax
80109a30:	e8 c0 00 00 00       	call   80109af5 <print_mac>
80109a35:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109a38:	83 ec 0c             	sub    $0xc,%esp
80109a3b:	68 00 c6 10 80       	push   $0x8010c600
80109a40:	e8 af 69 ff ff       	call   801003f4 <cprintf>
80109a45:	83 c4 10             	add    $0x10,%esp
  cprintf("Operation: ");
80109a48:	83 ec 0c             	sub    $0xc,%esp
80109a4b:	68 30 c6 10 80       	push   $0x8010c630
80109a50:	e8 9f 69 ff ff       	call   801003f4 <cprintf>
80109a55:	83 c4 10             	add    $0x10,%esp
  if(arp_p->op == ARP_OPS_REQUEST) cprintf("Request\n");
80109a58:	8b 45 08             	mov    0x8(%ebp),%eax
80109a5b:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109a5f:	66 3d 00 01          	cmp    $0x100,%ax
80109a63:	75 12                	jne    80109a77 <print_arp_info+0xdd>
80109a65:	83 ec 0c             	sub    $0xc,%esp
80109a68:	68 3c c6 10 80       	push   $0x8010c63c
80109a6d:	e8 82 69 ff ff       	call   801003f4 <cprintf>
80109a72:	83 c4 10             	add    $0x10,%esp
80109a75:	eb 1d                	jmp    80109a94 <print_arp_info+0xfa>
  else if(arp_p->op == ARP_OPS_REPLY) {
80109a77:	8b 45 08             	mov    0x8(%ebp),%eax
80109a7a:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109a7e:	66 3d 00 02          	cmp    $0x200,%ax
80109a82:	75 10                	jne    80109a94 <print_arp_info+0xfa>
    cprintf("Reply\n");
80109a84:	83 ec 0c             	sub    $0xc,%esp
80109a87:	68 45 c6 10 80       	push   $0x8010c645
80109a8c:	e8 63 69 ff ff       	call   801003f4 <cprintf>
80109a91:	83 c4 10             	add    $0x10,%esp
  }
  cprintf("\n");
80109a94:	83 ec 0c             	sub    $0xc,%esp
80109a97:	68 00 c6 10 80       	push   $0x8010c600
80109a9c:	e8 53 69 ff ff       	call   801003f4 <cprintf>
80109aa1:	83 c4 10             	add    $0x10,%esp
}
80109aa4:	90                   	nop
80109aa5:	c9                   	leave
80109aa6:	c3                   	ret

80109aa7 <print_ipv4>:

void print_ipv4(uchar *ip){
80109aa7:	55                   	push   %ebp
80109aa8:	89 e5                	mov    %esp,%ebp
80109aaa:	53                   	push   %ebx
80109aab:	83 ec 04             	sub    $0x4,%esp
  cprintf("IP address: %d.%d.%d.%d",ip[0],ip[1],ip[2],ip[3]);
80109aae:	8b 45 08             	mov    0x8(%ebp),%eax
80109ab1:	83 c0 03             	add    $0x3,%eax
80109ab4:	0f b6 00             	movzbl (%eax),%eax
80109ab7:	0f b6 d8             	movzbl %al,%ebx
80109aba:	8b 45 08             	mov    0x8(%ebp),%eax
80109abd:	83 c0 02             	add    $0x2,%eax
80109ac0:	0f b6 00             	movzbl (%eax),%eax
80109ac3:	0f b6 c8             	movzbl %al,%ecx
80109ac6:	8b 45 08             	mov    0x8(%ebp),%eax
80109ac9:	83 c0 01             	add    $0x1,%eax
80109acc:	0f b6 00             	movzbl (%eax),%eax
80109acf:	0f b6 d0             	movzbl %al,%edx
80109ad2:	8b 45 08             	mov    0x8(%ebp),%eax
80109ad5:	0f b6 00             	movzbl (%eax),%eax
80109ad8:	0f b6 c0             	movzbl %al,%eax
80109adb:	83 ec 0c             	sub    $0xc,%esp
80109ade:	53                   	push   %ebx
80109adf:	51                   	push   %ecx
80109ae0:	52                   	push   %edx
80109ae1:	50                   	push   %eax
80109ae2:	68 4c c6 10 80       	push   $0x8010c64c
80109ae7:	e8 08 69 ff ff       	call   801003f4 <cprintf>
80109aec:	83 c4 20             	add    $0x20,%esp
}
80109aef:	90                   	nop
80109af0:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80109af3:	c9                   	leave
80109af4:	c3                   	ret

80109af5 <print_mac>:

void print_mac(uchar *mac){
80109af5:	55                   	push   %ebp
80109af6:	89 e5                	mov    %esp,%ebp
80109af8:	57                   	push   %edi
80109af9:	56                   	push   %esi
80109afa:	53                   	push   %ebx
80109afb:	83 ec 0c             	sub    $0xc,%esp
  cprintf("MAC address: %x:%x:%x:%x:%x:%x",mac[0],mac[1],mac[2],mac[3],mac[4],mac[5]);
80109afe:	8b 45 08             	mov    0x8(%ebp),%eax
80109b01:	83 c0 05             	add    $0x5,%eax
80109b04:	0f b6 00             	movzbl (%eax),%eax
80109b07:	0f b6 f8             	movzbl %al,%edi
80109b0a:	8b 45 08             	mov    0x8(%ebp),%eax
80109b0d:	83 c0 04             	add    $0x4,%eax
80109b10:	0f b6 00             	movzbl (%eax),%eax
80109b13:	0f b6 f0             	movzbl %al,%esi
80109b16:	8b 45 08             	mov    0x8(%ebp),%eax
80109b19:	83 c0 03             	add    $0x3,%eax
80109b1c:	0f b6 00             	movzbl (%eax),%eax
80109b1f:	0f b6 d8             	movzbl %al,%ebx
80109b22:	8b 45 08             	mov    0x8(%ebp),%eax
80109b25:	83 c0 02             	add    $0x2,%eax
80109b28:	0f b6 00             	movzbl (%eax),%eax
80109b2b:	0f b6 c8             	movzbl %al,%ecx
80109b2e:	8b 45 08             	mov    0x8(%ebp),%eax
80109b31:	83 c0 01             	add    $0x1,%eax
80109b34:	0f b6 00             	movzbl (%eax),%eax
80109b37:	0f b6 d0             	movzbl %al,%edx
80109b3a:	8b 45 08             	mov    0x8(%ebp),%eax
80109b3d:	0f b6 00             	movzbl (%eax),%eax
80109b40:	0f b6 c0             	movzbl %al,%eax
80109b43:	83 ec 04             	sub    $0x4,%esp
80109b46:	57                   	push   %edi
80109b47:	56                   	push   %esi
80109b48:	53                   	push   %ebx
80109b49:	51                   	push   %ecx
80109b4a:	52                   	push   %edx
80109b4b:	50                   	push   %eax
80109b4c:	68 64 c6 10 80       	push   $0x8010c664
80109b51:	e8 9e 68 ff ff       	call   801003f4 <cprintf>
80109b56:	83 c4 20             	add    $0x20,%esp
}
80109b59:	90                   	nop
80109b5a:	8d 65 f4             	lea    -0xc(%ebp),%esp
80109b5d:	5b                   	pop    %ebx
80109b5e:	5e                   	pop    %esi
80109b5f:	5f                   	pop    %edi
80109b60:	5d                   	pop    %ebp
80109b61:	c3                   	ret

80109b62 <eth_proc>:
#include "arp.h"
#include "types.h"
#include "eth.h"
#include "defs.h"
#include "ipv4.h"
void eth_proc(uint buffer_addr){
80109b62:	55                   	push   %ebp
80109b63:	89 e5                	mov    %esp,%ebp
80109b65:	83 ec 18             	sub    $0x18,%esp
  struct eth_pkt *eth_pkt = (struct eth_pkt *)buffer_addr;
80109b68:	8b 45 08             	mov    0x8(%ebp),%eax
80109b6b:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint pkt_addr = buffer_addr+sizeof(struct eth_pkt);
80109b6e:	8b 45 08             	mov    0x8(%ebp),%eax
80109b71:	83 c0 0e             	add    $0xe,%eax
80109b74:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x06){
80109b77:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109b7a:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80109b7e:	3c 08                	cmp    $0x8,%al
80109b80:	75 1b                	jne    80109b9d <eth_proc+0x3b>
80109b82:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109b85:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109b89:	3c 06                	cmp    $0x6,%al
80109b8b:	75 10                	jne    80109b9d <eth_proc+0x3b>
    arp_proc(pkt_addr);
80109b8d:	83 ec 0c             	sub    $0xc,%esp
80109b90:	ff 75 f0             	push   -0x10(%ebp)
80109b93:	e8 01 f8 ff ff       	call   80109399 <arp_proc>
80109b98:	83 c4 10             	add    $0x10,%esp
  }else if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x00){
    ipv4_proc(buffer_addr);
  }else{
  }
}
80109b9b:	eb 24                	jmp    80109bc1 <eth_proc+0x5f>
  }else if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x00){
80109b9d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109ba0:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80109ba4:	3c 08                	cmp    $0x8,%al
80109ba6:	75 19                	jne    80109bc1 <eth_proc+0x5f>
80109ba8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109bab:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109baf:	84 c0                	test   %al,%al
80109bb1:	75 0e                	jne    80109bc1 <eth_proc+0x5f>
    ipv4_proc(buffer_addr);
80109bb3:	83 ec 0c             	sub    $0xc,%esp
80109bb6:	ff 75 08             	push   0x8(%ebp)
80109bb9:	e8 8d 00 00 00       	call   80109c4b <ipv4_proc>
80109bbe:	83 c4 10             	add    $0x10,%esp
}
80109bc1:	90                   	nop
80109bc2:	c9                   	leave
80109bc3:	c3                   	ret

80109bc4 <N2H_ushort>:

ushort N2H_ushort(ushort value){
80109bc4:	55                   	push   %ebp
80109bc5:	89 e5                	mov    %esp,%ebp
80109bc7:	83 ec 04             	sub    $0x4,%esp
80109bca:	8b 45 08             	mov    0x8(%ebp),%eax
80109bcd:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  return (((value)&0xFF)<<8)+(value>>8);
80109bd1:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80109bd5:	66 c1 c0 08          	rol    $0x8,%ax
}
80109bd9:	c9                   	leave
80109bda:	c3                   	ret

80109bdb <H2N_ushort>:

ushort H2N_ushort(ushort value){
80109bdb:	55                   	push   %ebp
80109bdc:	89 e5                	mov    %esp,%ebp
80109bde:	83 ec 04             	sub    $0x4,%esp
80109be1:	8b 45 08             	mov    0x8(%ebp),%eax
80109be4:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  return (((value)&0xFF)<<8)+(value>>8);
80109be8:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80109bec:	66 c1 c0 08          	rol    $0x8,%ax
}
80109bf0:	c9                   	leave
80109bf1:	c3                   	ret

80109bf2 <H2N_uint>:

uint H2N_uint(uint value){
80109bf2:	55                   	push   %ebp
80109bf3:	89 e5                	mov    %esp,%ebp
  return ((value&0xF)<<24)+((value&0xF0)<<8)+((value&0xF00)>>8)+((value&0xF000)>>24);
80109bf5:	8b 45 08             	mov    0x8(%ebp),%eax
80109bf8:	c1 e0 18             	shl    $0x18,%eax
80109bfb:	25 00 00 00 0f       	and    $0xf000000,%eax
80109c00:	89 c2                	mov    %eax,%edx
80109c02:	8b 45 08             	mov    0x8(%ebp),%eax
80109c05:	c1 e0 08             	shl    $0x8,%eax
80109c08:	25 00 f0 00 00       	and    $0xf000,%eax
80109c0d:	09 c2                	or     %eax,%edx
80109c0f:	8b 45 08             	mov    0x8(%ebp),%eax
80109c12:	c1 e8 08             	shr    $0x8,%eax
80109c15:	83 e0 0f             	and    $0xf,%eax
80109c18:	01 d0                	add    %edx,%eax
}
80109c1a:	5d                   	pop    %ebp
80109c1b:	c3                   	ret

80109c1c <N2H_uint>:

uint N2H_uint(uint value){
80109c1c:	55                   	push   %ebp
80109c1d:	89 e5                	mov    %esp,%ebp
  return ((value&0xFF)<<24)+((value&0xFF00)<<8)+((value&0xFF0000)>>8)+((value&0xFF000000)>>24);
80109c1f:	8b 45 08             	mov    0x8(%ebp),%eax
80109c22:	c1 e0 18             	shl    $0x18,%eax
80109c25:	89 c2                	mov    %eax,%edx
80109c27:	8b 45 08             	mov    0x8(%ebp),%eax
80109c2a:	c1 e0 08             	shl    $0x8,%eax
80109c2d:	25 00 00 ff 00       	and    $0xff0000,%eax
80109c32:	01 c2                	add    %eax,%edx
80109c34:	8b 45 08             	mov    0x8(%ebp),%eax
80109c37:	c1 e8 08             	shr    $0x8,%eax
80109c3a:	25 00 ff 00 00       	and    $0xff00,%eax
80109c3f:	01 c2                	add    %eax,%edx
80109c41:	8b 45 08             	mov    0x8(%ebp),%eax
80109c44:	c1 e8 18             	shr    $0x18,%eax
80109c47:	01 d0                	add    %edx,%eax
}
80109c49:	5d                   	pop    %ebp
80109c4a:	c3                   	ret

80109c4b <ipv4_proc>:
extern uchar mac_addr[6];
extern uchar my_ip[4];

int ip_id = -1;
ushort send_id = 0;
void ipv4_proc(uint buffer_addr){
80109c4b:	55                   	push   %ebp
80109c4c:	89 e5                	mov    %esp,%ebp
80109c4e:	83 ec 18             	sub    $0x18,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr+14);
80109c51:	8b 45 08             	mov    0x8(%ebp),%eax
80109c54:	83 c0 0e             	add    $0xe,%eax
80109c57:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(ip_id != ipv4_p->id && memcmp(my_ip,ipv4_p->src_ip,4) != 0){
80109c5a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109c5d:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109c61:	0f b7 d0             	movzwl %ax,%edx
80109c64:	a1 08 f5 10 80       	mov    0x8010f508,%eax
80109c69:	39 c2                	cmp    %eax,%edx
80109c6b:	74 60                	je     80109ccd <ipv4_proc+0x82>
80109c6d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109c70:	83 c0 0c             	add    $0xc,%eax
80109c73:	83 ec 04             	sub    $0x4,%esp
80109c76:	6a 04                	push   $0x4
80109c78:	50                   	push   %eax
80109c79:	68 04 f5 10 80       	push   $0x8010f504
80109c7e:	e8 a9 b4 ff ff       	call   8010512c <memcmp>
80109c83:	83 c4 10             	add    $0x10,%esp
80109c86:	85 c0                	test   %eax,%eax
80109c88:	74 43                	je     80109ccd <ipv4_proc+0x82>
    ip_id = ipv4_p->id;
80109c8a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109c8d:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109c91:	0f b7 c0             	movzwl %ax,%eax
80109c94:	a3 08 f5 10 80       	mov    %eax,0x8010f508
      if(ipv4_p->protocol == IPV4_TYPE_ICMP){
80109c99:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109c9c:	0f b6 40 09          	movzbl 0x9(%eax),%eax
80109ca0:	3c 01                	cmp    $0x1,%al
80109ca2:	75 10                	jne    80109cb4 <ipv4_proc+0x69>
        icmp_proc(buffer_addr);
80109ca4:	83 ec 0c             	sub    $0xc,%esp
80109ca7:	ff 75 08             	push   0x8(%ebp)
80109caa:	e8 a3 00 00 00       	call   80109d52 <icmp_proc>
80109caf:	83 c4 10             	add    $0x10,%esp
      }else if(ipv4_p->protocol == IPV4_TYPE_TCP){
        tcp_proc(buffer_addr);
      }
  }
}
80109cb2:	eb 19                	jmp    80109ccd <ipv4_proc+0x82>
      }else if(ipv4_p->protocol == IPV4_TYPE_TCP){
80109cb4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109cb7:	0f b6 40 09          	movzbl 0x9(%eax),%eax
80109cbb:	3c 06                	cmp    $0x6,%al
80109cbd:	75 0e                	jne    80109ccd <ipv4_proc+0x82>
        tcp_proc(buffer_addr);
80109cbf:	83 ec 0c             	sub    $0xc,%esp
80109cc2:	ff 75 08             	push   0x8(%ebp)
80109cc5:	e8 b3 03 00 00       	call   8010a07d <tcp_proc>
80109cca:	83 c4 10             	add    $0x10,%esp
}
80109ccd:	90                   	nop
80109cce:	c9                   	leave
80109ccf:	c3                   	ret

80109cd0 <ipv4_chksum>:

ushort ipv4_chksum(uint ipv4_addr){
80109cd0:	55                   	push   %ebp
80109cd1:	89 e5                	mov    %esp,%ebp
80109cd3:	83 ec 10             	sub    $0x10,%esp
  uchar* bin = (uchar *)ipv4_addr;
80109cd6:	8b 45 08             	mov    0x8(%ebp),%eax
80109cd9:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uchar len = (bin[0]&0xF)*2;
80109cdc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109cdf:	0f b6 00             	movzbl (%eax),%eax
80109ce2:	83 e0 0f             	and    $0xf,%eax
80109ce5:	01 c0                	add    %eax,%eax
80109ce7:	88 45 f3             	mov    %al,-0xd(%ebp)
  uint chk_sum = 0;
80109cea:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  for(int i=0;i<len;i++){
80109cf1:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80109cf8:	eb 48                	jmp    80109d42 <ipv4_chksum+0x72>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
80109cfa:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109cfd:	01 c0                	add    %eax,%eax
80109cff:	89 c2                	mov    %eax,%edx
80109d01:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d04:	01 d0                	add    %edx,%eax
80109d06:	0f b6 00             	movzbl (%eax),%eax
80109d09:	0f b6 c0             	movzbl %al,%eax
80109d0c:	c1 e0 08             	shl    $0x8,%eax
80109d0f:	89 c2                	mov    %eax,%edx
80109d11:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109d14:	01 c0                	add    %eax,%eax
80109d16:	8d 48 01             	lea    0x1(%eax),%ecx
80109d19:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d1c:	01 c8                	add    %ecx,%eax
80109d1e:	0f b6 00             	movzbl (%eax),%eax
80109d21:	0f b6 c0             	movzbl %al,%eax
80109d24:	01 d0                	add    %edx,%eax
80109d26:	01 45 fc             	add    %eax,-0x4(%ebp)
    if(chk_sum > 0xFFFF){
80109d29:	81 7d fc ff ff 00 00 	cmpl   $0xffff,-0x4(%ebp)
80109d30:	76 0c                	jbe    80109d3e <ipv4_chksum+0x6e>
      chk_sum = (chk_sum&0xFFFF)+1;
80109d32:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109d35:	0f b7 c0             	movzwl %ax,%eax
80109d38:	83 c0 01             	add    $0x1,%eax
80109d3b:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(int i=0;i<len;i++){
80109d3e:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80109d42:	0f b6 45 f3          	movzbl -0xd(%ebp),%eax
80109d46:	39 45 f8             	cmp    %eax,-0x8(%ebp)
80109d49:	7c af                	jl     80109cfa <ipv4_chksum+0x2a>
    }
  }
  return ~(chk_sum);
80109d4b:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109d4e:	f7 d0                	not    %eax
}
80109d50:	c9                   	leave
80109d51:	c3                   	ret

80109d52 <icmp_proc>:
#include "eth.h"

extern uchar mac_addr[6];
extern uchar my_ip[4];
extern ushort send_id;
void icmp_proc(uint buffer_addr){
80109d52:	55                   	push   %ebp
80109d53:	89 e5                	mov    %esp,%ebp
80109d55:	83 ec 18             	sub    $0x18,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr+sizeof(struct eth_pkt));
80109d58:	8b 45 08             	mov    0x8(%ebp),%eax
80109d5b:	83 c0 0e             	add    $0xe,%eax
80109d5e:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct icmp_echo_pkt *icmp_p = (struct icmp_echo_pkt *)((uint)ipv4_p + (ipv4_p->ver&0xF)*4);
80109d61:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d64:	0f b6 00             	movzbl (%eax),%eax
80109d67:	0f b6 c0             	movzbl %al,%eax
80109d6a:	83 e0 0f             	and    $0xf,%eax
80109d6d:	c1 e0 02             	shl    $0x2,%eax
80109d70:	89 c2                	mov    %eax,%edx
80109d72:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d75:	01 d0                	add    %edx,%eax
80109d77:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(icmp_p->code == 0){
80109d7a:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109d7d:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80109d81:	84 c0                	test   %al,%al
80109d83:	75 4f                	jne    80109dd4 <icmp_proc+0x82>
    if(icmp_p->type == ICMP_TYPE_ECHO_REQUEST){
80109d85:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109d88:	0f b6 00             	movzbl (%eax),%eax
80109d8b:	3c 08                	cmp    $0x8,%al
80109d8d:	75 45                	jne    80109dd4 <icmp_proc+0x82>
      uint send_addr = (uint)kalloc();
80109d8f:	e8 f6 8e ff ff       	call   80102c8a <kalloc>
80109d94:	89 45 ec             	mov    %eax,-0x14(%ebp)
      uint send_size = 0;
80109d97:	c7 45 e8 00 00 00 00 	movl   $0x0,-0x18(%ebp)
      icmp_reply_pkt_create(buffer_addr,send_addr,&send_size);
80109d9e:	83 ec 04             	sub    $0x4,%esp
80109da1:	8d 45 e8             	lea    -0x18(%ebp),%eax
80109da4:	50                   	push   %eax
80109da5:	ff 75 ec             	push   -0x14(%ebp)
80109da8:	ff 75 08             	push   0x8(%ebp)
80109dab:	e8 78 00 00 00       	call   80109e28 <icmp_reply_pkt_create>
80109db0:	83 c4 10             	add    $0x10,%esp
      i8254_send(send_addr,send_size);
80109db3:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109db6:	83 ec 08             	sub    $0x8,%esp
80109db9:	50                   	push   %eax
80109dba:	ff 75 ec             	push   -0x14(%ebp)
80109dbd:	e8 ad f4 ff ff       	call   8010926f <i8254_send>
80109dc2:	83 c4 10             	add    $0x10,%esp
      kfree((char *)send_addr);
80109dc5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109dc8:	83 ec 0c             	sub    $0xc,%esp
80109dcb:	50                   	push   %eax
80109dcc:	e8 1f 8e ff ff       	call   80102bf0 <kfree>
80109dd1:	83 c4 10             	add    $0x10,%esp
    }
  }
}
80109dd4:	90                   	nop
80109dd5:	c9                   	leave
80109dd6:	c3                   	ret

80109dd7 <icmp_proc_req>:

void icmp_proc_req(struct icmp_echo_pkt * icmp_p){
80109dd7:	55                   	push   %ebp
80109dd8:	89 e5                	mov    %esp,%ebp
80109dda:	53                   	push   %ebx
80109ddb:	83 ec 04             	sub    $0x4,%esp
  cprintf("ICMP ID:0x%x SEQ NUM:0x%x\n",N2H_ushort(icmp_p->id),N2H_ushort(icmp_p->seq_num));
80109dde:	8b 45 08             	mov    0x8(%ebp),%eax
80109de1:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109de5:	0f b7 c0             	movzwl %ax,%eax
80109de8:	83 ec 0c             	sub    $0xc,%esp
80109deb:	50                   	push   %eax
80109dec:	e8 d3 fd ff ff       	call   80109bc4 <N2H_ushort>
80109df1:	83 c4 10             	add    $0x10,%esp
80109df4:	0f b7 d8             	movzwl %ax,%ebx
80109df7:	8b 45 08             	mov    0x8(%ebp),%eax
80109dfa:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109dfe:	0f b7 c0             	movzwl %ax,%eax
80109e01:	83 ec 0c             	sub    $0xc,%esp
80109e04:	50                   	push   %eax
80109e05:	e8 ba fd ff ff       	call   80109bc4 <N2H_ushort>
80109e0a:	83 c4 10             	add    $0x10,%esp
80109e0d:	0f b7 c0             	movzwl %ax,%eax
80109e10:	83 ec 04             	sub    $0x4,%esp
80109e13:	53                   	push   %ebx
80109e14:	50                   	push   %eax
80109e15:	68 83 c6 10 80       	push   $0x8010c683
80109e1a:	e8 d5 65 ff ff       	call   801003f4 <cprintf>
80109e1f:	83 c4 10             	add    $0x10,%esp
}
80109e22:	90                   	nop
80109e23:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80109e26:	c9                   	leave
80109e27:	c3                   	ret

80109e28 <icmp_reply_pkt_create>:

void icmp_reply_pkt_create(uint recv_addr,uint send_addr,uint *send_size){
80109e28:	55                   	push   %ebp
80109e29:	89 e5                	mov    %esp,%ebp
80109e2b:	83 ec 28             	sub    $0x28,%esp
  struct eth_pkt *eth_recv = (struct eth_pkt *)(recv_addr);
80109e2e:	8b 45 08             	mov    0x8(%ebp),%eax
80109e31:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct ipv4_pkt *ipv4_recv = (struct ipv4_pkt *)(recv_addr+sizeof(struct eth_pkt));
80109e34:	8b 45 08             	mov    0x8(%ebp),%eax
80109e37:	83 c0 0e             	add    $0xe,%eax
80109e3a:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct icmp_echo_pkt *icmp_recv = (struct icmp_echo_pkt *)((uint)ipv4_recv+(ipv4_recv->ver&0xF)*4);
80109e3d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109e40:	0f b6 00             	movzbl (%eax),%eax
80109e43:	0f b6 c0             	movzbl %al,%eax
80109e46:	83 e0 0f             	and    $0xf,%eax
80109e49:	c1 e0 02             	shl    $0x2,%eax
80109e4c:	89 c2                	mov    %eax,%edx
80109e4e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109e51:	01 d0                	add    %edx,%eax
80109e53:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct eth_pkt *eth_send = (struct eth_pkt *)(send_addr);
80109e56:	8b 45 0c             	mov    0xc(%ebp),%eax
80109e59:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct ipv4_pkt *ipv4_send = (struct ipv4_pkt *)(send_addr+sizeof(struct eth_pkt));
80109e5c:	8b 45 0c             	mov    0xc(%ebp),%eax
80109e5f:	83 c0 0e             	add    $0xe,%eax
80109e62:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct icmp_echo_pkt *icmp_send = (struct icmp_echo_pkt *)((uint)ipv4_send+sizeof(struct ipv4_pkt));
80109e65:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109e68:	83 c0 14             	add    $0x14,%eax
80109e6b:	89 45 e0             	mov    %eax,-0x20(%ebp)
  
  *send_size = sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct icmp_echo_pkt);
80109e6e:	8b 45 10             	mov    0x10(%ebp),%eax
80109e71:	c7 00 62 00 00 00    	movl   $0x62,(%eax)
  memmove(eth_send->dst_mac,eth_recv->src_mac,6);
80109e77:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109e7a:	8d 50 06             	lea    0x6(%eax),%edx
80109e7d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109e80:	83 ec 04             	sub    $0x4,%esp
80109e83:	6a 06                	push   $0x6
80109e85:	52                   	push   %edx
80109e86:	50                   	push   %eax
80109e87:	e8 f8 b2 ff ff       	call   80105184 <memmove>
80109e8c:	83 c4 10             	add    $0x10,%esp
  memmove(eth_send->src_mac,mac_addr,6);
80109e8f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109e92:	83 c0 06             	add    $0x6,%eax
80109e95:	83 ec 04             	sub    $0x4,%esp
80109e98:	6a 06                	push   $0x6
80109e9a:	68 c0 9f 11 80       	push   $0x80119fc0
80109e9f:	50                   	push   %eax
80109ea0:	e8 df b2 ff ff       	call   80105184 <memmove>
80109ea5:	83 c4 10             	add    $0x10,%esp
  eth_send->type[0] = 0x08;
80109ea8:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109eab:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  eth_send->type[1] = 0x00;
80109eaf:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109eb2:	c6 40 0d 00          	movb   $0x0,0xd(%eax)

  ipv4_send->ver = ((0x4)<<4)+((sizeof(struct ipv4_pkt)/4)&0xF);
80109eb6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109eb9:	c6 00 45             	movb   $0x45,(%eax)
  ipv4_send->srv_type = 0;
80109ebc:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109ebf:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  ipv4_send->total_len = H2N_ushort(sizeof(struct ipv4_pkt) + sizeof(struct icmp_echo_pkt));
80109ec3:	83 ec 0c             	sub    $0xc,%esp
80109ec6:	6a 54                	push   $0x54
80109ec8:	e8 0e fd ff ff       	call   80109bdb <H2N_ushort>
80109ecd:	83 c4 10             	add    $0x10,%esp
80109ed0:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109ed3:	66 89 42 02          	mov    %ax,0x2(%edx)
  ipv4_send->id = send_id;
80109ed7:	0f b7 15 a0 a2 11 80 	movzwl 0x8011a2a0,%edx
80109ede:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109ee1:	66 89 50 04          	mov    %dx,0x4(%eax)
  send_id++;
80109ee5:	0f b7 05 a0 a2 11 80 	movzwl 0x8011a2a0,%eax
80109eec:	83 c0 01             	add    $0x1,%eax
80109eef:	66 a3 a0 a2 11 80    	mov    %ax,0x8011a2a0
  ipv4_send->fragment = H2N_ushort(0x4000);
80109ef5:	83 ec 0c             	sub    $0xc,%esp
80109ef8:	68 00 40 00 00       	push   $0x4000
80109efd:	e8 d9 fc ff ff       	call   80109bdb <H2N_ushort>
80109f02:	83 c4 10             	add    $0x10,%esp
80109f05:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109f08:	66 89 42 06          	mov    %ax,0x6(%edx)
  ipv4_send->ttl = 255;
80109f0c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f0f:	c6 40 08 ff          	movb   $0xff,0x8(%eax)
  ipv4_send->protocol = 0x1;
80109f13:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f16:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  memmove(ipv4_send->src_ip,my_ip,4);
80109f1a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f1d:	83 c0 0c             	add    $0xc,%eax
80109f20:	83 ec 04             	sub    $0x4,%esp
80109f23:	6a 04                	push   $0x4
80109f25:	68 04 f5 10 80       	push   $0x8010f504
80109f2a:	50                   	push   %eax
80109f2b:	e8 54 b2 ff ff       	call   80105184 <memmove>
80109f30:	83 c4 10             	add    $0x10,%esp
  memmove(ipv4_send->dst_ip,ipv4_recv->src_ip,4);
80109f33:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109f36:	8d 50 0c             	lea    0xc(%eax),%edx
80109f39:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f3c:	83 c0 10             	add    $0x10,%eax
80109f3f:	83 ec 04             	sub    $0x4,%esp
80109f42:	6a 04                	push   $0x4
80109f44:	52                   	push   %edx
80109f45:	50                   	push   %eax
80109f46:	e8 39 b2 ff ff       	call   80105184 <memmove>
80109f4b:	83 c4 10             	add    $0x10,%esp
  ipv4_send->chk_sum = 0;
80109f4e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f51:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
  ipv4_send->chk_sum = H2N_ushort(ipv4_chksum((uint)ipv4_send));
80109f57:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f5a:	83 ec 0c             	sub    $0xc,%esp
80109f5d:	50                   	push   %eax
80109f5e:	e8 6d fd ff ff       	call   80109cd0 <ipv4_chksum>
80109f63:	83 c4 10             	add    $0x10,%esp
80109f66:	0f b7 c0             	movzwl %ax,%eax
80109f69:	83 ec 0c             	sub    $0xc,%esp
80109f6c:	50                   	push   %eax
80109f6d:	e8 69 fc ff ff       	call   80109bdb <H2N_ushort>
80109f72:	83 c4 10             	add    $0x10,%esp
80109f75:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109f78:	66 89 42 0a          	mov    %ax,0xa(%edx)

  icmp_send->type = ICMP_TYPE_ECHO_REPLY;
80109f7c:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109f7f:	c6 00 00             	movb   $0x0,(%eax)
  icmp_send->code = 0;
80109f82:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109f85:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  icmp_send->id = icmp_recv->id;
80109f89:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109f8c:	0f b7 50 04          	movzwl 0x4(%eax),%edx
80109f90:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109f93:	66 89 50 04          	mov    %dx,0x4(%eax)
  icmp_send->seq_num = icmp_recv->seq_num;
80109f97:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109f9a:	0f b7 50 06          	movzwl 0x6(%eax),%edx
80109f9e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fa1:	66 89 50 06          	mov    %dx,0x6(%eax)
  memmove(icmp_send->time_stamp,icmp_recv->time_stamp,8);
80109fa5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109fa8:	8d 50 08             	lea    0x8(%eax),%edx
80109fab:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fae:	83 c0 08             	add    $0x8,%eax
80109fb1:	83 ec 04             	sub    $0x4,%esp
80109fb4:	6a 08                	push   $0x8
80109fb6:	52                   	push   %edx
80109fb7:	50                   	push   %eax
80109fb8:	e8 c7 b1 ff ff       	call   80105184 <memmove>
80109fbd:	83 c4 10             	add    $0x10,%esp
  memmove(icmp_send->data,icmp_recv->data,48);
80109fc0:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109fc3:	8d 50 10             	lea    0x10(%eax),%edx
80109fc6:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fc9:	83 c0 10             	add    $0x10,%eax
80109fcc:	83 ec 04             	sub    $0x4,%esp
80109fcf:	6a 30                	push   $0x30
80109fd1:	52                   	push   %edx
80109fd2:	50                   	push   %eax
80109fd3:	e8 ac b1 ff ff       	call   80105184 <memmove>
80109fd8:	83 c4 10             	add    $0x10,%esp
  icmp_send->chk_sum = 0;
80109fdb:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fde:	66 c7 40 02 00 00    	movw   $0x0,0x2(%eax)
  icmp_send->chk_sum = H2N_ushort(icmp_chksum((uint)icmp_send));
80109fe4:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fe7:	83 ec 0c             	sub    $0xc,%esp
80109fea:	50                   	push   %eax
80109feb:	e8 1c 00 00 00       	call   8010a00c <icmp_chksum>
80109ff0:	83 c4 10             	add    $0x10,%esp
80109ff3:	0f b7 c0             	movzwl %ax,%eax
80109ff6:	83 ec 0c             	sub    $0xc,%esp
80109ff9:	50                   	push   %eax
80109ffa:	e8 dc fb ff ff       	call   80109bdb <H2N_ushort>
80109fff:	83 c4 10             	add    $0x10,%esp
8010a002:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a005:	66 89 42 02          	mov    %ax,0x2(%edx)
}
8010a009:	90                   	nop
8010a00a:	c9                   	leave
8010a00b:	c3                   	ret

8010a00c <icmp_chksum>:

ushort icmp_chksum(uint icmp_addr){
8010a00c:	55                   	push   %ebp
8010a00d:	89 e5                	mov    %esp,%ebp
8010a00f:	83 ec 10             	sub    $0x10,%esp
  uchar* bin = (uchar *)icmp_addr;
8010a012:	8b 45 08             	mov    0x8(%ebp),%eax
8010a015:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint chk_sum = 0;
8010a018:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  for(int i=0;i<32;i++){
8010a01f:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
8010a026:	eb 48                	jmp    8010a070 <icmp_chksum+0x64>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a028:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010a02b:	01 c0                	add    %eax,%eax
8010a02d:	89 c2                	mov    %eax,%edx
8010a02f:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a032:	01 d0                	add    %edx,%eax
8010a034:	0f b6 00             	movzbl (%eax),%eax
8010a037:	0f b6 c0             	movzbl %al,%eax
8010a03a:	c1 e0 08             	shl    $0x8,%eax
8010a03d:	89 c2                	mov    %eax,%edx
8010a03f:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010a042:	01 c0                	add    %eax,%eax
8010a044:	8d 48 01             	lea    0x1(%eax),%ecx
8010a047:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a04a:	01 c8                	add    %ecx,%eax
8010a04c:	0f b6 00             	movzbl (%eax),%eax
8010a04f:	0f b6 c0             	movzbl %al,%eax
8010a052:	01 d0                	add    %edx,%eax
8010a054:	01 45 fc             	add    %eax,-0x4(%ebp)
    if(chk_sum > 0xFFFF){
8010a057:	81 7d fc ff ff 00 00 	cmpl   $0xffff,-0x4(%ebp)
8010a05e:	76 0c                	jbe    8010a06c <icmp_chksum+0x60>
      chk_sum = (chk_sum&0xFFFF)+1;
8010a060:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010a063:	0f b7 c0             	movzwl %ax,%eax
8010a066:	83 c0 01             	add    $0x1,%eax
8010a069:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(int i=0;i<32;i++){
8010a06c:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
8010a070:	83 7d f8 1f          	cmpl   $0x1f,-0x8(%ebp)
8010a074:	7e b2                	jle    8010a028 <icmp_chksum+0x1c>
    }
  }
  return ~(chk_sum);
8010a076:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010a079:	f7 d0                	not    %eax
}
8010a07b:	c9                   	leave
8010a07c:	c3                   	ret

8010a07d <tcp_proc>:
extern ushort send_id;
extern uchar mac_addr[6];
extern uchar my_ip[4];
int fin_flag = 0;

void tcp_proc(uint buffer_addr){
8010a07d:	55                   	push   %ebp
8010a07e:	89 e5                	mov    %esp,%ebp
8010a080:	83 ec 38             	sub    $0x38,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr + sizeof(struct eth_pkt));
8010a083:	8b 45 08             	mov    0x8(%ebp),%eax
8010a086:	83 c0 0e             	add    $0xe,%eax
8010a089:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct tcp_pkt *tcp_p = (struct tcp_pkt *)((uint)ipv4_p + (ipv4_p->ver&0xF)*4);
8010a08c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a08f:	0f b6 00             	movzbl (%eax),%eax
8010a092:	0f b6 c0             	movzbl %al,%eax
8010a095:	83 e0 0f             	and    $0xf,%eax
8010a098:	c1 e0 02             	shl    $0x2,%eax
8010a09b:	89 c2                	mov    %eax,%edx
8010a09d:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a0a0:	01 d0                	add    %edx,%eax
8010a0a2:	89 45 f0             	mov    %eax,-0x10(%ebp)
  char *payload = (char *)((uint)tcp_p + 20);
8010a0a5:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a0a8:	83 c0 14             	add    $0x14,%eax
8010a0ab:	89 45 ec             	mov    %eax,-0x14(%ebp)
  uint send_addr = (uint)kalloc();
8010a0ae:	e8 d7 8b ff ff       	call   80102c8a <kalloc>
8010a0b3:	89 45 e8             	mov    %eax,-0x18(%ebp)
  uint send_size = 0;
8010a0b6:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
  if(tcp_p->code_bits[1]&TCP_CODEBITS_SYN){
8010a0bd:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a0c0:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010a0c4:	0f b6 c0             	movzbl %al,%eax
8010a0c7:	83 e0 02             	and    $0x2,%eax
8010a0ca:	85 c0                	test   %eax,%eax
8010a0cc:	74 3d                	je     8010a10b <tcp_proc+0x8e>
    tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK | TCP_CODEBITS_SYN,0);
8010a0ce:	83 ec 0c             	sub    $0xc,%esp
8010a0d1:	6a 00                	push   $0x0
8010a0d3:	6a 12                	push   $0x12
8010a0d5:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a0d8:	50                   	push   %eax
8010a0d9:	ff 75 e8             	push   -0x18(%ebp)
8010a0dc:	ff 75 08             	push   0x8(%ebp)
8010a0df:	e8 a2 01 00 00       	call   8010a286 <tcp_pkt_create>
8010a0e4:	83 c4 20             	add    $0x20,%esp
    i8254_send(send_addr,send_size);
8010a0e7:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a0ea:	83 ec 08             	sub    $0x8,%esp
8010a0ed:	50                   	push   %eax
8010a0ee:	ff 75 e8             	push   -0x18(%ebp)
8010a0f1:	e8 79 f1 ff ff       	call   8010926f <i8254_send>
8010a0f6:	83 c4 10             	add    $0x10,%esp
    seq_num++;
8010a0f9:	a1 a4 a2 11 80       	mov    0x8011a2a4,%eax
8010a0fe:	83 c0 01             	add    $0x1,%eax
8010a101:	a3 a4 a2 11 80       	mov    %eax,0x8011a2a4
8010a106:	e9 69 01 00 00       	jmp    8010a274 <tcp_proc+0x1f7>
  }else if(tcp_p->code_bits[1] == (TCP_CODEBITS_PSH | TCP_CODEBITS_ACK)){
8010a10b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a10e:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010a112:	3c 18                	cmp    $0x18,%al
8010a114:	0f 85 10 01 00 00    	jne    8010a22a <tcp_proc+0x1ad>
    if(memcmp(payload,"GET",3)){
8010a11a:	83 ec 04             	sub    $0x4,%esp
8010a11d:	6a 03                	push   $0x3
8010a11f:	68 9e c6 10 80       	push   $0x8010c69e
8010a124:	ff 75 ec             	push   -0x14(%ebp)
8010a127:	e8 00 b0 ff ff       	call   8010512c <memcmp>
8010a12c:	83 c4 10             	add    $0x10,%esp
8010a12f:	85 c0                	test   %eax,%eax
8010a131:	74 74                	je     8010a1a7 <tcp_proc+0x12a>
      cprintf("ACK PSH\n");
8010a133:	83 ec 0c             	sub    $0xc,%esp
8010a136:	68 a2 c6 10 80       	push   $0x8010c6a2
8010a13b:	e8 b4 62 ff ff       	call   801003f4 <cprintf>
8010a140:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK,0);
8010a143:	83 ec 0c             	sub    $0xc,%esp
8010a146:	6a 00                	push   $0x0
8010a148:	6a 10                	push   $0x10
8010a14a:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a14d:	50                   	push   %eax
8010a14e:	ff 75 e8             	push   -0x18(%ebp)
8010a151:	ff 75 08             	push   0x8(%ebp)
8010a154:	e8 2d 01 00 00       	call   8010a286 <tcp_pkt_create>
8010a159:	83 c4 20             	add    $0x20,%esp
      i8254_send(send_addr,send_size);
8010a15c:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a15f:	83 ec 08             	sub    $0x8,%esp
8010a162:	50                   	push   %eax
8010a163:	ff 75 e8             	push   -0x18(%ebp)
8010a166:	e8 04 f1 ff ff       	call   8010926f <i8254_send>
8010a16b:	83 c4 10             	add    $0x10,%esp
      uint send_payload = (send_addr + sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt));
8010a16e:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a171:	83 c0 36             	add    $0x36,%eax
8010a174:	89 45 e0             	mov    %eax,-0x20(%ebp)
      uint payload_size;
      http_proc(0,0,send_payload,&payload_size);
8010a177:	8d 45 d8             	lea    -0x28(%ebp),%eax
8010a17a:	50                   	push   %eax
8010a17b:	ff 75 e0             	push   -0x20(%ebp)
8010a17e:	6a 00                	push   $0x0
8010a180:	6a 00                	push   $0x0
8010a182:	e8 5a 04 00 00       	call   8010a5e1 <http_proc>
8010a187:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,(TCP_CODEBITS_ACK|TCP_CODEBITS_PSH),payload_size);
8010a18a:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010a18d:	83 ec 0c             	sub    $0xc,%esp
8010a190:	50                   	push   %eax
8010a191:	6a 18                	push   $0x18
8010a193:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a196:	50                   	push   %eax
8010a197:	ff 75 e8             	push   -0x18(%ebp)
8010a19a:	ff 75 08             	push   0x8(%ebp)
8010a19d:	e8 e4 00 00 00       	call   8010a286 <tcp_pkt_create>
8010a1a2:	83 c4 20             	add    $0x20,%esp
8010a1a5:	eb 62                	jmp    8010a209 <tcp_proc+0x18c>
    }else{
     tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK,0);
8010a1a7:	83 ec 0c             	sub    $0xc,%esp
8010a1aa:	6a 00                	push   $0x0
8010a1ac:	6a 10                	push   $0x10
8010a1ae:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a1b1:	50                   	push   %eax
8010a1b2:	ff 75 e8             	push   -0x18(%ebp)
8010a1b5:	ff 75 08             	push   0x8(%ebp)
8010a1b8:	e8 c9 00 00 00       	call   8010a286 <tcp_pkt_create>
8010a1bd:	83 c4 20             	add    $0x20,%esp
     i8254_send(send_addr,send_size);
8010a1c0:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a1c3:	83 ec 08             	sub    $0x8,%esp
8010a1c6:	50                   	push   %eax
8010a1c7:	ff 75 e8             	push   -0x18(%ebp)
8010a1ca:	e8 a0 f0 ff ff       	call   8010926f <i8254_send>
8010a1cf:	83 c4 10             	add    $0x10,%esp
      uint send_payload = (send_addr + sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt));
8010a1d2:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a1d5:	83 c0 36             	add    $0x36,%eax
8010a1d8:	89 45 e4             	mov    %eax,-0x1c(%ebp)
      uint payload_size;
      http_proc(0,0,send_payload,&payload_size);
8010a1db:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a1de:	50                   	push   %eax
8010a1df:	ff 75 e4             	push   -0x1c(%ebp)
8010a1e2:	6a 00                	push   $0x0
8010a1e4:	6a 00                	push   $0x0
8010a1e6:	e8 f6 03 00 00       	call   8010a5e1 <http_proc>
8010a1eb:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,(TCP_CODEBITS_ACK|TCP_CODEBITS_PSH),payload_size);
8010a1ee:	8b 45 d4             	mov    -0x2c(%ebp),%eax
8010a1f1:	83 ec 0c             	sub    $0xc,%esp
8010a1f4:	50                   	push   %eax
8010a1f5:	6a 18                	push   $0x18
8010a1f7:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a1fa:	50                   	push   %eax
8010a1fb:	ff 75 e8             	push   -0x18(%ebp)
8010a1fe:	ff 75 08             	push   0x8(%ebp)
8010a201:	e8 80 00 00 00       	call   8010a286 <tcp_pkt_create>
8010a206:	83 c4 20             	add    $0x20,%esp
    }
    i8254_send(send_addr,send_size);
8010a209:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a20c:	83 ec 08             	sub    $0x8,%esp
8010a20f:	50                   	push   %eax
8010a210:	ff 75 e8             	push   -0x18(%ebp)
8010a213:	e8 57 f0 ff ff       	call   8010926f <i8254_send>
8010a218:	83 c4 10             	add    $0x10,%esp
    seq_num++;
8010a21b:	a1 a4 a2 11 80       	mov    0x8011a2a4,%eax
8010a220:	83 c0 01             	add    $0x1,%eax
8010a223:	a3 a4 a2 11 80       	mov    %eax,0x8011a2a4
8010a228:	eb 4a                	jmp    8010a274 <tcp_proc+0x1f7>
  }else if(tcp_p->code_bits[1] == TCP_CODEBITS_ACK){
8010a22a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a22d:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010a231:	3c 10                	cmp    $0x10,%al
8010a233:	75 3f                	jne    8010a274 <tcp_proc+0x1f7>
    if(fin_flag == 1){
8010a235:	a1 a8 a2 11 80       	mov    0x8011a2a8,%eax
8010a23a:	83 f8 01             	cmp    $0x1,%eax
8010a23d:	75 35                	jne    8010a274 <tcp_proc+0x1f7>
      tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_FIN,0);
8010a23f:	83 ec 0c             	sub    $0xc,%esp
8010a242:	6a 00                	push   $0x0
8010a244:	6a 01                	push   $0x1
8010a246:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a249:	50                   	push   %eax
8010a24a:	ff 75 e8             	push   -0x18(%ebp)
8010a24d:	ff 75 08             	push   0x8(%ebp)
8010a250:	e8 31 00 00 00       	call   8010a286 <tcp_pkt_create>
8010a255:	83 c4 20             	add    $0x20,%esp
      i8254_send(send_addr,send_size);
8010a258:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a25b:	83 ec 08             	sub    $0x8,%esp
8010a25e:	50                   	push   %eax
8010a25f:	ff 75 e8             	push   -0x18(%ebp)
8010a262:	e8 08 f0 ff ff       	call   8010926f <i8254_send>
8010a267:	83 c4 10             	add    $0x10,%esp
      fin_flag = 0;
8010a26a:	c7 05 a8 a2 11 80 00 	movl   $0x0,0x8011a2a8
8010a271:	00 00 00 
    }
  }
  kfree((char *)send_addr);
8010a274:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a277:	83 ec 0c             	sub    $0xc,%esp
8010a27a:	50                   	push   %eax
8010a27b:	e8 70 89 ff ff       	call   80102bf0 <kfree>
8010a280:	83 c4 10             	add    $0x10,%esp
}
8010a283:	90                   	nop
8010a284:	c9                   	leave
8010a285:	c3                   	ret

8010a286 <tcp_pkt_create>:

void tcp_pkt_create(uint recv_addr,uint send_addr,uint *send_size,uint pkt_type,uint payload_size){
8010a286:	55                   	push   %ebp
8010a287:	89 e5                	mov    %esp,%ebp
8010a289:	83 ec 28             	sub    $0x28,%esp
  struct eth_pkt *eth_recv = (struct eth_pkt *)(recv_addr);
8010a28c:	8b 45 08             	mov    0x8(%ebp),%eax
8010a28f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct ipv4_pkt *ipv4_recv = (struct ipv4_pkt *)(recv_addr+sizeof(struct eth_pkt));
8010a292:	8b 45 08             	mov    0x8(%ebp),%eax
8010a295:	83 c0 0e             	add    $0xe,%eax
8010a298:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct tcp_pkt *tcp_recv = (struct tcp_pkt *)((uint)ipv4_recv + (ipv4_recv->ver&0xF)*4);
8010a29b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a29e:	0f b6 00             	movzbl (%eax),%eax
8010a2a1:	0f b6 c0             	movzbl %al,%eax
8010a2a4:	83 e0 0f             	and    $0xf,%eax
8010a2a7:	c1 e0 02             	shl    $0x2,%eax
8010a2aa:	89 c2                	mov    %eax,%edx
8010a2ac:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a2af:	01 d0                	add    %edx,%eax
8010a2b1:	89 45 ec             	mov    %eax,-0x14(%ebp)

  struct eth_pkt *eth_send = (struct eth_pkt *)(send_addr);
8010a2b4:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a2b7:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct ipv4_pkt *ipv4_send = (struct ipv4_pkt *)(send_addr + sizeof(struct eth_pkt));
8010a2ba:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a2bd:	83 c0 0e             	add    $0xe,%eax
8010a2c0:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct tcp_pkt *tcp_send = (struct tcp_pkt *)((uint)ipv4_send + sizeof(struct ipv4_pkt));
8010a2c3:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a2c6:	83 c0 14             	add    $0x14,%eax
8010a2c9:	89 45 e0             	mov    %eax,-0x20(%ebp)

  *send_size = sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt) + payload_size;
8010a2cc:	8b 45 18             	mov    0x18(%ebp),%eax
8010a2cf:	8d 50 36             	lea    0x36(%eax),%edx
8010a2d2:	8b 45 10             	mov    0x10(%ebp),%eax
8010a2d5:	89 10                	mov    %edx,(%eax)

  memmove(eth_send->dst_mac,eth_recv->src_mac,6);
8010a2d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a2da:	8d 50 06             	lea    0x6(%eax),%edx
8010a2dd:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a2e0:	83 ec 04             	sub    $0x4,%esp
8010a2e3:	6a 06                	push   $0x6
8010a2e5:	52                   	push   %edx
8010a2e6:	50                   	push   %eax
8010a2e7:	e8 98 ae ff ff       	call   80105184 <memmove>
8010a2ec:	83 c4 10             	add    $0x10,%esp
  memmove(eth_send->src_mac,mac_addr,6);
8010a2ef:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a2f2:	83 c0 06             	add    $0x6,%eax
8010a2f5:	83 ec 04             	sub    $0x4,%esp
8010a2f8:	6a 06                	push   $0x6
8010a2fa:	68 c0 9f 11 80       	push   $0x80119fc0
8010a2ff:	50                   	push   %eax
8010a300:	e8 7f ae ff ff       	call   80105184 <memmove>
8010a305:	83 c4 10             	add    $0x10,%esp
  eth_send->type[0] = 0x08;
8010a308:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a30b:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  eth_send->type[1] = 0x00;
8010a30f:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a312:	c6 40 0d 00          	movb   $0x0,0xd(%eax)

  ipv4_send->ver = ((0x4)<<4)+((sizeof(struct ipv4_pkt)/4)&0xF);
8010a316:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a319:	c6 00 45             	movb   $0x45,(%eax)
  ipv4_send->srv_type = 0;
8010a31c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a31f:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  ipv4_send->total_len = H2N_ushort(sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt) + payload_size);
8010a323:	8b 45 18             	mov    0x18(%ebp),%eax
8010a326:	83 c0 28             	add    $0x28,%eax
8010a329:	0f b7 c0             	movzwl %ax,%eax
8010a32c:	83 ec 0c             	sub    $0xc,%esp
8010a32f:	50                   	push   %eax
8010a330:	e8 a6 f8 ff ff       	call   80109bdb <H2N_ushort>
8010a335:	83 c4 10             	add    $0x10,%esp
8010a338:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a33b:	66 89 42 02          	mov    %ax,0x2(%edx)
  ipv4_send->id = send_id;
8010a33f:	0f b7 15 a0 a2 11 80 	movzwl 0x8011a2a0,%edx
8010a346:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a349:	66 89 50 04          	mov    %dx,0x4(%eax)
  send_id++;
8010a34d:	0f b7 05 a0 a2 11 80 	movzwl 0x8011a2a0,%eax
8010a354:	83 c0 01             	add    $0x1,%eax
8010a357:	66 a3 a0 a2 11 80    	mov    %ax,0x8011a2a0
  ipv4_send->fragment = H2N_ushort(0x0000);
8010a35d:	83 ec 0c             	sub    $0xc,%esp
8010a360:	6a 00                	push   $0x0
8010a362:	e8 74 f8 ff ff       	call   80109bdb <H2N_ushort>
8010a367:	83 c4 10             	add    $0x10,%esp
8010a36a:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a36d:	66 89 42 06          	mov    %ax,0x6(%edx)
  ipv4_send->ttl = 255;
8010a371:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a374:	c6 40 08 ff          	movb   $0xff,0x8(%eax)
  ipv4_send->protocol = IPV4_TYPE_TCP;
8010a378:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a37b:	c6 40 09 06          	movb   $0x6,0x9(%eax)
  memmove(ipv4_send->src_ip,my_ip,4);
8010a37f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a382:	83 c0 0c             	add    $0xc,%eax
8010a385:	83 ec 04             	sub    $0x4,%esp
8010a388:	6a 04                	push   $0x4
8010a38a:	68 04 f5 10 80       	push   $0x8010f504
8010a38f:	50                   	push   %eax
8010a390:	e8 ef ad ff ff       	call   80105184 <memmove>
8010a395:	83 c4 10             	add    $0x10,%esp
  memmove(ipv4_send->dst_ip,ipv4_recv->src_ip,4);
8010a398:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a39b:	8d 50 0c             	lea    0xc(%eax),%edx
8010a39e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3a1:	83 c0 10             	add    $0x10,%eax
8010a3a4:	83 ec 04             	sub    $0x4,%esp
8010a3a7:	6a 04                	push   $0x4
8010a3a9:	52                   	push   %edx
8010a3aa:	50                   	push   %eax
8010a3ab:	e8 d4 ad ff ff       	call   80105184 <memmove>
8010a3b0:	83 c4 10             	add    $0x10,%esp
  ipv4_send->chk_sum = 0;
8010a3b3:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3b6:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
  ipv4_send->chk_sum = H2N_ushort(ipv4_chksum((uint)ipv4_send));
8010a3bc:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3bf:	83 ec 0c             	sub    $0xc,%esp
8010a3c2:	50                   	push   %eax
8010a3c3:	e8 08 f9 ff ff       	call   80109cd0 <ipv4_chksum>
8010a3c8:	83 c4 10             	add    $0x10,%esp
8010a3cb:	0f b7 c0             	movzwl %ax,%eax
8010a3ce:	83 ec 0c             	sub    $0xc,%esp
8010a3d1:	50                   	push   %eax
8010a3d2:	e8 04 f8 ff ff       	call   80109bdb <H2N_ushort>
8010a3d7:	83 c4 10             	add    $0x10,%esp
8010a3da:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a3dd:	66 89 42 0a          	mov    %ax,0xa(%edx)
  

  tcp_send->src_port = tcp_recv->dst_port;
8010a3e1:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a3e4:	0f b7 50 02          	movzwl 0x2(%eax),%edx
8010a3e8:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a3eb:	66 89 10             	mov    %dx,(%eax)
  tcp_send->dst_port = tcp_recv->src_port;
8010a3ee:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a3f1:	0f b7 10             	movzwl (%eax),%edx
8010a3f4:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a3f7:	66 89 50 02          	mov    %dx,0x2(%eax)
  tcp_send->seq_num = H2N_uint(seq_num);
8010a3fb:	a1 a4 a2 11 80       	mov    0x8011a2a4,%eax
8010a400:	83 ec 0c             	sub    $0xc,%esp
8010a403:	50                   	push   %eax
8010a404:	e8 e9 f7 ff ff       	call   80109bf2 <H2N_uint>
8010a409:	83 c4 10             	add    $0x10,%esp
8010a40c:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a40f:	89 42 04             	mov    %eax,0x4(%edx)
  tcp_send->ack_num = tcp_recv->seq_num + (1<<(8*3));
8010a412:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a415:	8b 40 04             	mov    0x4(%eax),%eax
8010a418:	8d 90 00 00 00 01    	lea    0x1000000(%eax),%edx
8010a41e:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a421:	89 50 08             	mov    %edx,0x8(%eax)

  tcp_send->code_bits[0] = 0;
8010a424:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a427:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
  tcp_send->code_bits[1] = 0;
8010a42b:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a42e:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
  tcp_send->code_bits[0] = 5<<4;
8010a432:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a435:	c6 40 0c 50          	movb   $0x50,0xc(%eax)
  tcp_send->code_bits[1] = pkt_type;
8010a439:	8b 45 14             	mov    0x14(%ebp),%eax
8010a43c:	89 c2                	mov    %eax,%edx
8010a43e:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a441:	88 50 0d             	mov    %dl,0xd(%eax)

  tcp_send->window = H2N_ushort(14480);
8010a444:	83 ec 0c             	sub    $0xc,%esp
8010a447:	68 90 38 00 00       	push   $0x3890
8010a44c:	e8 8a f7 ff ff       	call   80109bdb <H2N_ushort>
8010a451:	83 c4 10             	add    $0x10,%esp
8010a454:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a457:	66 89 42 0e          	mov    %ax,0xe(%edx)
  tcp_send->urgent_ptr = 0;
8010a45b:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a45e:	66 c7 40 12 00 00    	movw   $0x0,0x12(%eax)
  tcp_send->chk_sum = 0;
8010a464:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a467:	66 c7 40 10 00 00    	movw   $0x0,0x10(%eax)

  tcp_send->chk_sum = H2N_ushort(tcp_chksum((uint)(ipv4_send))+8);
8010a46d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a470:	83 ec 0c             	sub    $0xc,%esp
8010a473:	50                   	push   %eax
8010a474:	e8 1f 00 00 00       	call   8010a498 <tcp_chksum>
8010a479:	83 c4 10             	add    $0x10,%esp
8010a47c:	83 c0 08             	add    $0x8,%eax
8010a47f:	0f b7 c0             	movzwl %ax,%eax
8010a482:	83 ec 0c             	sub    $0xc,%esp
8010a485:	50                   	push   %eax
8010a486:	e8 50 f7 ff ff       	call   80109bdb <H2N_ushort>
8010a48b:	83 c4 10             	add    $0x10,%esp
8010a48e:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a491:	66 89 42 10          	mov    %ax,0x10(%edx)


}
8010a495:	90                   	nop
8010a496:	c9                   	leave
8010a497:	c3                   	ret

8010a498 <tcp_chksum>:

ushort tcp_chksum(uint tcp_addr){
8010a498:	55                   	push   %ebp
8010a499:	89 e5                	mov    %esp,%ebp
8010a49b:	83 ec 38             	sub    $0x38,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(tcp_addr);
8010a49e:	8b 45 08             	mov    0x8(%ebp),%eax
8010a4a1:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct tcp_pkt *tcp_p = (struct tcp_pkt *)((uint)ipv4_p + sizeof(struct ipv4_pkt));
8010a4a4:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a4a7:	83 c0 14             	add    $0x14,%eax
8010a4aa:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct tcp_dummy tcp_dummy;
  
  memmove(tcp_dummy.src_ip,my_ip,4);
8010a4ad:	83 ec 04             	sub    $0x4,%esp
8010a4b0:	6a 04                	push   $0x4
8010a4b2:	68 04 f5 10 80       	push   $0x8010f504
8010a4b7:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a4ba:	50                   	push   %eax
8010a4bb:	e8 c4 ac ff ff       	call   80105184 <memmove>
8010a4c0:	83 c4 10             	add    $0x10,%esp
  memmove(tcp_dummy.dst_ip,ipv4_p->src_ip,4);
8010a4c3:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a4c6:	83 c0 0c             	add    $0xc,%eax
8010a4c9:	83 ec 04             	sub    $0x4,%esp
8010a4cc:	6a 04                	push   $0x4
8010a4ce:	50                   	push   %eax
8010a4cf:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a4d2:	83 c0 04             	add    $0x4,%eax
8010a4d5:	50                   	push   %eax
8010a4d6:	e8 a9 ac ff ff       	call   80105184 <memmove>
8010a4db:	83 c4 10             	add    $0x10,%esp
  tcp_dummy.padding = 0;
8010a4de:	c6 45 dc 00          	movb   $0x0,-0x24(%ebp)
  tcp_dummy.protocol = IPV4_TYPE_TCP;
8010a4e2:	c6 45 dd 06          	movb   $0x6,-0x23(%ebp)
  tcp_dummy.tcp_len = H2N_ushort(N2H_ushort(ipv4_p->total_len) - sizeof(struct ipv4_pkt));
8010a4e6:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a4e9:	0f b7 40 02          	movzwl 0x2(%eax),%eax
8010a4ed:	0f b7 c0             	movzwl %ax,%eax
8010a4f0:	83 ec 0c             	sub    $0xc,%esp
8010a4f3:	50                   	push   %eax
8010a4f4:	e8 cb f6 ff ff       	call   80109bc4 <N2H_ushort>
8010a4f9:	83 c4 10             	add    $0x10,%esp
8010a4fc:	83 e8 14             	sub    $0x14,%eax
8010a4ff:	0f b7 c0             	movzwl %ax,%eax
8010a502:	83 ec 0c             	sub    $0xc,%esp
8010a505:	50                   	push   %eax
8010a506:	e8 d0 f6 ff ff       	call   80109bdb <H2N_ushort>
8010a50b:	83 c4 10             	add    $0x10,%esp
8010a50e:	66 89 45 de          	mov    %ax,-0x22(%ebp)
  uint chk_sum = 0;
8010a512:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  uchar *bin = (uchar *)(&tcp_dummy);
8010a519:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a51c:	89 45 e0             	mov    %eax,-0x20(%ebp)
  for(int i=0;i<6;i++){
8010a51f:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
8010a526:	eb 33                	jmp    8010a55b <tcp_chksum+0xc3>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a528:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a52b:	01 c0                	add    %eax,%eax
8010a52d:	89 c2                	mov    %eax,%edx
8010a52f:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a532:	01 d0                	add    %edx,%eax
8010a534:	0f b6 00             	movzbl (%eax),%eax
8010a537:	0f b6 c0             	movzbl %al,%eax
8010a53a:	c1 e0 08             	shl    $0x8,%eax
8010a53d:	89 c2                	mov    %eax,%edx
8010a53f:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a542:	01 c0                	add    %eax,%eax
8010a544:	8d 48 01             	lea    0x1(%eax),%ecx
8010a547:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a54a:	01 c8                	add    %ecx,%eax
8010a54c:	0f b6 00             	movzbl (%eax),%eax
8010a54f:	0f b6 c0             	movzbl %al,%eax
8010a552:	01 d0                	add    %edx,%eax
8010a554:	01 45 f4             	add    %eax,-0xc(%ebp)
  for(int i=0;i<6;i++){
8010a557:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
8010a55b:	83 7d f0 05          	cmpl   $0x5,-0x10(%ebp)
8010a55f:	7e c7                	jle    8010a528 <tcp_chksum+0x90>
  }

  bin = (uchar *)(tcp_p);
8010a561:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a564:	89 45 e0             	mov    %eax,-0x20(%ebp)
  for(int i=0;i<(N2H_ushort(tcp_dummy.tcp_len)/2);i++){
8010a567:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
8010a56e:	eb 33                	jmp    8010a5a3 <tcp_chksum+0x10b>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a570:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a573:	01 c0                	add    %eax,%eax
8010a575:	89 c2                	mov    %eax,%edx
8010a577:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a57a:	01 d0                	add    %edx,%eax
8010a57c:	0f b6 00             	movzbl (%eax),%eax
8010a57f:	0f b6 c0             	movzbl %al,%eax
8010a582:	c1 e0 08             	shl    $0x8,%eax
8010a585:	89 c2                	mov    %eax,%edx
8010a587:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a58a:	01 c0                	add    %eax,%eax
8010a58c:	8d 48 01             	lea    0x1(%eax),%ecx
8010a58f:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a592:	01 c8                	add    %ecx,%eax
8010a594:	0f b6 00             	movzbl (%eax),%eax
8010a597:	0f b6 c0             	movzbl %al,%eax
8010a59a:	01 d0                	add    %edx,%eax
8010a59c:	01 45 f4             	add    %eax,-0xc(%ebp)
  for(int i=0;i<(N2H_ushort(tcp_dummy.tcp_len)/2);i++){
8010a59f:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
8010a5a3:	0f b7 45 de          	movzwl -0x22(%ebp),%eax
8010a5a7:	0f b7 c0             	movzwl %ax,%eax
8010a5aa:	83 ec 0c             	sub    $0xc,%esp
8010a5ad:	50                   	push   %eax
8010a5ae:	e8 11 f6 ff ff       	call   80109bc4 <N2H_ushort>
8010a5b3:	83 c4 10             	add    $0x10,%esp
8010a5b6:	66 d1 e8             	shr    $1,%ax
8010a5b9:	0f b7 c0             	movzwl %ax,%eax
8010a5bc:	39 45 ec             	cmp    %eax,-0x14(%ebp)
8010a5bf:	7c af                	jl     8010a570 <tcp_chksum+0xd8>
  }
  chk_sum += (chk_sum>>8*2);
8010a5c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a5c4:	c1 e8 10             	shr    $0x10,%eax
8010a5c7:	01 45 f4             	add    %eax,-0xc(%ebp)
  return ~(chk_sum);
8010a5ca:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a5cd:	f7 d0                	not    %eax
}
8010a5cf:	c9                   	leave
8010a5d0:	c3                   	ret

8010a5d1 <tcp_fin>:

void tcp_fin(){
8010a5d1:	55                   	push   %ebp
8010a5d2:	89 e5                	mov    %esp,%ebp
  fin_flag =1;
8010a5d4:	c7 05 a8 a2 11 80 01 	movl   $0x1,0x8011a2a8
8010a5db:	00 00 00 
}
8010a5de:	90                   	nop
8010a5df:	5d                   	pop    %ebp
8010a5e0:	c3                   	ret

8010a5e1 <http_proc>:
#include "defs.h"
#include "types.h"
#include "tcp.h"


void http_proc(uint recv, uint recv_size, uint send, uint *send_size){
8010a5e1:	55                   	push   %ebp
8010a5e2:	89 e5                	mov    %esp,%ebp
8010a5e4:	83 ec 18             	sub    $0x18,%esp
  int len;
  len = http_strcpy((char *)send,"HTTP/1.0 200 OK \r\n",0);
8010a5e7:	8b 45 10             	mov    0x10(%ebp),%eax
8010a5ea:	83 ec 04             	sub    $0x4,%esp
8010a5ed:	6a 00                	push   $0x0
8010a5ef:	68 ab c6 10 80       	push   $0x8010c6ab
8010a5f4:	50                   	push   %eax
8010a5f5:	e8 65 00 00 00       	call   8010a65f <http_strcpy>
8010a5fa:	83 c4 10             	add    $0x10,%esp
8010a5fd:	89 45 f4             	mov    %eax,-0xc(%ebp)
  len += http_strcpy((char *)send,"Content-Type: text/html \r\n",len);
8010a600:	8b 45 10             	mov    0x10(%ebp),%eax
8010a603:	83 ec 04             	sub    $0x4,%esp
8010a606:	ff 75 f4             	push   -0xc(%ebp)
8010a609:	68 be c6 10 80       	push   $0x8010c6be
8010a60e:	50                   	push   %eax
8010a60f:	e8 4b 00 00 00       	call   8010a65f <http_strcpy>
8010a614:	83 c4 10             	add    $0x10,%esp
8010a617:	01 45 f4             	add    %eax,-0xc(%ebp)
  len += http_strcpy((char *)send,"\r\nHello World!\r\n",len);
8010a61a:	8b 45 10             	mov    0x10(%ebp),%eax
8010a61d:	83 ec 04             	sub    $0x4,%esp
8010a620:	ff 75 f4             	push   -0xc(%ebp)
8010a623:	68 d9 c6 10 80       	push   $0x8010c6d9
8010a628:	50                   	push   %eax
8010a629:	e8 31 00 00 00       	call   8010a65f <http_strcpy>
8010a62e:	83 c4 10             	add    $0x10,%esp
8010a631:	01 45 f4             	add    %eax,-0xc(%ebp)
  if(len%2 != 0){
8010a634:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a637:	83 e0 01             	and    $0x1,%eax
8010a63a:	85 c0                	test   %eax,%eax
8010a63c:	74 11                	je     8010a64f <http_proc+0x6e>
    char *payload = (char *)send;
8010a63e:	8b 45 10             	mov    0x10(%ebp),%eax
8010a641:	89 45 f0             	mov    %eax,-0x10(%ebp)
    payload[len] = 0;
8010a644:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010a647:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a64a:	01 d0                	add    %edx,%eax
8010a64c:	c6 00 00             	movb   $0x0,(%eax)
  }
  *send_size = len;
8010a64f:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010a652:	8b 45 14             	mov    0x14(%ebp),%eax
8010a655:	89 10                	mov    %edx,(%eax)
  tcp_fin();
8010a657:	e8 75 ff ff ff       	call   8010a5d1 <tcp_fin>
}
8010a65c:	90                   	nop
8010a65d:	c9                   	leave
8010a65e:	c3                   	ret

8010a65f <http_strcpy>:

int http_strcpy(char *dst,const char *src,int start_index){
8010a65f:	55                   	push   %ebp
8010a660:	89 e5                	mov    %esp,%ebp
8010a662:	83 ec 10             	sub    $0x10,%esp
  int i = 0;
8010a665:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while(src[i]){
8010a66c:	eb 20                	jmp    8010a68e <http_strcpy+0x2f>
    dst[start_index+i] = src[i];
8010a66e:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a671:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a674:	01 d0                	add    %edx,%eax
8010a676:	8b 4d 10             	mov    0x10(%ebp),%ecx
8010a679:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a67c:	01 ca                	add    %ecx,%edx
8010a67e:	89 d1                	mov    %edx,%ecx
8010a680:	8b 55 08             	mov    0x8(%ebp),%edx
8010a683:	01 ca                	add    %ecx,%edx
8010a685:	0f b6 00             	movzbl (%eax),%eax
8010a688:	88 02                	mov    %al,(%edx)
    i++;
8010a68a:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  while(src[i]){
8010a68e:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a691:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a694:	01 d0                	add    %edx,%eax
8010a696:	0f b6 00             	movzbl (%eax),%eax
8010a699:	84 c0                	test   %al,%al
8010a69b:	75 d1                	jne    8010a66e <http_strcpy+0xf>
  }
  return i;
8010a69d:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010a6a0:	c9                   	leave
8010a6a1:	c3                   	ret
