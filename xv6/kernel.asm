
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
8010006f:	68 20 a7 10 80       	push   $0x8010a720
80100074:	68 00 00 11 80       	push   $0x80110000
80100079:	e8 c9 4d 00 00       	call   80104e47 <initlock>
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
801000bd:	68 27 a7 10 80       	push   $0x8010a727
801000c2:	50                   	push   %eax
801000c3:	e8 22 4c 00 00       	call   80104cea <initsleeplock>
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
80100101:	e8 63 4d 00 00       	call   80104e69 <acquire>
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
80100140:	e8 92 4d 00 00       	call   80104ed7 <release>
80100145:	83 c4 10             	add    $0x10,%esp
      acquiresleep(&b->lock);
80100148:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010014b:	83 c0 0c             	add    $0xc,%eax
8010014e:	83 ec 0c             	sub    $0xc,%esp
80100151:	50                   	push   %eax
80100152:	e8 cf 4b 00 00       	call   80104d26 <acquiresleep>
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
801001c1:	e8 11 4d 00 00       	call   80104ed7 <release>
801001c6:	83 c4 10             	add    $0x10,%esp
      acquiresleep(&b->lock);
801001c9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001cc:	83 c0 0c             	add    $0xc,%eax
801001cf:	83 ec 0c             	sub    $0xc,%esp
801001d2:	50                   	push   %eax
801001d3:	e8 4e 4b 00 00       	call   80104d26 <acquiresleep>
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
801001f5:	68 2e a7 10 80       	push   $0x8010a72e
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
8010024a:	e8 89 4b 00 00       	call   80104dd8 <holdingsleep>
8010024f:	83 c4 10             	add    $0x10,%esp
80100252:	85 c0                	test   %eax,%eax
80100254:	75 0d                	jne    80100263 <bwrite+0x29>
    panic("bwrite");
80100256:	83 ec 0c             	sub    $0xc,%esp
80100259:	68 3f a7 10 80       	push   $0x8010a73f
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
80100293:	e8 40 4b 00 00       	call   80104dd8 <holdingsleep>
80100298:	83 c4 10             	add    $0x10,%esp
8010029b:	85 c0                	test   %eax,%eax
8010029d:	75 0d                	jne    801002ac <brelse+0x29>
    panic("brelse");
8010029f:	83 ec 0c             	sub    $0xc,%esp
801002a2:	68 46 a7 10 80       	push   $0x8010a746
801002a7:	e8 fd 02 00 00       	call   801005a9 <panic>

  releasesleep(&b->lock);
801002ac:	8b 45 08             	mov    0x8(%ebp),%eax
801002af:	83 c0 0c             	add    $0xc,%eax
801002b2:	83 ec 0c             	sub    $0xc,%esp
801002b5:	50                   	push   %eax
801002b6:	e8 cf 4a 00 00       	call   80104d8a <releasesleep>
801002bb:	83 c4 10             	add    $0x10,%esp

  acquire(&bcache.lock);
801002be:	83 ec 0c             	sub    $0xc,%esp
801002c1:	68 00 00 11 80       	push   $0x80110000
801002c6:	e8 9e 4b 00 00       	call   80104e69 <acquire>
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
80100336:	e8 9c 4b 00 00       	call   80104ed7 <release>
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
80100410:	e8 54 4a 00 00       	call   80104e69 <acquire>
80100415:	83 c4 10             	add    $0x10,%esp

  if (fmt == 0)
80100418:	8b 45 08             	mov    0x8(%ebp),%eax
8010041b:	85 c0                	test   %eax,%eax
8010041d:	75 0d                	jne    8010042c <cprintf+0x38>
    panic("null fmt");
8010041f:	83 ec 0c             	sub    $0xc,%esp
80100422:	68 4d a7 10 80       	push   $0x8010a74d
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
80100510:	c7 45 ec 56 a7 10 80 	movl   $0x8010a756,-0x14(%ebp)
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
8010059e:	e8 34 49 00 00       	call   80104ed7 <release>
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
801005c7:	68 5d a7 10 80       	push   $0x8010a75d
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
801005e6:	68 71 a7 10 80       	push   $0x8010a771
801005eb:	e8 04 fe ff ff       	call   801003f4 <cprintf>
801005f0:	83 c4 10             	add    $0x10,%esp
  getcallerpcs(&s, pcs);
801005f3:	83 ec 08             	sub    $0x8,%esp
801005f6:	8d 45 cc             	lea    -0x34(%ebp),%eax
801005f9:	50                   	push   %eax
801005fa:	8d 45 08             	lea    0x8(%ebp),%eax
801005fd:	50                   	push   %eax
801005fe:	e8 26 49 00 00       	call   80104f29 <getcallerpcs>
80100603:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
80100606:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010060d:	eb 1c                	jmp    8010062b <panic+0x82>
    cprintf(" %p", pcs[i]);
8010060f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100612:	8b 44 85 cc          	mov    -0x34(%ebp,%eax,4),%eax
80100616:	83 ec 08             	sub    $0x8,%esp
80100619:	50                   	push   %eax
8010061a:	68 73 a7 10 80       	push   $0x8010a773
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
801006a1:	e8 f0 7f 00 00       	call   80108696 <graphic_scroll_up>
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
801006f4:	e8 9d 7f 00 00       	call   80108696 <graphic_scroll_up>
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
80100756:	e8 a8 7f 00 00       	call   80108703 <font_render>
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
80100793:	e8 77 63 00 00       	call   80106b0f <uartputc>
80100798:	83 c4 10             	add    $0x10,%esp
8010079b:	83 ec 0c             	sub    $0xc,%esp
8010079e:	6a 20                	push   $0x20
801007a0:	e8 6a 63 00 00       	call   80106b0f <uartputc>
801007a5:	83 c4 10             	add    $0x10,%esp
801007a8:	83 ec 0c             	sub    $0xc,%esp
801007ab:	6a 08                	push   $0x8
801007ad:	e8 5d 63 00 00       	call   80106b0f <uartputc>
801007b2:	83 c4 10             	add    $0x10,%esp
801007b5:	eb 0e                	jmp    801007c5 <consputc+0x57>
  } else {
    uartputc(c);
801007b7:	83 ec 0c             	sub    $0xc,%esp
801007ba:	ff 75 08             	push   0x8(%ebp)
801007bd:	e8 4d 63 00 00       	call   80106b0f <uartputc>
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
801007eb:	e8 79 46 00 00       	call   80104e69 <acquire>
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
8010093f:	e8 eb 41 00 00       	call   80104b2f <wakeup>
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
8010096a:	e8 68 45 00 00       	call   80104ed7 <release>
8010096f:	83 c4 10             	add    $0x10,%esp
  if(doprocdump) {
80100972:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80100976:	74 05                	je     8010097d <consoleintr+0x1a7>
    procdump();  // now call procdump() wo. cons.lock held
80100978:	e8 70 42 00 00       	call   80104bed <procdump>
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
801009a2:	e8 c2 44 00 00       	call   80104e69 <acquire>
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
801009c3:	e8 0f 45 00 00       	call   80104ed7 <release>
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
801009f0:	e8 50 40 00 00       	call   80104a45 <sleep>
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
80100a6e:	e8 64 44 00 00       	call   80104ed7 <release>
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
80100aac:	e8 b8 43 00 00       	call   80104e69 <acquire>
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
80100aee:	e8 e4 43 00 00       	call   80104ed7 <release>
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
80100b1c:	68 77 a7 10 80       	push   $0x8010a777
80100b21:	68 00 4a 11 80       	push   $0x80114a00
80100b26:	e8 1c 43 00 00       	call   80104e47 <initlock>
80100b2b:	83 c4 10             	add    $0x10,%esp

  devsw[CONSOLE].write = consolewrite;
80100b2e:	c7 05 4c 4a 11 80 90 	movl   $0x80100a90,0x80114a4c
80100b35:	0a 10 80 
  devsw[CONSOLE].read = consoleread;
80100b38:	c7 05 48 4a 11 80 80 	movl   $0x80100980,0x80114a48
80100b3f:	09 10 80 
  
  char *p;
  for(p="Starting XV6_UEFI...\n"; *p; p++)
80100b42:	c7 45 f4 7f a7 10 80 	movl   $0x8010a77f,-0xc(%ebp)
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
80100bbf:	68 95 a7 10 80       	push   $0x8010a795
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
80100c1b:	e8 eb 6e 00 00       	call   80107b0b <setupkvm>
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
80100cc1:	e8 3f 72 00 00       	call   80107f05 <allocuvm>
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
80100d07:	e8 2c 71 00 00       	call   80107e38 <loaduvm>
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
80100d76:	e8 8a 71 00 00       	call   80107f05 <allocuvm>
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
80100d9a:	e8 c8 73 00 00       	call   80108167 <clearpteu>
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
80100dd3:	e8 55 45 00 00       	call   8010532d <strlen>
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
80100e00:	e8 28 45 00 00       	call   8010532d <strlen>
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
80100e26:	e8 db 74 00 00       	call   80108306 <copyout>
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
80100ec2:	e8 3f 74 00 00       	call   80108306 <copyout>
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
80100f10:	e8 cd 43 00 00       	call   801052e2 <safestrcpy>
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
80100f53:	e8 d1 6c 00 00       	call   80107c29 <switchuvm>
80100f58:	83 c4 10             	add    $0x10,%esp
  freevm(oldpgdir);
80100f5b:	83 ec 0c             	sub    $0xc,%esp
80100f5e:	ff 75 cc             	push   -0x34(%ebp)
80100f61:	e8 68 71 00 00       	call   801080ce <freevm>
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
80100fa1:	e8 28 71 00 00       	call   801080ce <freevm>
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
80100fd2:	68 a1 a7 10 80       	push   $0x8010a7a1
80100fd7:	68 a0 4a 11 80       	push   $0x80114aa0
80100fdc:	e8 66 3e 00 00       	call   80104e47 <initlock>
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
80100ff5:	e8 6f 3e 00 00       	call   80104e69 <acquire>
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
80101022:	e8 b0 3e 00 00       	call   80104ed7 <release>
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
80101045:	e8 8d 3e 00 00       	call   80104ed7 <release>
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
80101062:	e8 02 3e 00 00       	call   80104e69 <acquire>
80101067:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
8010106a:	8b 45 08             	mov    0x8(%ebp),%eax
8010106d:	8b 40 04             	mov    0x4(%eax),%eax
80101070:	85 c0                	test   %eax,%eax
80101072:	7f 0d                	jg     80101081 <filedup+0x2d>
    panic("filedup");
80101074:	83 ec 0c             	sub    $0xc,%esp
80101077:	68 a8 a7 10 80       	push   $0x8010a7a8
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
80101098:	e8 3a 3e 00 00       	call   80104ed7 <release>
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
801010b3:	e8 b1 3d 00 00       	call   80104e69 <acquire>
801010b8:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
801010bb:	8b 45 08             	mov    0x8(%ebp),%eax
801010be:	8b 40 04             	mov    0x4(%eax),%eax
801010c1:	85 c0                	test   %eax,%eax
801010c3:	7f 0d                	jg     801010d2 <fileclose+0x2d>
    panic("fileclose");
801010c5:	83 ec 0c             	sub    $0xc,%esp
801010c8:	68 b0 a7 10 80       	push   $0x8010a7b0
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
801010f3:	e8 df 3d 00 00       	call   80104ed7 <release>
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
80101141:	e8 91 3d 00 00       	call   80104ed7 <release>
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
80101290:	68 ba a7 10 80       	push   $0x8010a7ba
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
80101393:	68 c3 a7 10 80       	push   $0x8010a7c3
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
801013c9:	68 d3 a7 10 80       	push   $0x8010a7d3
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
80101401:	e8 98 3d 00 00       	call   8010519e <memmove>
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
80101447:	e8 93 3c 00 00       	call   801050df <memset>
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
801015a5:	68 e0 a7 10 80       	push   $0x8010a7e0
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
80101630:	68 f6 a7 10 80       	push   $0x8010a7f6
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
80101694:	68 09 a8 10 80       	push   $0x8010a809
80101699:	68 60 54 11 80       	push   $0x80115460
8010169e:	e8 a4 37 00 00       	call   80104e47 <initlock>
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
801016ca:	68 10 a8 10 80       	push   $0x8010a810
801016cf:	50                   	push   %eax
801016d0:	e8 15 36 00 00       	call   80104cea <initsleeplock>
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
80101729:	68 18 a8 10 80       	push   $0x8010a818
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
801017a2:	e8 38 39 00 00       	call   801050df <memset>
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
80101809:	68 6b a8 10 80       	push   $0x8010a86b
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
801018af:	e8 ea 38 00 00       	call   8010519e <memmove>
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
801018e4:	e8 80 35 00 00       	call   80104e69 <acquire>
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
80101932:	e8 a0 35 00 00       	call   80104ed7 <release>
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
8010196e:	68 7d a8 10 80       	push   $0x8010a87d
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
801019ab:	e8 27 35 00 00       	call   80104ed7 <release>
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
801019c6:	e8 9e 34 00 00       	call   80104e69 <acquire>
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
801019e5:	e8 ed 34 00 00       	call   80104ed7 <release>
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
80101a0b:	68 8d a8 10 80       	push   $0x8010a88d
80101a10:	e8 94 eb ff ff       	call   801005a9 <panic>

  acquiresleep(&ip->lock);
80101a15:	8b 45 08             	mov    0x8(%ebp),%eax
80101a18:	83 c0 0c             	add    $0xc,%eax
80101a1b:	83 ec 0c             	sub    $0xc,%esp
80101a1e:	50                   	push   %eax
80101a1f:	e8 02 33 00 00       	call   80104d26 <acquiresleep>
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
80101ac9:	e8 d0 36 00 00       	call   8010519e <memmove>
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
80101af8:	68 93 a8 10 80       	push   $0x8010a893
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
80101b1b:	e8 b8 32 00 00       	call   80104dd8 <holdingsleep>
80101b20:	83 c4 10             	add    $0x10,%esp
80101b23:	85 c0                	test   %eax,%eax
80101b25:	74 0a                	je     80101b31 <iunlock+0x2c>
80101b27:	8b 45 08             	mov    0x8(%ebp),%eax
80101b2a:	8b 40 08             	mov    0x8(%eax),%eax
80101b2d:	85 c0                	test   %eax,%eax
80101b2f:	7f 0d                	jg     80101b3e <iunlock+0x39>
    panic("iunlock");
80101b31:	83 ec 0c             	sub    $0xc,%esp
80101b34:	68 a2 a8 10 80       	push   $0x8010a8a2
80101b39:	e8 6b ea ff ff       	call   801005a9 <panic>

  releasesleep(&ip->lock);
80101b3e:	8b 45 08             	mov    0x8(%ebp),%eax
80101b41:	83 c0 0c             	add    $0xc,%eax
80101b44:	83 ec 0c             	sub    $0xc,%esp
80101b47:	50                   	push   %eax
80101b48:	e8 3d 32 00 00       	call   80104d8a <releasesleep>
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
80101b63:	e8 be 31 00 00       	call   80104d26 <acquiresleep>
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
80101b89:	e8 db 32 00 00       	call   80104e69 <acquire>
80101b8e:	83 c4 10             	add    $0x10,%esp
    int r = ip->ref;
80101b91:	8b 45 08             	mov    0x8(%ebp),%eax
80101b94:	8b 40 08             	mov    0x8(%eax),%eax
80101b97:	89 45 f4             	mov    %eax,-0xc(%ebp)
    release(&icache.lock);
80101b9a:	83 ec 0c             	sub    $0xc,%esp
80101b9d:	68 60 54 11 80       	push   $0x80115460
80101ba2:	e8 30 33 00 00       	call   80104ed7 <release>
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
80101be9:	e8 9c 31 00 00       	call   80104d8a <releasesleep>
80101bee:	83 c4 10             	add    $0x10,%esp

  acquire(&icache.lock);
80101bf1:	83 ec 0c             	sub    $0xc,%esp
80101bf4:	68 60 54 11 80       	push   $0x80115460
80101bf9:	e8 6b 32 00 00       	call   80104e69 <acquire>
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
80101c18:	e8 ba 32 00 00       	call   80104ed7 <release>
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
80101d5c:	68 aa a8 10 80       	push   $0x8010a8aa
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
80101ffa:	e8 9f 31 00 00       	call   8010519e <memmove>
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
8010214a:	e8 4f 30 00 00       	call   8010519e <memmove>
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
801021ca:	e8 65 30 00 00       	call   80105234 <strncmp>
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
801021ea:	68 bd a8 10 80       	push   $0x8010a8bd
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
80102219:	68 cf a8 10 80       	push   $0x8010a8cf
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
801022ee:	68 de a8 10 80       	push   $0x8010a8de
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
80102329:	e8 5c 2f 00 00       	call   8010528a <strncpy>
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
80102355:	68 eb a8 10 80       	push   $0x8010a8eb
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
801023c7:	e8 d2 2d 00 00       	call   8010519e <memmove>
801023cc:	83 c4 10             	add    $0x10,%esp
801023cf:	eb 26                	jmp    801023f7 <skipelem+0x91>
  else {
    memmove(name, s, len);
801023d1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801023d4:	83 ec 04             	sub    $0x4,%esp
801023d7:	50                   	push   %eax
801023d8:	ff 75 f4             	push   -0xc(%ebp)
801023db:	ff 75 0c             	push   0xc(%ebp)
801023de:	e8 bb 2d 00 00       	call   8010519e <memmove>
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
80102632:	68 f3 a8 10 80       	push   $0x8010a8f3
80102637:	68 c0 70 11 80       	push   $0x801170c0
8010263c:	e8 06 28 00 00       	call   80104e47 <initlock>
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
801026d9:	68 f7 a8 10 80       	push   $0x8010a8f7
801026de:	e8 c6 de ff ff       	call   801005a9 <panic>
  if(b->blockno >= FSSIZE)
801026e3:	8b 45 08             	mov    0x8(%ebp),%eax
801026e6:	8b 40 08             	mov    0x8(%eax),%eax
801026e9:	3d e7 03 00 00       	cmp    $0x3e7,%eax
801026ee:	76 0d                	jbe    801026fd <idestart+0x33>
    panic("incorrect blockno");
801026f0:	83 ec 0c             	sub    $0xc,%esp
801026f3:	68 00 a9 10 80       	push   $0x8010a900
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
80102746:	68 f7 a8 10 80       	push   $0x8010a8f7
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
8010286a:	e8 fa 25 00 00       	call   80104e69 <acquire>
8010286f:	83 c4 10             	add    $0x10,%esp

  if((b = idequeue) == 0){
80102872:	a1 f4 70 11 80       	mov    0x801170f4,%eax
80102877:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010287a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010287e:	75 15                	jne    80102895 <ideintr+0x39>
    release(&idelock);
80102880:	83 ec 0c             	sub    $0xc,%esp
80102883:	68 c0 70 11 80       	push   $0x801170c0
80102888:	e8 4a 26 00 00       	call   80104ed7 <release>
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
801028fd:	e8 2d 22 00 00       	call   80104b2f <wakeup>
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
80102927:	e8 ab 25 00 00       	call   80104ed7 <release>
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
80102948:	68 12 a9 10 80       	push   $0x8010a912
8010294d:	e8 a2 da ff ff       	call   801003f4 <cprintf>
80102952:	83 c4 10             	add    $0x10,%esp
#endif
  if(!holdingsleep(&b->lock))
80102955:	8b 45 08             	mov    0x8(%ebp),%eax
80102958:	83 c0 0c             	add    $0xc,%eax
8010295b:	83 ec 0c             	sub    $0xc,%esp
8010295e:	50                   	push   %eax
8010295f:	e8 74 24 00 00       	call   80104dd8 <holdingsleep>
80102964:	83 c4 10             	add    $0x10,%esp
80102967:	85 c0                	test   %eax,%eax
80102969:	75 0d                	jne    80102978 <iderw+0x47>
    panic("iderw: buf not locked");
8010296b:	83 ec 0c             	sub    $0xc,%esp
8010296e:	68 2c a9 10 80       	push   $0x8010a92c
80102973:	e8 31 dc ff ff       	call   801005a9 <panic>
  if((b->flags & (B_VALID|B_DIRTY)) == B_VALID)
80102978:	8b 45 08             	mov    0x8(%ebp),%eax
8010297b:	8b 00                	mov    (%eax),%eax
8010297d:	83 e0 06             	and    $0x6,%eax
80102980:	83 f8 02             	cmp    $0x2,%eax
80102983:	75 0d                	jne    80102992 <iderw+0x61>
    panic("iderw: nothing to do");
80102985:	83 ec 0c             	sub    $0xc,%esp
80102988:	68 42 a9 10 80       	push   $0x8010a942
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
801029a8:	68 57 a9 10 80       	push   $0x8010a957
801029ad:	e8 f7 db ff ff       	call   801005a9 <panic>

  acquire(&idelock);  //DOC:acquire-lock
801029b2:	83 ec 0c             	sub    $0xc,%esp
801029b5:	68 c0 70 11 80       	push   $0x801170c0
801029ba:	e8 aa 24 00 00       	call   80104e69 <acquire>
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
80102a16:	e8 2a 20 00 00       	call   80104a45 <sleep>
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
80102a33:	e8 9f 24 00 00       	call   80104ed7 <release>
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
80102ab7:	68 78 a9 10 80       	push   $0x8010a978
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
80102b5e:	68 aa a9 10 80       	push   $0x8010a9aa
80102b63:	68 00 71 11 80       	push   $0x80117100
80102b68:	e8 da 22 00 00       	call   80104e47 <initlock>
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
80102c1d:	68 af a9 10 80       	push   $0x8010a9af
80102c22:	e8 82 d9 ff ff       	call   801005a9 <panic>

  // Fill with junk to catch dangling refs.
  memset(v, 1, PGSIZE);
80102c27:	83 ec 04             	sub    $0x4,%esp
80102c2a:	68 00 10 00 00       	push   $0x1000
80102c2f:	6a 01                	push   $0x1
80102c31:	ff 75 08             	push   0x8(%ebp)
80102c34:	e8 a6 24 00 00       	call   801050df <memset>
80102c39:	83 c4 10             	add    $0x10,%esp

  if(kmem.use_lock)
80102c3c:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c41:	85 c0                	test   %eax,%eax
80102c43:	74 10                	je     80102c55 <kfree+0x65>
    acquire(&kmem.lock);
80102c45:	83 ec 0c             	sub    $0xc,%esp
80102c48:	68 00 71 11 80       	push   $0x80117100
80102c4d:	e8 17 22 00 00       	call   80104e69 <acquire>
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
80102c7f:	e8 53 22 00 00       	call   80104ed7 <release>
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
80102ca1:	e8 c3 21 00 00       	call   80104e69 <acquire>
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
80102cd2:	e8 00 22 00 00       	call   80104ed7 <release>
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
801031f6:	e8 4b 1f 00 00       	call   80105146 <memcmp>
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
8010330a:	68 b5 a9 10 80       	push   $0x8010a9b5
8010330f:	68 60 71 11 80       	push   $0x80117160
80103314:	e8 2e 1b 00 00       	call   80104e47 <initlock>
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
801033bf:	e8 da 1d 00 00       	call   8010519e <memmove>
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
8010352e:	e8 36 19 00 00       	call   80104e69 <acquire>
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
8010354c:	e8 f4 14 00 00       	call   80104a45 <sleep>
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
80103581:	e8 bf 14 00 00       	call   80104a45 <sleep>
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
801035a0:	e8 32 19 00 00       	call   80104ed7 <release>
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
801035c1:	e8 a3 18 00 00       	call   80104e69 <acquire>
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
801035e2:	68 b9 a9 10 80       	push   $0x8010a9b9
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
80103610:	e8 1a 15 00 00       	call   80104b2f <wakeup>
80103615:	83 c4 10             	add    $0x10,%esp
  }
  release(&log.lock);
80103618:	83 ec 0c             	sub    $0xc,%esp
8010361b:	68 60 71 11 80       	push   $0x80117160
80103620:	e8 b2 18 00 00       	call   80104ed7 <release>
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
8010363b:	e8 29 18 00 00       	call   80104e69 <acquire>
80103640:	83 c4 10             	add    $0x10,%esp
    log.committing = 0;
80103643:	c7 05 a0 71 11 80 00 	movl   $0x0,0x801171a0
8010364a:	00 00 00 
    wakeup(&log);
8010364d:	83 ec 0c             	sub    $0xc,%esp
80103650:	68 60 71 11 80       	push   $0x80117160
80103655:	e8 d5 14 00 00       	call   80104b2f <wakeup>
8010365a:	83 c4 10             	add    $0x10,%esp
    release(&log.lock);
8010365d:	83 ec 0c             	sub    $0xc,%esp
80103660:	68 60 71 11 80       	push   $0x80117160
80103665:	e8 6d 18 00 00       	call   80104ed7 <release>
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
801036e1:	e8 b8 1a 00 00       	call   8010519e <memmove>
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
8010377e:	68 c8 a9 10 80       	push   $0x8010a9c8
80103783:	e8 21 ce ff ff       	call   801005a9 <panic>
  if (log.outstanding < 1)
80103788:	a1 9c 71 11 80       	mov    0x8011719c,%eax
8010378d:	85 c0                	test   %eax,%eax
8010378f:	7f 0d                	jg     8010379e <log_write+0x45>
    panic("log_write outside of trans");
80103791:	83 ec 0c             	sub    $0xc,%esp
80103794:	68 de a9 10 80       	push   $0x8010a9de
80103799:	e8 0b ce ff ff       	call   801005a9 <panic>

  acquire(&log.lock);
8010379e:	83 ec 0c             	sub    $0xc,%esp
801037a1:	68 60 71 11 80       	push   $0x80117160
801037a6:	e8 be 16 00 00       	call   80104e69 <acquire>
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
80103824:	e8 ae 16 00 00       	call   80104ed7 <release>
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
8010385a:	e8 7c 4d 00 00       	call   801085db <graphic_init>
  kinit1(end, P2V(4*1024*1024)); // phys page allocator
8010385f:	83 ec 08             	sub    $0x8,%esp
80103862:	68 00 00 40 80       	push   $0x80400000
80103867:	68 00 c0 11 80       	push   $0x8011c000
8010386c:	e8 e4 f2 ff ff       	call   80102b55 <kinit1>
80103871:	83 c4 10             	add    $0x10,%esp
  kvmalloc();      // kernel page table
80103874:	e8 7f 43 00 00       	call   80107bf8 <kvmalloc>
  mpinit_uefi();
80103879:	e8 26 4b 00 00       	call   801083a4 <mpinit_uefi>
  lapicinit();     // interrupt controller
8010387e:	e8 3f f6 ff ff       	call   80102ec2 <lapicinit>
  seginit();       // segment descriptors
80103883:	e8 07 3e 00 00       	call   8010768f <seginit>
  picinit();    // disable pic
80103888:	e8 9b 01 00 00       	call   80103a28 <picinit>
  ioapicinit();    // another interrupt controller
8010388d:	e8 de f1 ff ff       	call   80102a70 <ioapicinit>
  consoleinit();   // console hardware
80103892:	e8 72 d2 ff ff       	call   80100b09 <consoleinit>
  uartinit();      // serial port
80103897:	e8 8c 31 00 00       	call   80106a28 <uartinit>
  pinit();         // process table
8010389c:	e8 c0 05 00 00       	call   80103e61 <pinit>
  tvinit();        // trap vectors
801038a1:	e8 dd 2c 00 00       	call   80106583 <tvinit>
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
801038cf:	e8 62 4f 00 00       	call   80108836 <pci_init>
  arp_scan();
801038d4:	e8 97 5c 00 00       	call   80109570 <arp_scan>
  //i8254_recv();
  userinit();      // first user process
801038d9:	e8 7e 07 00 00       	call   8010405c <userinit>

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
801038e9:	e8 22 43 00 00       	call   80107c10 <switchkvm>
  seginit();
801038ee:	e8 9c 3d 00 00       	call   8010768f <seginit>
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
80103915:	68 f9 a9 10 80       	push   $0x8010a9f9
8010391a:	e8 d5 ca ff ff       	call   801003f4 <cprintf>
8010391f:	83 c4 10             	add    $0x10,%esp
  idtinit();       // load idt register
80103922:	e8 d2 2d 00 00       	call   801066f9 <idtinit>
  xchg(&(mycpu()->started), 1); // tell startothers() we're up
80103927:	e8 6e 05 00 00       	call   80103e9a <mycpu>
8010392c:	05 a0 00 00 00       	add    $0xa0,%eax
80103931:	83 ec 08             	sub    $0x8,%esp
80103934:	6a 01                	push   $0x1
80103936:	50                   	push   %eax
80103937:	e8 f3 fe ff ff       	call   8010382f <xchg>
8010393c:	83 c4 10             	add    $0x10,%esp
  scheduler();     // start running processes
8010393f:	e8 0d 0f 00 00       	call   80104851 <scheduler>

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
80103962:	e8 37 18 00 00       	call   8010519e <memmove>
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
80103ae9:	68 0d aa 10 80       	push   $0x8010aa0d
80103aee:	50                   	push   %eax
80103aef:	e8 53 13 00 00       	call   80104e47 <initlock>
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
80103bae:	e8 b6 12 00 00       	call   80104e69 <acquire>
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
80103bd5:	e8 55 0f 00 00       	call   80104b2f <wakeup>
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
80103bf8:	e8 32 0f 00 00       	call   80104b2f <wakeup>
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
80103c21:	e8 b1 12 00 00       	call   80104ed7 <release>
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
80103c40:	e8 92 12 00 00       	call   80104ed7 <release>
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
80103c5a:	e8 0a 12 00 00       	call   80104e69 <acquire>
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
80103c8e:	e8 44 12 00 00       	call   80104ed7 <release>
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
80103cac:	e8 7e 0e 00 00       	call   80104b2f <wakeup>
80103cb1:	83 c4 10             	add    $0x10,%esp
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80103cb4:	8b 45 08             	mov    0x8(%ebp),%eax
80103cb7:	8b 55 08             	mov    0x8(%ebp),%edx
80103cba:	81 c2 38 02 00 00    	add    $0x238,%edx
80103cc0:	83 ec 08             	sub    $0x8,%esp
80103cc3:	50                   	push   %eax
80103cc4:	52                   	push   %edx
80103cc5:	e8 7b 0d 00 00       	call   80104a45 <sleep>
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
80103d2f:	e8 fb 0d 00 00       	call   80104b2f <wakeup>
80103d34:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80103d37:	8b 45 08             	mov    0x8(%ebp),%eax
80103d3a:	83 ec 0c             	sub    $0xc,%esp
80103d3d:	50                   	push   %eax
80103d3e:	e8 94 11 00 00       	call   80104ed7 <release>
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
80103d5b:	e8 09 11 00 00       	call   80104e69 <acquire>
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
80103d78:	e8 5a 11 00 00       	call   80104ed7 <release>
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
80103d9b:	e8 a5 0c 00 00       	call   80104a45 <sleep>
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
80103e2e:	e8 fc 0c 00 00       	call   80104b2f <wakeup>
80103e33:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80103e36:	8b 45 08             	mov    0x8(%ebp),%eax
80103e39:	83 ec 0c             	sub    $0xc,%esp
80103e3c:	50                   	push   %eax
80103e3d:	e8 95 10 00 00       	call   80104ed7 <release>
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
80103e6a:	68 14 aa 10 80       	push   $0x8010aa14
80103e6f:	68 40 72 11 80       	push   $0x80117240
80103e74:	e8 ce 0f 00 00       	call   80104e47 <initlock>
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
80103eb1:	68 1c aa 10 80       	push   $0x8010aa1c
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
80103f06:	68 42 aa 10 80       	push   $0x8010aa42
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
80103f18:	e8 b7 10 00 00       	call   80104fd4 <pushcli>
  c = mycpu();
80103f1d:	e8 78 ff ff ff       	call   80103e9a <mycpu>
80103f22:	89 45 f4             	mov    %eax,-0xc(%ebp)
  p = c->proc;
80103f25:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f28:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80103f2e:	89 45 f0             	mov    %eax,-0x10(%ebp)
  popcli();
80103f31:	e8 eb 10 00 00       	call   80105021 <popcli>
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
80103f49:	e8 1b 0f 00 00       	call   80104e69 <acquire>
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
80103f7c:	e8 56 0f 00 00       	call   80104ed7 <release>
80103f81:	83 c4 10             	add    $0x10,%esp
  return 0;
80103f84:	b8 00 00 00 00       	mov    $0x0,%eax
80103f89:	e9 cc 00 00 00       	jmp    8010405a <allocproc+0x11f>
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

  p->scheduler = 0;
80103fad:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fb0:	c7 80 80 00 00 00 00 	movl   $0x0,0x80(%eax)
80103fb7:	00 00 00 
  p->is_scheduling = 0;
80103fba:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fbd:	c7 80 84 00 00 00 00 	movl   $0x0,0x84(%eax)
80103fc4:	00 00 00 

  release(&ptable.lock);
80103fc7:	83 ec 0c             	sub    $0xc,%esp
80103fca:	68 40 72 11 80       	push   $0x80117240
80103fcf:	e8 03 0f 00 00       	call   80104ed7 <release>
80103fd4:	83 c4 10             	add    $0x10,%esp


  // Allocate kernel stack.
  if((p->kstack = kalloc()) == 0){
80103fd7:	e8 ae ec ff ff       	call   80102c8a <kalloc>
80103fdc:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103fdf:	89 42 08             	mov    %eax,0x8(%edx)
80103fe2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fe5:	8b 40 08             	mov    0x8(%eax),%eax
80103fe8:	85 c0                	test   %eax,%eax
80103fea:	75 11                	jne    80103ffd <allocproc+0xc2>
    p->state = UNUSED;
80103fec:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fef:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return 0;
80103ff6:	b8 00 00 00 00       	mov    $0x0,%eax
80103ffb:	eb 5d                	jmp    8010405a <allocproc+0x11f>
  }
  sp = p->kstack + KSTACKSIZE;
80103ffd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104000:	8b 40 08             	mov    0x8(%eax),%eax
80104003:	05 00 10 00 00       	add    $0x1000,%eax
80104008:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // Leave room for trap frame.
  sp -= sizeof *p->tf;
8010400b:	83 6d f0 4c          	subl   $0x4c,-0x10(%ebp)
  p->tf = (struct trapframe*)sp;
8010400f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104012:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104015:	89 50 18             	mov    %edx,0x18(%eax)

  // Set up new context to start executing at forkret,
  // which returns to trapret.
  sp -= 4;
80104018:	83 6d f0 04          	subl   $0x4,-0x10(%ebp)
  *(uint*)sp = (uint)trapret;
8010401c:	ba 3d 65 10 80       	mov    $0x8010653d,%edx
80104021:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104024:	89 10                	mov    %edx,(%eax)

  sp -= sizeof *p->context;
80104026:	83 6d f0 14          	subl   $0x14,-0x10(%ebp)
  p->context = (struct context*)sp;
8010402a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010402d:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104030:	89 50 1c             	mov    %edx,0x1c(%eax)
  memset(p->context, 0, sizeof *p->context);
80104033:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104036:	8b 40 1c             	mov    0x1c(%eax),%eax
80104039:	83 ec 04             	sub    $0x4,%esp
8010403c:	6a 14                	push   $0x14
8010403e:	6a 00                	push   $0x0
80104040:	50                   	push   %eax
80104041:	e8 99 10 00 00       	call   801050df <memset>
80104046:	83 c4 10             	add    $0x10,%esp
  p->context->eip = (uint)forkret;
80104049:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010404c:	8b 40 1c             	mov    0x1c(%eax),%eax
8010404f:	ba ff 49 10 80       	mov    $0x801049ff,%edx
80104054:	89 50 10             	mov    %edx,0x10(%eax)

  return p;
80104057:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010405a:	c9                   	leave
8010405b:	c3                   	ret

8010405c <userinit>:

//PAGEBREAK: 32
// Set up first user process.
void
userinit(void)
{
8010405c:	55                   	push   %ebp
8010405d:	89 e5                	mov    %esp,%ebp
8010405f:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  extern char _binary_initcode_start[], _binary_initcode_size[];

  p = allocproc();
80104062:	e8 d4 fe ff ff       	call   80103f3b <allocproc>
80104067:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  initproc = p;
8010406a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010406d:	a3 74 94 11 80       	mov    %eax,0x80119474
  if((p->pgdir = setupkvm()) == 0){
80104072:	e8 94 3a 00 00       	call   80107b0b <setupkvm>
80104077:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010407a:	89 42 04             	mov    %eax,0x4(%edx)
8010407d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104080:	8b 40 04             	mov    0x4(%eax),%eax
80104083:	85 c0                	test   %eax,%eax
80104085:	75 0d                	jne    80104094 <userinit+0x38>
    panic("userinit: out of memory?");
80104087:	83 ec 0c             	sub    $0xc,%esp
8010408a:	68 52 aa 10 80       	push   $0x8010aa52
8010408f:	e8 15 c5 ff ff       	call   801005a9 <panic>
  }
  inituvm(p->pgdir, _binary_initcode_start, (int)_binary_initcode_size);
80104094:	ba 2c 00 00 00       	mov    $0x2c,%edx
80104099:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010409c:	8b 40 04             	mov    0x4(%eax),%eax
8010409f:	83 ec 04             	sub    $0x4,%esp
801040a2:	52                   	push   %edx
801040a3:	68 0c f5 10 80       	push   $0x8010f50c
801040a8:	50                   	push   %eax
801040a9:	e8 1a 3d 00 00       	call   80107dc8 <inituvm>
801040ae:	83 c4 10             	add    $0x10,%esp
  p->sz = PGSIZE;
801040b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040b4:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  memset(p->tf, 0, sizeof(*p->tf));
801040ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040bd:	8b 40 18             	mov    0x18(%eax),%eax
801040c0:	83 ec 04             	sub    $0x4,%esp
801040c3:	6a 4c                	push   $0x4c
801040c5:	6a 00                	push   $0x0
801040c7:	50                   	push   %eax
801040c8:	e8 12 10 00 00       	call   801050df <memset>
801040cd:	83 c4 10             	add    $0x10,%esp
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
801040d0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040d3:	8b 40 18             	mov    0x18(%eax),%eax
801040d6:	66 c7 40 3c 1b 00    	movw   $0x1b,0x3c(%eax)
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801040dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040df:	8b 40 18             	mov    0x18(%eax),%eax
801040e2:	66 c7 40 2c 23 00    	movw   $0x23,0x2c(%eax)
  p->tf->es = p->tf->ds;
801040e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040eb:	8b 50 18             	mov    0x18(%eax),%edx
801040ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040f1:	8b 40 18             	mov    0x18(%eax),%eax
801040f4:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
801040f8:	66 89 50 28          	mov    %dx,0x28(%eax)
  p->tf->ss = p->tf->ds;
801040fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040ff:	8b 50 18             	mov    0x18(%eax),%edx
80104102:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104105:	8b 40 18             	mov    0x18(%eax),%eax
80104108:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
8010410c:	66 89 50 48          	mov    %dx,0x48(%eax)
  p->tf->eflags = FL_IF;
80104110:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104113:	8b 40 18             	mov    0x18(%eax),%eax
80104116:	c7 40 40 00 02 00 00 	movl   $0x200,0x40(%eax)
  p->tf->esp = PGSIZE;
8010411d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104120:	8b 40 18             	mov    0x18(%eax),%eax
80104123:	c7 40 44 00 10 00 00 	movl   $0x1000,0x44(%eax)
  p->tf->eip = 0;  // beginning of initcode.S
8010412a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010412d:	8b 40 18             	mov    0x18(%eax),%eax
80104130:	c7 40 38 00 00 00 00 	movl   $0x0,0x38(%eax)

  safestrcpy(p->name, "initcode", sizeof(p->name));
80104137:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010413a:	83 c0 6c             	add    $0x6c,%eax
8010413d:	83 ec 04             	sub    $0x4,%esp
80104140:	6a 10                	push   $0x10
80104142:	68 6b aa 10 80       	push   $0x8010aa6b
80104147:	50                   	push   %eax
80104148:	e8 95 11 00 00       	call   801052e2 <safestrcpy>
8010414d:	83 c4 10             	add    $0x10,%esp
  p->cwd = namei("/");
80104150:	83 ec 0c             	sub    $0xc,%esp
80104153:	68 74 aa 10 80       	push   $0x8010aa74
80104158:	e8 c8 e3 ff ff       	call   80102525 <namei>
8010415d:	83 c4 10             	add    $0x10,%esp
80104160:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104163:	89 42 68             	mov    %eax,0x68(%edx)

  // this assignment to p->state lets other cores
  // run this process. the acquire forces the above
  // writes to be visible, and the lock is also needed
  // because the assignment might not be atomic.
  acquire(&ptable.lock);
80104166:	83 ec 0c             	sub    $0xc,%esp
80104169:	68 40 72 11 80       	push   $0x80117240
8010416e:	e8 f6 0c 00 00       	call   80104e69 <acquire>
80104173:	83 c4 10             	add    $0x10,%esp

  p->state = RUNNABLE;
80104176:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104179:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)

  release(&ptable.lock);
80104180:	83 ec 0c             	sub    $0xc,%esp
80104183:	68 40 72 11 80       	push   $0x80117240
80104188:	e8 4a 0d 00 00       	call   80104ed7 <release>
8010418d:	83 c4 10             	add    $0x10,%esp
}
80104190:	90                   	nop
80104191:	c9                   	leave
80104192:	c3                   	ret

80104193 <growproc>:

// Grow current process's memory by n bytes.
// Return 0 on success, -1 on failure.
int
growproc(int n)
{
80104193:	55                   	push   %ebp
80104194:	89 e5                	mov    %esp,%ebp
80104196:	83 ec 18             	sub    $0x18,%esp
  uint sz;
  struct proc *curproc = myproc();
80104199:	e8 74 fd ff ff       	call   80103f12 <myproc>
8010419e:	89 45 f0             	mov    %eax,-0x10(%ebp)

  sz = curproc->sz;
801041a1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041a4:	8b 00                	mov    (%eax),%eax
801041a6:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(n > 0){
801041a9:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801041ad:	7e 2e                	jle    801041dd <growproc+0x4a>
    if((sz = allocuvm(curproc->pgdir, sz, sz + n)) == 0)
801041af:	8b 55 08             	mov    0x8(%ebp),%edx
801041b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801041b5:	01 c2                	add    %eax,%edx
801041b7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041ba:	8b 40 04             	mov    0x4(%eax),%eax
801041bd:	83 ec 04             	sub    $0x4,%esp
801041c0:	52                   	push   %edx
801041c1:	ff 75 f4             	push   -0xc(%ebp)
801041c4:	50                   	push   %eax
801041c5:	e8 3b 3d 00 00       	call   80107f05 <allocuvm>
801041ca:	83 c4 10             	add    $0x10,%esp
801041cd:	89 45 f4             	mov    %eax,-0xc(%ebp)
801041d0:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801041d4:	75 3b                	jne    80104211 <growproc+0x7e>
      return -1;
801041d6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801041db:	eb 4f                	jmp    8010422c <growproc+0x99>
  } else if(n < 0){
801041dd:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801041e1:	79 2e                	jns    80104211 <growproc+0x7e>
    if((sz = deallocuvm(curproc->pgdir, sz, sz + n)) == 0)
801041e3:	8b 55 08             	mov    0x8(%ebp),%edx
801041e6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801041e9:	01 c2                	add    %eax,%edx
801041eb:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041ee:	8b 40 04             	mov    0x4(%eax),%eax
801041f1:	83 ec 04             	sub    $0x4,%esp
801041f4:	52                   	push   %edx
801041f5:	ff 75 f4             	push   -0xc(%ebp)
801041f8:	50                   	push   %eax
801041f9:	e8 0c 3e 00 00       	call   8010800a <deallocuvm>
801041fe:	83 c4 10             	add    $0x10,%esp
80104201:	89 45 f4             	mov    %eax,-0xc(%ebp)
80104204:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80104208:	75 07                	jne    80104211 <growproc+0x7e>
      return -1;
8010420a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010420f:	eb 1b                	jmp    8010422c <growproc+0x99>
  }
  curproc->sz = sz;
80104211:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104214:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104217:	89 10                	mov    %edx,(%eax)
  switchuvm(curproc);
80104219:	83 ec 0c             	sub    $0xc,%esp
8010421c:	ff 75 f0             	push   -0x10(%ebp)
8010421f:	e8 05 3a 00 00       	call   80107c29 <switchuvm>
80104224:	83 c4 10             	add    $0x10,%esp
  return 0;
80104227:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010422c:	c9                   	leave
8010422d:	c3                   	ret

8010422e <fork>:
// Create a new process copying p as the parent.
// Sets up stack to return as if from system call.
// Caller must set state of returned proc to RUNNABLE.
int
fork(void)
{
8010422e:	55                   	push   %ebp
8010422f:	89 e5                	mov    %esp,%ebp
80104231:	57                   	push   %edi
80104232:	56                   	push   %esi
80104233:	53                   	push   %ebx
80104234:	83 ec 1c             	sub    $0x1c,%esp
  int i, pid;
  struct proc *np;
  struct proc *curproc = myproc();
80104237:	e8 d6 fc ff ff       	call   80103f12 <myproc>
8010423c:	89 45 e0             	mov    %eax,-0x20(%ebp)

  // Allocate process.
  if((np = allocproc()) == 0){
8010423f:	e8 f7 fc ff ff       	call   80103f3b <allocproc>
80104244:	89 45 dc             	mov    %eax,-0x24(%ebp)
80104247:	83 7d dc 00          	cmpl   $0x0,-0x24(%ebp)
8010424b:	75 0a                	jne    80104257 <fork+0x29>
    return -1;
8010424d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104252:	e9 48 01 00 00       	jmp    8010439f <fork+0x171>
  }

  // Copy process state from proc.
  if((np->pgdir = copyuvm(curproc->pgdir, curproc->sz)) == 0){
80104257:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010425a:	8b 10                	mov    (%eax),%edx
8010425c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010425f:	8b 40 04             	mov    0x4(%eax),%eax
80104262:	83 ec 08             	sub    $0x8,%esp
80104265:	52                   	push   %edx
80104266:	50                   	push   %eax
80104267:	e8 3c 3f 00 00       	call   801081a8 <copyuvm>
8010426c:	83 c4 10             	add    $0x10,%esp
8010426f:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104272:	89 42 04             	mov    %eax,0x4(%edx)
80104275:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104278:	8b 40 04             	mov    0x4(%eax),%eax
8010427b:	85 c0                	test   %eax,%eax
8010427d:	75 30                	jne    801042af <fork+0x81>
    kfree(np->kstack);
8010427f:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104282:	8b 40 08             	mov    0x8(%eax),%eax
80104285:	83 ec 0c             	sub    $0xc,%esp
80104288:	50                   	push   %eax
80104289:	e8 62 e9 ff ff       	call   80102bf0 <kfree>
8010428e:	83 c4 10             	add    $0x10,%esp
    np->kstack = 0;
80104291:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104294:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
    np->state = UNUSED;
8010429b:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010429e:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return -1;
801042a5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801042aa:	e9 f0 00 00 00       	jmp    8010439f <fork+0x171>
  }
  np->sz = curproc->sz;
801042af:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042b2:	8b 10                	mov    (%eax),%edx
801042b4:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042b7:	89 10                	mov    %edx,(%eax)
  np->parent = curproc;
801042b9:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042bc:	8b 55 e0             	mov    -0x20(%ebp),%edx
801042bf:	89 50 14             	mov    %edx,0x14(%eax)
  *np->tf = *curproc->tf;
801042c2:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042c5:	8b 48 18             	mov    0x18(%eax),%ecx
801042c8:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042cb:	8b 40 18             	mov    0x18(%eax),%eax
801042ce:	89 c2                	mov    %eax,%edx
801042d0:	89 cb                	mov    %ecx,%ebx
801042d2:	b8 13 00 00 00       	mov    $0x13,%eax
801042d7:	89 d7                	mov    %edx,%edi
801042d9:	89 de                	mov    %ebx,%esi
801042db:	89 c1                	mov    %eax,%ecx
801042dd:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)

  // Clear %eax so that fork returns 0 in the child.
  np->tf->eax = 0;
801042df:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042e2:	8b 40 18             	mov    0x18(%eax),%eax
801042e5:	c7 40 1c 00 00 00 00 	movl   $0x0,0x1c(%eax)

  for(i = 0; i < NOFILE; i++)
801042ec:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
801042f3:	eb 3b                	jmp    80104330 <fork+0x102>
    if(curproc->ofile[i])
801042f5:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042f8:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801042fb:	83 c2 08             	add    $0x8,%edx
801042fe:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104302:	85 c0                	test   %eax,%eax
80104304:	74 26                	je     8010432c <fork+0xfe>
      np->ofile[i] = filedup(curproc->ofile[i]);
80104306:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104309:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010430c:	83 c2 08             	add    $0x8,%edx
8010430f:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104313:	83 ec 0c             	sub    $0xc,%esp
80104316:	50                   	push   %eax
80104317:	e8 38 cd ff ff       	call   80101054 <filedup>
8010431c:	83 c4 10             	add    $0x10,%esp
8010431f:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104322:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80104325:	83 c1 08             	add    $0x8,%ecx
80104328:	89 44 8a 08          	mov    %eax,0x8(%edx,%ecx,4)
  for(i = 0; i < NOFILE; i++)
8010432c:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80104330:	83 7d e4 0f          	cmpl   $0xf,-0x1c(%ebp)
80104334:	7e bf                	jle    801042f5 <fork+0xc7>
  np->cwd = idup(curproc->cwd);
80104336:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104339:	8b 40 68             	mov    0x68(%eax),%eax
8010433c:	83 ec 0c             	sub    $0xc,%esp
8010433f:	50                   	push   %eax
80104340:	e8 73 d6 ff ff       	call   801019b8 <idup>
80104345:	83 c4 10             	add    $0x10,%esp
80104348:	8b 55 dc             	mov    -0x24(%ebp),%edx
8010434b:	89 42 68             	mov    %eax,0x68(%edx)

  safestrcpy(np->name, curproc->name, sizeof(curproc->name));
8010434e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104351:	8d 50 6c             	lea    0x6c(%eax),%edx
80104354:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104357:	83 c0 6c             	add    $0x6c,%eax
8010435a:	83 ec 04             	sub    $0x4,%esp
8010435d:	6a 10                	push   $0x10
8010435f:	52                   	push   %edx
80104360:	50                   	push   %eax
80104361:	e8 7c 0f 00 00       	call   801052e2 <safestrcpy>
80104366:	83 c4 10             	add    $0x10,%esp

  pid = np->pid;
80104369:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010436c:	8b 40 10             	mov    0x10(%eax),%eax
8010436f:	89 45 d8             	mov    %eax,-0x28(%ebp)

  acquire(&ptable.lock);
80104372:	83 ec 0c             	sub    $0xc,%esp
80104375:	68 40 72 11 80       	push   $0x80117240
8010437a:	e8 ea 0a 00 00       	call   80104e69 <acquire>
8010437f:	83 c4 10             	add    $0x10,%esp

  np->state = RUNNABLE;
80104382:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104385:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)

  release(&ptable.lock);
8010438c:	83 ec 0c             	sub    $0xc,%esp
8010438f:	68 40 72 11 80       	push   $0x80117240
80104394:	e8 3e 0b 00 00       	call   80104ed7 <release>
80104399:	83 c4 10             	add    $0x10,%esp

  return pid;
8010439c:	8b 45 d8             	mov    -0x28(%ebp),%eax
}
8010439f:	8d 65 f4             	lea    -0xc(%ebp),%esp
801043a2:	5b                   	pop    %ebx
801043a3:	5e                   	pop    %esi
801043a4:	5f                   	pop    %edi
801043a5:	5d                   	pop    %ebp
801043a6:	c3                   	ret

801043a7 <exit>:
// Exit the current process.  Does not return.
// An exited process remains in the zombie state
// until its parent calls wait() to find out it exited.
void
exit(void)
{
801043a7:	55                   	push   %ebp
801043a8:	89 e5                	mov    %esp,%ebp
801043aa:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
801043ad:	e8 60 fb ff ff       	call   80103f12 <myproc>
801043b2:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct proc *p;
  int fd;

  if(curproc == initproc)
801043b5:	a1 74 94 11 80       	mov    0x80119474,%eax
801043ba:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801043bd:	75 0d                	jne    801043cc <exit+0x25>
    panic("init exiting");
801043bf:	83 ec 0c             	sub    $0xc,%esp
801043c2:	68 76 aa 10 80       	push   $0x8010aa76
801043c7:	e8 dd c1 ff ff       	call   801005a9 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
801043cc:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801043d3:	eb 3f                	jmp    80104414 <exit+0x6d>
    if(curproc->ofile[fd]){
801043d5:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043d8:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043db:	83 c2 08             	add    $0x8,%edx
801043de:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801043e2:	85 c0                	test   %eax,%eax
801043e4:	74 2a                	je     80104410 <exit+0x69>
      fileclose(curproc->ofile[fd]);
801043e6:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043e9:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043ec:	83 c2 08             	add    $0x8,%edx
801043ef:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801043f3:	83 ec 0c             	sub    $0xc,%esp
801043f6:	50                   	push   %eax
801043f7:	e8 a9 cc ff ff       	call   801010a5 <fileclose>
801043fc:	83 c4 10             	add    $0x10,%esp
      curproc->ofile[fd] = 0;
801043ff:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104402:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104405:	83 c2 08             	add    $0x8,%edx
80104408:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
8010440f:	00 
  for(fd = 0; fd < NOFILE; fd++){
80104410:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80104414:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
80104418:	7e bb                	jle    801043d5 <exit+0x2e>
    }
  }

  begin_op();
8010441a:	e8 01 f1 ff ff       	call   80103520 <begin_op>
  iput(curproc->cwd);
8010441f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104422:	8b 40 68             	mov    0x68(%eax),%eax
80104425:	83 ec 0c             	sub    $0xc,%esp
80104428:	50                   	push   %eax
80104429:	e8 25 d7 ff ff       	call   80101b53 <iput>
8010442e:	83 c4 10             	add    $0x10,%esp
  end_op();
80104431:	e8 76 f1 ff ff       	call   801035ac <end_op>
  curproc->cwd = 0;
80104436:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104439:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
80104440:	83 ec 0c             	sub    $0xc,%esp
80104443:	68 40 72 11 80       	push   $0x80117240
80104448:	e8 1c 0a 00 00       	call   80104e69 <acquire>
8010444d:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(curproc->parent);
80104450:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104453:	8b 40 14             	mov    0x14(%eax),%eax
80104456:	83 ec 0c             	sub    $0xc,%esp
80104459:	50                   	push   %eax
8010445a:	e8 8d 06 00 00       	call   80104aec <wakeup1>
8010445f:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104462:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80104469:	eb 3a                	jmp    801044a5 <exit+0xfe>
    if(p->parent == curproc){
8010446b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010446e:	8b 40 14             	mov    0x14(%eax),%eax
80104471:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80104474:	75 28                	jne    8010449e <exit+0xf7>
      p->parent = initproc;
80104476:	8b 15 74 94 11 80    	mov    0x80119474,%edx
8010447c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010447f:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
80104482:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104485:	8b 40 0c             	mov    0xc(%eax),%eax
80104488:	83 f8 05             	cmp    $0x5,%eax
8010448b:	75 11                	jne    8010449e <exit+0xf7>
        wakeup1(initproc);
8010448d:	a1 74 94 11 80       	mov    0x80119474,%eax
80104492:	83 ec 0c             	sub    $0xc,%esp
80104495:	50                   	push   %eax
80104496:	e8 51 06 00 00       	call   80104aec <wakeup1>
8010449b:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
8010449e:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
801044a5:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801044ac:	72 bd                	jb     8010446b <exit+0xc4>
    }
  }

  // Jump into the scheduler, never to return.
  curproc->state = ZOMBIE;
801044ae:	8b 45 ec             	mov    -0x14(%ebp),%eax
801044b1:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
801044b8:	e8 4f 04 00 00       	call   8010490c <sched>
  panic("zombie exit");
801044bd:	83 ec 0c             	sub    $0xc,%esp
801044c0:	68 83 aa 10 80       	push   $0x8010aa83
801044c5:	e8 df c0 ff ff       	call   801005a9 <panic>

801044ca <wait>:

// Wait for a child process to exit and return its pid.
// Return -1 if this process has no children.
int
wait(void)
{
801044ca:	55                   	push   %ebp
801044cb:	89 e5                	mov    %esp,%ebp
801044cd:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;
  struct proc *curproc = myproc();
801044d0:	e8 3d fa ff ff       	call   80103f12 <myproc>
801044d5:	89 45 ec             	mov    %eax,-0x14(%ebp)
  
  acquire(&ptable.lock);
801044d8:	83 ec 0c             	sub    $0xc,%esp
801044db:	68 40 72 11 80       	push   $0x80117240
801044e0:	e8 84 09 00 00       	call   80104e69 <acquire>
801044e5:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for exited children.
    havekids = 0;
801044e8:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801044ef:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
801044f6:	e9 a4 00 00 00       	jmp    8010459f <wait+0xd5>
      if(p->parent != curproc)
801044fb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044fe:	8b 40 14             	mov    0x14(%eax),%eax
80104501:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80104504:	0f 85 8d 00 00 00    	jne    80104597 <wait+0xcd>
        continue;
      havekids = 1;
8010450a:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
80104511:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104514:	8b 40 0c             	mov    0xc(%eax),%eax
80104517:	83 f8 05             	cmp    $0x5,%eax
8010451a:	75 7c                	jne    80104598 <wait+0xce>
        // Found one.
        pid = p->pid;
8010451c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010451f:	8b 40 10             	mov    0x10(%eax),%eax
80104522:	89 45 e8             	mov    %eax,-0x18(%ebp)
        kfree(p->kstack);
80104525:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104528:	8b 40 08             	mov    0x8(%eax),%eax
8010452b:	83 ec 0c             	sub    $0xc,%esp
8010452e:	50                   	push   %eax
8010452f:	e8 bc e6 ff ff       	call   80102bf0 <kfree>
80104534:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
80104537:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010453a:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        freevm(p->pgdir);
80104541:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104544:	8b 40 04             	mov    0x4(%eax),%eax
80104547:	83 ec 0c             	sub    $0xc,%esp
8010454a:	50                   	push   %eax
8010454b:	e8 7e 3b 00 00       	call   801080ce <freevm>
80104550:	83 c4 10             	add    $0x10,%esp
        p->pid = 0;
80104553:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104556:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
8010455d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104560:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
80104567:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010456a:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
8010456e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104571:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        p->state = UNUSED;
80104578:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010457b:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        release(&ptable.lock);
80104582:	83 ec 0c             	sub    $0xc,%esp
80104585:	68 40 72 11 80       	push   $0x80117240
8010458a:	e8 48 09 00 00       	call   80104ed7 <release>
8010458f:	83 c4 10             	add    $0x10,%esp
        return pid;
80104592:	8b 45 e8             	mov    -0x18(%ebp),%eax
80104595:	eb 54                	jmp    801045eb <wait+0x121>
        continue;
80104597:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104598:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
8010459f:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801045a6:	0f 82 4f ff ff ff    	jb     801044fb <wait+0x31>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || curproc->killed){
801045ac:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801045b0:	74 0a                	je     801045bc <wait+0xf2>
801045b2:	8b 45 ec             	mov    -0x14(%ebp),%eax
801045b5:	8b 40 24             	mov    0x24(%eax),%eax
801045b8:	85 c0                	test   %eax,%eax
801045ba:	74 17                	je     801045d3 <wait+0x109>
      release(&ptable.lock);
801045bc:	83 ec 0c             	sub    $0xc,%esp
801045bf:	68 40 72 11 80       	push   $0x80117240
801045c4:	e8 0e 09 00 00       	call   80104ed7 <release>
801045c9:	83 c4 10             	add    $0x10,%esp
      return -1;
801045cc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801045d1:	eb 18                	jmp    801045eb <wait+0x121>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(curproc, &ptable.lock);  //DOC: wait-sleep
801045d3:	83 ec 08             	sub    $0x8,%esp
801045d6:	68 40 72 11 80       	push   $0x80117240
801045db:	ff 75 ec             	push   -0x14(%ebp)
801045de:	e8 62 04 00 00       	call   80104a45 <sleep>
801045e3:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
801045e6:	e9 fd fe ff ff       	jmp    801044e8 <wait+0x1e>
  }
}
801045eb:	c9                   	leave
801045ec:	c3                   	ret

801045ed <exit2>:
// Lab 1: 새롭게 추가된 exit2 와 wait2
// ==========================================

void
exit2(int status)
{
801045ed:	55                   	push   %ebp
801045ee:	89 e5                	mov    %esp,%ebp
801045f0:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
801045f3:	e8 1a f9 ff ff       	call   80103f12 <myproc>
801045f8:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct proc *p;
  int fd;

  // 자식의 상태값을 내 PCB에 저장
  curproc->xstate = status;
801045fb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801045fe:	8b 55 08             	mov    0x8(%ebp),%edx
80104601:	89 50 7c             	mov    %edx,0x7c(%eax)

  if(curproc == initproc)
80104604:	a1 74 94 11 80       	mov    0x80119474,%eax
80104609:	39 45 ec             	cmp    %eax,-0x14(%ebp)
8010460c:	75 0d                	jne    8010461b <exit2+0x2e>
    panic("init exiting");
8010460e:	83 ec 0c             	sub    $0xc,%esp
80104611:	68 76 aa 10 80       	push   $0x8010aa76
80104616:	e8 8e bf ff ff       	call   801005a9 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
8010461b:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80104622:	eb 3f                	jmp    80104663 <exit2+0x76>
    if(curproc->ofile[fd]){
80104624:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104627:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010462a:	83 c2 08             	add    $0x8,%edx
8010462d:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104631:	85 c0                	test   %eax,%eax
80104633:	74 2a                	je     8010465f <exit2+0x72>
      fileclose(curproc->ofile[fd]);
80104635:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104638:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010463b:	83 c2 08             	add    $0x8,%edx
8010463e:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104642:	83 ec 0c             	sub    $0xc,%esp
80104645:	50                   	push   %eax
80104646:	e8 5a ca ff ff       	call   801010a5 <fileclose>
8010464b:	83 c4 10             	add    $0x10,%esp
      curproc->ofile[fd] = 0;
8010464e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104651:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104654:	83 c2 08             	add    $0x8,%edx
80104657:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
8010465e:	00 
  for(fd = 0; fd < NOFILE; fd++){
8010465f:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80104663:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
80104667:	7e bb                	jle    80104624 <exit2+0x37>
    }
  }

  begin_op();
80104669:	e8 b2 ee ff ff       	call   80103520 <begin_op>
  iput(curproc->cwd);
8010466e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104671:	8b 40 68             	mov    0x68(%eax),%eax
80104674:	83 ec 0c             	sub    $0xc,%esp
80104677:	50                   	push   %eax
80104678:	e8 d6 d4 ff ff       	call   80101b53 <iput>
8010467d:	83 c4 10             	add    $0x10,%esp
  end_op();
80104680:	e8 27 ef ff ff       	call   801035ac <end_op>
  curproc->cwd = 0;
80104685:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104688:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
8010468f:	83 ec 0c             	sub    $0xc,%esp
80104692:	68 40 72 11 80       	push   $0x80117240
80104697:	e8 cd 07 00 00       	call   80104e69 <acquire>
8010469c:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(curproc->parent);
8010469f:	8b 45 ec             	mov    -0x14(%ebp),%eax
801046a2:	8b 40 14             	mov    0x14(%eax),%eax
801046a5:	83 ec 0c             	sub    $0xc,%esp
801046a8:	50                   	push   %eax
801046a9:	e8 3e 04 00 00       	call   80104aec <wakeup1>
801046ae:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801046b1:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
801046b8:	eb 3a                	jmp    801046f4 <exit2+0x107>
    if(p->parent == curproc){
801046ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046bd:	8b 40 14             	mov    0x14(%eax),%eax
801046c0:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801046c3:	75 28                	jne    801046ed <exit2+0x100>
      p->parent = initproc;
801046c5:	8b 15 74 94 11 80    	mov    0x80119474,%edx
801046cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046ce:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
801046d1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046d4:	8b 40 0c             	mov    0xc(%eax),%eax
801046d7:	83 f8 05             	cmp    $0x5,%eax
801046da:	75 11                	jne    801046ed <exit2+0x100>
        wakeup1(initproc);
801046dc:	a1 74 94 11 80       	mov    0x80119474,%eax
801046e1:	83 ec 0c             	sub    $0xc,%esp
801046e4:	50                   	push   %eax
801046e5:	e8 02 04 00 00       	call   80104aec <wakeup1>
801046ea:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801046ed:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
801046f4:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801046fb:	72 bd                	jb     801046ba <exit2+0xcd>
    }
  }

  // Jump into the scheduler, never to return.
  curproc->state = ZOMBIE;
801046fd:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104700:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
80104707:	e8 00 02 00 00       	call   8010490c <sched>
  panic("zombie exit");
8010470c:	83 ec 0c             	sub    $0xc,%esp
8010470f:	68 83 aa 10 80       	push   $0x8010aa83
80104714:	e8 90 be ff ff       	call   801005a9 <panic>

80104719 <wait2>:
}

int
wait2(int *status)
{
80104719:	55                   	push   %ebp
8010471a:	89 e5                	mov    %esp,%ebp
8010471c:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;
  struct proc *curproc = myproc();
8010471f:	e8 ee f7 ff ff       	call   80103f12 <myproc>
80104724:	89 45 ec             	mov    %eax,-0x14(%ebp)

  acquire(&ptable.lock);
80104727:	83 ec 0c             	sub    $0xc,%esp
8010472a:	68 40 72 11 80       	push   $0x80117240
8010472f:	e8 35 07 00 00       	call   80104e69 <acquire>
80104734:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for exited children.
    havekids = 0;
80104737:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
8010473e:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80104745:	e9 b9 00 00 00       	jmp    80104803 <wait2+0xea>
      if(p->parent != curproc)
8010474a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010474d:	8b 40 14             	mov    0x14(%eax),%eax
80104750:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80104753:	0f 85 a2 00 00 00    	jne    801047fb <wait2+0xe2>
        continue;
      havekids = 1;
80104759:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
80104760:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104763:	8b 40 0c             	mov    0xc(%eax),%eax
80104766:	83 f8 05             	cmp    $0x5,%eax
80104769:	0f 85 8d 00 00 00    	jne    801047fc <wait2+0xe3>
        // Found one.
        pid = p->pid;
8010476f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104772:	8b 40 10             	mov    0x10(%eax),%eax
80104775:	89 45 e8             	mov    %eax,-0x18(%ebp)
        kfree(p->kstack);
80104778:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010477b:	8b 40 08             	mov    0x8(%eax),%eax
8010477e:	83 ec 0c             	sub    $0xc,%esp
80104781:	50                   	push   %eax
80104782:	e8 69 e4 ff ff       	call   80102bf0 <kfree>
80104787:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
8010478a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010478d:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        
        // 자식의 상태값을 부모가 준 포인터 주소에 복사!
        if(status != 0){
80104794:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80104798:	74 0b                	je     801047a5 <wait2+0x8c>
          *status = p->xstate; 
8010479a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010479d:	8b 50 7c             	mov    0x7c(%eax),%edx
801047a0:	8b 45 08             	mov    0x8(%ebp),%eax
801047a3:	89 10                	mov    %edx,(%eax)
        }

        freevm(p->pgdir);
801047a5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047a8:	8b 40 04             	mov    0x4(%eax),%eax
801047ab:	83 ec 0c             	sub    $0xc,%esp
801047ae:	50                   	push   %eax
801047af:	e8 1a 39 00 00       	call   801080ce <freevm>
801047b4:	83 c4 10             	add    $0x10,%esp
        p->pid = 0;
801047b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047ba:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
801047c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047c4:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
801047cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047ce:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
801047d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047d5:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        p->state = UNUSED;
801047dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047df:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        release(&ptable.lock);
801047e6:	83 ec 0c             	sub    $0xc,%esp
801047e9:	68 40 72 11 80       	push   $0x80117240
801047ee:	e8 e4 06 00 00       	call   80104ed7 <release>
801047f3:	83 c4 10             	add    $0x10,%esp
        return pid;
801047f6:	8b 45 e8             	mov    -0x18(%ebp),%eax
801047f9:	eb 54                	jmp    8010484f <wait2+0x136>
        continue;
801047fb:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801047fc:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
80104803:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
8010480a:	0f 82 3a ff ff ff    	jb     8010474a <wait2+0x31>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || curproc->killed){
80104810:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80104814:	74 0a                	je     80104820 <wait2+0x107>
80104816:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104819:	8b 40 24             	mov    0x24(%eax),%eax
8010481c:	85 c0                	test   %eax,%eax
8010481e:	74 17                	je     80104837 <wait2+0x11e>
      release(&ptable.lock);
80104820:	83 ec 0c             	sub    $0xc,%esp
80104823:	68 40 72 11 80       	push   $0x80117240
80104828:	e8 aa 06 00 00       	call   80104ed7 <release>
8010482d:	83 c4 10             	add    $0x10,%esp
      return -1;
80104830:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104835:	eb 18                	jmp    8010484f <wait2+0x136>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(curproc, &ptable.lock);  //DOC: wait-sleep
80104837:	83 ec 08             	sub    $0x8,%esp
8010483a:	68 40 72 11 80       	push   $0x80117240
8010483f:	ff 75 ec             	push   -0x14(%ebp)
80104842:	e8 fe 01 00 00       	call   80104a45 <sleep>
80104847:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
8010484a:	e9 e8 fe ff ff       	jmp    80104737 <wait2+0x1e>
  }
}
8010484f:	c9                   	leave
80104850:	c3                   	ret

80104851 <scheduler>:
//  - swtch to start running that process
//  - eventually that process transfers control
//      via swtch back to the scheduler.
void
scheduler(void)
{
80104851:	55                   	push   %ebp
80104852:	89 e5                	mov    %esp,%ebp
80104854:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  struct cpu *c = mycpu();
80104857:	e8 3e f6 ff ff       	call   80103e9a <mycpu>
8010485c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  c->proc = 0;
8010485f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104862:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
80104869:	00 00 00 
  
  for(;;){
    // Enable interrupts on this processor.
    sti();
8010486c:	e8 e9 f5 ff ff       	call   80103e5a <sti>

    // Loop over process table looking for process to run.
    acquire(&ptable.lock);
80104871:	83 ec 0c             	sub    $0xc,%esp
80104874:	68 40 72 11 80       	push   $0x80117240
80104879:	e8 eb 05 00 00       	call   80104e69 <acquire>
8010487e:	83 c4 10             	add    $0x10,%esp
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104881:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80104888:	eb 64                	jmp    801048ee <scheduler+0x9d>
      if(p->state != RUNNABLE)
8010488a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010488d:	8b 40 0c             	mov    0xc(%eax),%eax
80104890:	83 f8 03             	cmp    $0x3,%eax
80104893:	75 51                	jne    801048e6 <scheduler+0x95>
        continue;

      // Switch to chosen process.  It is the process's job
      // to release ptable.lock and then reacquire it
      // before jumping back to us.
      c->proc = p;
80104895:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104898:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010489b:	89 90 ac 00 00 00    	mov    %edx,0xac(%eax)
      switchuvm(p);
801048a1:	83 ec 0c             	sub    $0xc,%esp
801048a4:	ff 75 f4             	push   -0xc(%ebp)
801048a7:	e8 7d 33 00 00       	call   80107c29 <switchuvm>
801048ac:	83 c4 10             	add    $0x10,%esp
      p->state = RUNNING;
801048af:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048b2:	c7 40 0c 04 00 00 00 	movl   $0x4,0xc(%eax)

      swtch(&(c->scheduler), p->context);
801048b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048bc:	8b 40 1c             	mov    0x1c(%eax),%eax
801048bf:	8b 55 f0             	mov    -0x10(%ebp),%edx
801048c2:	83 c2 04             	add    $0x4,%edx
801048c5:	83 ec 08             	sub    $0x8,%esp
801048c8:	50                   	push   %eax
801048c9:	52                   	push   %edx
801048ca:	e8 85 0a 00 00       	call   80105354 <swtch>
801048cf:	83 c4 10             	add    $0x10,%esp
      switchkvm();
801048d2:	e8 39 33 00 00       	call   80107c10 <switchkvm>

      // Process is done running for now.
      // It should have changed its p->state before coming back.
      c->proc = 0;
801048d7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801048da:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
801048e1:	00 00 00 
801048e4:	eb 01                	jmp    801048e7 <scheduler+0x96>
        continue;
801048e6:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801048e7:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
801048ee:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
801048f5:	72 93                	jb     8010488a <scheduler+0x39>
    }
    release(&ptable.lock);
801048f7:	83 ec 0c             	sub    $0xc,%esp
801048fa:	68 40 72 11 80       	push   $0x80117240
801048ff:	e8 d3 05 00 00       	call   80104ed7 <release>
80104904:	83 c4 10             	add    $0x10,%esp
    sti();
80104907:	e9 60 ff ff ff       	jmp    8010486c <scheduler+0x1b>

8010490c <sched>:
// be proc->intena and proc->ncli, but that would
// break in the few places where a lock is held but
// there's no process.
void
sched(void)
{
8010490c:	55                   	push   %ebp
8010490d:	89 e5                	mov    %esp,%ebp
8010490f:	83 ec 18             	sub    $0x18,%esp
  int intena;
  struct proc *p = myproc();
80104912:	e8 fb f5 ff ff       	call   80103f12 <myproc>
80104917:	89 45 f4             	mov    %eax,-0xc(%ebp)

  if(!holding(&ptable.lock))
8010491a:	83 ec 0c             	sub    $0xc,%esp
8010491d:	68 40 72 11 80       	push   $0x80117240
80104922:	e8 7d 06 00 00       	call   80104fa4 <holding>
80104927:	83 c4 10             	add    $0x10,%esp
8010492a:	85 c0                	test   %eax,%eax
8010492c:	75 0d                	jne    8010493b <sched+0x2f>
    panic("sched ptable.lock");
8010492e:	83 ec 0c             	sub    $0xc,%esp
80104931:	68 8f aa 10 80       	push   $0x8010aa8f
80104936:	e8 6e bc ff ff       	call   801005a9 <panic>
  if(mycpu()->ncli != 1)
8010493b:	e8 5a f5 ff ff       	call   80103e9a <mycpu>
80104940:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80104946:	83 f8 01             	cmp    $0x1,%eax
80104949:	74 0d                	je     80104958 <sched+0x4c>
    panic("sched locks");
8010494b:	83 ec 0c             	sub    $0xc,%esp
8010494e:	68 a1 aa 10 80       	push   $0x8010aaa1
80104953:	e8 51 bc ff ff       	call   801005a9 <panic>
  if(p->state == RUNNING)
80104958:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010495b:	8b 40 0c             	mov    0xc(%eax),%eax
8010495e:	83 f8 04             	cmp    $0x4,%eax
80104961:	75 0d                	jne    80104970 <sched+0x64>
    panic("sched running");
80104963:	83 ec 0c             	sub    $0xc,%esp
80104966:	68 ad aa 10 80       	push   $0x8010aaad
8010496b:	e8 39 bc ff ff       	call   801005a9 <panic>
  if(readeflags()&FL_IF)
80104970:	e8 d5 f4 ff ff       	call   80103e4a <readeflags>
80104975:	25 00 02 00 00       	and    $0x200,%eax
8010497a:	85 c0                	test   %eax,%eax
8010497c:	74 0d                	je     8010498b <sched+0x7f>
    panic("sched interruptible");
8010497e:	83 ec 0c             	sub    $0xc,%esp
80104981:	68 bb aa 10 80       	push   $0x8010aabb
80104986:	e8 1e bc ff ff       	call   801005a9 <panic>
  intena = mycpu()->intena;
8010498b:	e8 0a f5 ff ff       	call   80103e9a <mycpu>
80104990:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
80104996:	89 45 f0             	mov    %eax,-0x10(%ebp)
  swtch(&p->context, mycpu()->scheduler);
80104999:	e8 fc f4 ff ff       	call   80103e9a <mycpu>
8010499e:	8b 40 04             	mov    0x4(%eax),%eax
801049a1:	8b 55 f4             	mov    -0xc(%ebp),%edx
801049a4:	83 c2 1c             	add    $0x1c,%edx
801049a7:	83 ec 08             	sub    $0x8,%esp
801049aa:	50                   	push   %eax
801049ab:	52                   	push   %edx
801049ac:	e8 a3 09 00 00       	call   80105354 <swtch>
801049b1:	83 c4 10             	add    $0x10,%esp
  mycpu()->intena = intena;
801049b4:	e8 e1 f4 ff ff       	call   80103e9a <mycpu>
801049b9:	8b 55 f0             	mov    -0x10(%ebp),%edx
801049bc:	89 90 a8 00 00 00    	mov    %edx,0xa8(%eax)
}
801049c2:	90                   	nop
801049c3:	c9                   	leave
801049c4:	c3                   	ret

801049c5 <yield>:

// Give up the CPU for one scheduling round.
void
yield(void)
{
801049c5:	55                   	push   %ebp
801049c6:	89 e5                	mov    %esp,%ebp
801049c8:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);  //DOC: yieldlock
801049cb:	83 ec 0c             	sub    $0xc,%esp
801049ce:	68 40 72 11 80       	push   $0x80117240
801049d3:	e8 91 04 00 00       	call   80104e69 <acquire>
801049d8:	83 c4 10             	add    $0x10,%esp
  myproc()->state = RUNNABLE;
801049db:	e8 32 f5 ff ff       	call   80103f12 <myproc>
801049e0:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  sched();
801049e7:	e8 20 ff ff ff       	call   8010490c <sched>
  release(&ptable.lock);
801049ec:	83 ec 0c             	sub    $0xc,%esp
801049ef:	68 40 72 11 80       	push   $0x80117240
801049f4:	e8 de 04 00 00       	call   80104ed7 <release>
801049f9:	83 c4 10             	add    $0x10,%esp
}
801049fc:	90                   	nop
801049fd:	c9                   	leave
801049fe:	c3                   	ret

801049ff <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch here.  "Return" to user space.
void
forkret(void)
{
801049ff:	55                   	push   %ebp
80104a00:	89 e5                	mov    %esp,%ebp
80104a02:	83 ec 08             	sub    $0x8,%esp
  static int first = 1;
  // Still holding ptable.lock from scheduler.
  release(&ptable.lock);
80104a05:	83 ec 0c             	sub    $0xc,%esp
80104a08:	68 40 72 11 80       	push   $0x80117240
80104a0d:	e8 c5 04 00 00       	call   80104ed7 <release>
80104a12:	83 c4 10             	add    $0x10,%esp

  if (first) {
80104a15:	a1 04 f0 10 80       	mov    0x8010f004,%eax
80104a1a:	85 c0                	test   %eax,%eax
80104a1c:	74 24                	je     80104a42 <forkret+0x43>
    // Some initialization functions must be run in the context
    // of a regular process (e.g., they call sleep), and thus cannot
    // be run from main().
    first = 0;
80104a1e:	c7 05 04 f0 10 80 00 	movl   $0x0,0x8010f004
80104a25:	00 00 00 
    iinit(ROOTDEV);
80104a28:	83 ec 0c             	sub    $0xc,%esp
80104a2b:	6a 01                	push   $0x1
80104a2d:	e8 4f cc ff ff       	call   80101681 <iinit>
80104a32:	83 c4 10             	add    $0x10,%esp
    initlog(ROOTDEV);
80104a35:	83 ec 0c             	sub    $0xc,%esp
80104a38:	6a 01                	push   $0x1
80104a3a:	e8 c2 e8 ff ff       	call   80103301 <initlog>
80104a3f:	83 c4 10             	add    $0x10,%esp
  }

  // Return to "caller", actually trapret (see allocproc).
}
80104a42:	90                   	nop
80104a43:	c9                   	leave
80104a44:	c3                   	ret

80104a45 <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
80104a45:	55                   	push   %ebp
80104a46:	89 e5                	mov    %esp,%ebp
80104a48:	83 ec 18             	sub    $0x18,%esp
  struct proc *p = myproc();
80104a4b:	e8 c2 f4 ff ff       	call   80103f12 <myproc>
80104a50:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  if(p == 0)
80104a53:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80104a57:	75 0d                	jne    80104a66 <sleep+0x21>
    panic("sleep");
80104a59:	83 ec 0c             	sub    $0xc,%esp
80104a5c:	68 cf aa 10 80       	push   $0x8010aacf
80104a61:	e8 43 bb ff ff       	call   801005a9 <panic>

  if(lk == 0)
80104a66:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80104a6a:	75 0d                	jne    80104a79 <sleep+0x34>
    panic("sleep without lk");
80104a6c:	83 ec 0c             	sub    $0xc,%esp
80104a6f:	68 d5 aa 10 80       	push   $0x8010aad5
80104a74:	e8 30 bb ff ff       	call   801005a9 <panic>
  // change p->state and then call sched.
  // Once we hold ptable.lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup runs with ptable.lock locked),
  // so it's okay to release lk.
  if(lk != &ptable.lock){  //DOC: sleeplock0
80104a79:	81 7d 0c 40 72 11 80 	cmpl   $0x80117240,0xc(%ebp)
80104a80:	74 1e                	je     80104aa0 <sleep+0x5b>
    acquire(&ptable.lock);  //DOC: sleeplock1
80104a82:	83 ec 0c             	sub    $0xc,%esp
80104a85:	68 40 72 11 80       	push   $0x80117240
80104a8a:	e8 da 03 00 00       	call   80104e69 <acquire>
80104a8f:	83 c4 10             	add    $0x10,%esp
    release(lk);
80104a92:	83 ec 0c             	sub    $0xc,%esp
80104a95:	ff 75 0c             	push   0xc(%ebp)
80104a98:	e8 3a 04 00 00       	call   80104ed7 <release>
80104a9d:	83 c4 10             	add    $0x10,%esp
  }
  // Go to sleep.
  p->chan = chan;
80104aa0:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104aa3:	8b 55 08             	mov    0x8(%ebp),%edx
80104aa6:	89 50 20             	mov    %edx,0x20(%eax)
  p->state = SLEEPING;
80104aa9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104aac:	c7 40 0c 02 00 00 00 	movl   $0x2,0xc(%eax)

  sched();
80104ab3:	e8 54 fe ff ff       	call   8010490c <sched>

  // Tidy up.
  p->chan = 0;
80104ab8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104abb:	c7 40 20 00 00 00 00 	movl   $0x0,0x20(%eax)

  // Reacquire original lock.
  if(lk != &ptable.lock){  //DOC: sleeplock2
80104ac2:	81 7d 0c 40 72 11 80 	cmpl   $0x80117240,0xc(%ebp)
80104ac9:	74 1e                	je     80104ae9 <sleep+0xa4>
    release(&ptable.lock);
80104acb:	83 ec 0c             	sub    $0xc,%esp
80104ace:	68 40 72 11 80       	push   $0x80117240
80104ad3:	e8 ff 03 00 00       	call   80104ed7 <release>
80104ad8:	83 c4 10             	add    $0x10,%esp
    acquire(lk);
80104adb:	83 ec 0c             	sub    $0xc,%esp
80104ade:	ff 75 0c             	push   0xc(%ebp)
80104ae1:	e8 83 03 00 00       	call   80104e69 <acquire>
80104ae6:	83 c4 10             	add    $0x10,%esp
  }
}
80104ae9:	90                   	nop
80104aea:	c9                   	leave
80104aeb:	c3                   	ret

80104aec <wakeup1>:
//PAGEBREAK!
// Wake up all processes sleeping on chan.
// The ptable lock must be held.
static void
wakeup1(void *chan)
{
80104aec:	55                   	push   %ebp
80104aed:	89 e5                	mov    %esp,%ebp
80104aef:	83 ec 10             	sub    $0x10,%esp
  struct proc *p;

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104af2:	c7 45 fc 74 72 11 80 	movl   $0x80117274,-0x4(%ebp)
80104af9:	eb 27                	jmp    80104b22 <wakeup1+0x36>
    if(p->state == SLEEPING && p->chan == chan)
80104afb:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104afe:	8b 40 0c             	mov    0xc(%eax),%eax
80104b01:	83 f8 02             	cmp    $0x2,%eax
80104b04:	75 15                	jne    80104b1b <wakeup1+0x2f>
80104b06:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104b09:	8b 40 20             	mov    0x20(%eax),%eax
80104b0c:	39 45 08             	cmp    %eax,0x8(%ebp)
80104b0f:	75 0a                	jne    80104b1b <wakeup1+0x2f>
      p->state = RUNNABLE;
80104b11:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104b14:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104b1b:	81 45 fc 88 00 00 00 	addl   $0x88,-0x4(%ebp)
80104b22:	81 7d fc 74 94 11 80 	cmpl   $0x80119474,-0x4(%ebp)
80104b29:	72 d0                	jb     80104afb <wakeup1+0xf>
}
80104b2b:	90                   	nop
80104b2c:	90                   	nop
80104b2d:	c9                   	leave
80104b2e:	c3                   	ret

80104b2f <wakeup>:

// Wake up all processes sleeping on chan.
void
wakeup(void *chan)
{
80104b2f:	55                   	push   %ebp
80104b30:	89 e5                	mov    %esp,%ebp
80104b32:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);
80104b35:	83 ec 0c             	sub    $0xc,%esp
80104b38:	68 40 72 11 80       	push   $0x80117240
80104b3d:	e8 27 03 00 00       	call   80104e69 <acquire>
80104b42:	83 c4 10             	add    $0x10,%esp
  wakeup1(chan);
80104b45:	83 ec 0c             	sub    $0xc,%esp
80104b48:	ff 75 08             	push   0x8(%ebp)
80104b4b:	e8 9c ff ff ff       	call   80104aec <wakeup1>
80104b50:	83 c4 10             	add    $0x10,%esp
  release(&ptable.lock);
80104b53:	83 ec 0c             	sub    $0xc,%esp
80104b56:	68 40 72 11 80       	push   $0x80117240
80104b5b:	e8 77 03 00 00       	call   80104ed7 <release>
80104b60:	83 c4 10             	add    $0x10,%esp
}
80104b63:	90                   	nop
80104b64:	c9                   	leave
80104b65:	c3                   	ret

80104b66 <kill>:
// Kill the process with the given pid.
// Process won't exit until it returns
// to user space (see trap in trap.c).
int
kill(int pid)
{
80104b66:	55                   	push   %ebp
80104b67:	89 e5                	mov    %esp,%ebp
80104b69:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;

  acquire(&ptable.lock);
80104b6c:	83 ec 0c             	sub    $0xc,%esp
80104b6f:	68 40 72 11 80       	push   $0x80117240
80104b74:	e8 f0 02 00 00       	call   80104e69 <acquire>
80104b79:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104b7c:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80104b83:	eb 48                	jmp    80104bcd <kill+0x67>
    if(p->pid == pid){
80104b85:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b88:	8b 40 10             	mov    0x10(%eax),%eax
80104b8b:	39 45 08             	cmp    %eax,0x8(%ebp)
80104b8e:	75 36                	jne    80104bc6 <kill+0x60>
      p->killed = 1;
80104b90:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b93:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
      // Wake process from sleep if necessary.
      if(p->state == SLEEPING)
80104b9a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b9d:	8b 40 0c             	mov    0xc(%eax),%eax
80104ba0:	83 f8 02             	cmp    $0x2,%eax
80104ba3:	75 0a                	jne    80104baf <kill+0x49>
        p->state = RUNNABLE;
80104ba5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104ba8:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
      release(&ptable.lock);
80104baf:	83 ec 0c             	sub    $0xc,%esp
80104bb2:	68 40 72 11 80       	push   $0x80117240
80104bb7:	e8 1b 03 00 00       	call   80104ed7 <release>
80104bbc:	83 c4 10             	add    $0x10,%esp
      return 0;
80104bbf:	b8 00 00 00 00       	mov    $0x0,%eax
80104bc4:	eb 25                	jmp    80104beb <kill+0x85>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104bc6:	81 45 f4 88 00 00 00 	addl   $0x88,-0xc(%ebp)
80104bcd:	81 7d f4 74 94 11 80 	cmpl   $0x80119474,-0xc(%ebp)
80104bd4:	72 af                	jb     80104b85 <kill+0x1f>
    }
  }
  release(&ptable.lock);
80104bd6:	83 ec 0c             	sub    $0xc,%esp
80104bd9:	68 40 72 11 80       	push   $0x80117240
80104bde:	e8 f4 02 00 00       	call   80104ed7 <release>
80104be3:	83 c4 10             	add    $0x10,%esp
  return -1;
80104be6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80104beb:	c9                   	leave
80104bec:	c3                   	ret

80104bed <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
80104bed:	55                   	push   %ebp
80104bee:	89 e5                	mov    %esp,%ebp
80104bf0:	83 ec 48             	sub    $0x48,%esp
  int i;
  struct proc *p;
  char *state;
  uint pc[10];

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104bf3:	c7 45 f0 74 72 11 80 	movl   $0x80117274,-0x10(%ebp)
80104bfa:	e9 da 00 00 00       	jmp    80104cd9 <procdump+0xec>
    if(p->state == UNUSED)
80104bff:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c02:	8b 40 0c             	mov    0xc(%eax),%eax
80104c05:	85 c0                	test   %eax,%eax
80104c07:	0f 84 c4 00 00 00    	je     80104cd1 <procdump+0xe4>
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
80104c0d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c10:	8b 40 0c             	mov    0xc(%eax),%eax
80104c13:	83 f8 05             	cmp    $0x5,%eax
80104c16:	77 23                	ja     80104c3b <procdump+0x4e>
80104c18:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c1b:	8b 40 0c             	mov    0xc(%eax),%eax
80104c1e:	8b 04 85 08 f0 10 80 	mov    -0x7fef0ff8(,%eax,4),%eax
80104c25:	85 c0                	test   %eax,%eax
80104c27:	74 12                	je     80104c3b <procdump+0x4e>
      state = states[p->state];
80104c29:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c2c:	8b 40 0c             	mov    0xc(%eax),%eax
80104c2f:	8b 04 85 08 f0 10 80 	mov    -0x7fef0ff8(,%eax,4),%eax
80104c36:	89 45 ec             	mov    %eax,-0x14(%ebp)
80104c39:	eb 07                	jmp    80104c42 <procdump+0x55>
    else
      state = "???";
80104c3b:	c7 45 ec e6 aa 10 80 	movl   $0x8010aae6,-0x14(%ebp)
    cprintf("%d %s %s", p->pid, state, p->name);
80104c42:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c45:	8d 50 6c             	lea    0x6c(%eax),%edx
80104c48:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c4b:	8b 40 10             	mov    0x10(%eax),%eax
80104c4e:	52                   	push   %edx
80104c4f:	ff 75 ec             	push   -0x14(%ebp)
80104c52:	50                   	push   %eax
80104c53:	68 ea aa 10 80       	push   $0x8010aaea
80104c58:	e8 97 b7 ff ff       	call   801003f4 <cprintf>
80104c5d:	83 c4 10             	add    $0x10,%esp
    if(p->state == SLEEPING){
80104c60:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c63:	8b 40 0c             	mov    0xc(%eax),%eax
80104c66:	83 f8 02             	cmp    $0x2,%eax
80104c69:	75 54                	jne    80104cbf <procdump+0xd2>
      getcallerpcs((uint*)p->context->ebp+2, pc);
80104c6b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104c6e:	8b 40 1c             	mov    0x1c(%eax),%eax
80104c71:	8b 40 0c             	mov    0xc(%eax),%eax
80104c74:	83 c0 08             	add    $0x8,%eax
80104c77:	89 c2                	mov    %eax,%edx
80104c79:	83 ec 08             	sub    $0x8,%esp
80104c7c:	8d 45 c4             	lea    -0x3c(%ebp),%eax
80104c7f:	50                   	push   %eax
80104c80:	52                   	push   %edx
80104c81:	e8 a3 02 00 00       	call   80104f29 <getcallerpcs>
80104c86:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
80104c89:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80104c90:	eb 1c                	jmp    80104cae <procdump+0xc1>
        cprintf(" %p", pc[i]);
80104c92:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c95:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
80104c99:	83 ec 08             	sub    $0x8,%esp
80104c9c:	50                   	push   %eax
80104c9d:	68 f3 aa 10 80       	push   $0x8010aaf3
80104ca2:	e8 4d b7 ff ff       	call   801003f4 <cprintf>
80104ca7:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
80104caa:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80104cae:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
80104cb2:	7f 0b                	jg     80104cbf <procdump+0xd2>
80104cb4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cb7:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
80104cbb:	85 c0                	test   %eax,%eax
80104cbd:	75 d3                	jne    80104c92 <procdump+0xa5>
    }
    cprintf("\n");
80104cbf:	83 ec 0c             	sub    $0xc,%esp
80104cc2:	68 f7 aa 10 80       	push   $0x8010aaf7
80104cc7:	e8 28 b7 ff ff       	call   801003f4 <cprintf>
80104ccc:	83 c4 10             	add    $0x10,%esp
80104ccf:	eb 01                	jmp    80104cd2 <procdump+0xe5>
      continue;
80104cd1:	90                   	nop
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104cd2:	81 45 f0 88 00 00 00 	addl   $0x88,-0x10(%ebp)
80104cd9:	81 7d f0 74 94 11 80 	cmpl   $0x80119474,-0x10(%ebp)
80104ce0:	0f 82 19 ff ff ff    	jb     80104bff <procdump+0x12>
  }
}
80104ce6:	90                   	nop
80104ce7:	90                   	nop
80104ce8:	c9                   	leave
80104ce9:	c3                   	ret

80104cea <initsleeplock>:
#include "spinlock.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
80104cea:	55                   	push   %ebp
80104ceb:	89 e5                	mov    %esp,%ebp
80104ced:	83 ec 08             	sub    $0x8,%esp
  initlock(&lk->lk, "sleep lock");
80104cf0:	8b 45 08             	mov    0x8(%ebp),%eax
80104cf3:	83 c0 04             	add    $0x4,%eax
80104cf6:	83 ec 08             	sub    $0x8,%esp
80104cf9:	68 23 ab 10 80       	push   $0x8010ab23
80104cfe:	50                   	push   %eax
80104cff:	e8 43 01 00 00       	call   80104e47 <initlock>
80104d04:	83 c4 10             	add    $0x10,%esp
  lk->name = name;
80104d07:	8b 45 08             	mov    0x8(%ebp),%eax
80104d0a:	8b 55 0c             	mov    0xc(%ebp),%edx
80104d0d:	89 50 38             	mov    %edx,0x38(%eax)
  lk->locked = 0;
80104d10:	8b 45 08             	mov    0x8(%ebp),%eax
80104d13:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->pid = 0;
80104d19:	8b 45 08             	mov    0x8(%ebp),%eax
80104d1c:	c7 40 3c 00 00 00 00 	movl   $0x0,0x3c(%eax)
}
80104d23:	90                   	nop
80104d24:	c9                   	leave
80104d25:	c3                   	ret

80104d26 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
80104d26:	55                   	push   %ebp
80104d27:	89 e5                	mov    %esp,%ebp
80104d29:	83 ec 08             	sub    $0x8,%esp
  acquire(&lk->lk);
80104d2c:	8b 45 08             	mov    0x8(%ebp),%eax
80104d2f:	83 c0 04             	add    $0x4,%eax
80104d32:	83 ec 0c             	sub    $0xc,%esp
80104d35:	50                   	push   %eax
80104d36:	e8 2e 01 00 00       	call   80104e69 <acquire>
80104d3b:	83 c4 10             	add    $0x10,%esp
  while (lk->locked) {
80104d3e:	eb 15                	jmp    80104d55 <acquiresleep+0x2f>
    sleep(lk, &lk->lk);
80104d40:	8b 45 08             	mov    0x8(%ebp),%eax
80104d43:	83 c0 04             	add    $0x4,%eax
80104d46:	83 ec 08             	sub    $0x8,%esp
80104d49:	50                   	push   %eax
80104d4a:	ff 75 08             	push   0x8(%ebp)
80104d4d:	e8 f3 fc ff ff       	call   80104a45 <sleep>
80104d52:	83 c4 10             	add    $0x10,%esp
  while (lk->locked) {
80104d55:	8b 45 08             	mov    0x8(%ebp),%eax
80104d58:	8b 00                	mov    (%eax),%eax
80104d5a:	85 c0                	test   %eax,%eax
80104d5c:	75 e2                	jne    80104d40 <acquiresleep+0x1a>
  }
  lk->locked = 1;
80104d5e:	8b 45 08             	mov    0x8(%ebp),%eax
80104d61:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  lk->pid = myproc()->pid;
80104d67:	e8 a6 f1 ff ff       	call   80103f12 <myproc>
80104d6c:	8b 50 10             	mov    0x10(%eax),%edx
80104d6f:	8b 45 08             	mov    0x8(%ebp),%eax
80104d72:	89 50 3c             	mov    %edx,0x3c(%eax)
  release(&lk->lk);
80104d75:	8b 45 08             	mov    0x8(%ebp),%eax
80104d78:	83 c0 04             	add    $0x4,%eax
80104d7b:	83 ec 0c             	sub    $0xc,%esp
80104d7e:	50                   	push   %eax
80104d7f:	e8 53 01 00 00       	call   80104ed7 <release>
80104d84:	83 c4 10             	add    $0x10,%esp
}
80104d87:	90                   	nop
80104d88:	c9                   	leave
80104d89:	c3                   	ret

80104d8a <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
80104d8a:	55                   	push   %ebp
80104d8b:	89 e5                	mov    %esp,%ebp
80104d8d:	83 ec 08             	sub    $0x8,%esp
  acquire(&lk->lk);
80104d90:	8b 45 08             	mov    0x8(%ebp),%eax
80104d93:	83 c0 04             	add    $0x4,%eax
80104d96:	83 ec 0c             	sub    $0xc,%esp
80104d99:	50                   	push   %eax
80104d9a:	e8 ca 00 00 00       	call   80104e69 <acquire>
80104d9f:	83 c4 10             	add    $0x10,%esp
  lk->locked = 0;
80104da2:	8b 45 08             	mov    0x8(%ebp),%eax
80104da5:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->pid = 0;
80104dab:	8b 45 08             	mov    0x8(%ebp),%eax
80104dae:	c7 40 3c 00 00 00 00 	movl   $0x0,0x3c(%eax)
  wakeup(lk);
80104db5:	83 ec 0c             	sub    $0xc,%esp
80104db8:	ff 75 08             	push   0x8(%ebp)
80104dbb:	e8 6f fd ff ff       	call   80104b2f <wakeup>
80104dc0:	83 c4 10             	add    $0x10,%esp
  release(&lk->lk);
80104dc3:	8b 45 08             	mov    0x8(%ebp),%eax
80104dc6:	83 c0 04             	add    $0x4,%eax
80104dc9:	83 ec 0c             	sub    $0xc,%esp
80104dcc:	50                   	push   %eax
80104dcd:	e8 05 01 00 00       	call   80104ed7 <release>
80104dd2:	83 c4 10             	add    $0x10,%esp
}
80104dd5:	90                   	nop
80104dd6:	c9                   	leave
80104dd7:	c3                   	ret

80104dd8 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
80104dd8:	55                   	push   %ebp
80104dd9:	89 e5                	mov    %esp,%ebp
80104ddb:	83 ec 18             	sub    $0x18,%esp
  int r;
  
  acquire(&lk->lk);
80104dde:	8b 45 08             	mov    0x8(%ebp),%eax
80104de1:	83 c0 04             	add    $0x4,%eax
80104de4:	83 ec 0c             	sub    $0xc,%esp
80104de7:	50                   	push   %eax
80104de8:	e8 7c 00 00 00       	call   80104e69 <acquire>
80104ded:	83 c4 10             	add    $0x10,%esp
  r = lk->locked;
80104df0:	8b 45 08             	mov    0x8(%ebp),%eax
80104df3:	8b 00                	mov    (%eax),%eax
80104df5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&lk->lk);
80104df8:	8b 45 08             	mov    0x8(%ebp),%eax
80104dfb:	83 c0 04             	add    $0x4,%eax
80104dfe:	83 ec 0c             	sub    $0xc,%esp
80104e01:	50                   	push   %eax
80104e02:	e8 d0 00 00 00       	call   80104ed7 <release>
80104e07:	83 c4 10             	add    $0x10,%esp
  return r;
80104e0a:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80104e0d:	c9                   	leave
80104e0e:	c3                   	ret

80104e0f <readeflags>:
{
80104e0f:	55                   	push   %ebp
80104e10:	89 e5                	mov    %esp,%ebp
80104e12:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80104e15:	9c                   	pushf
80104e16:	58                   	pop    %eax
80104e17:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80104e1a:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80104e1d:	c9                   	leave
80104e1e:	c3                   	ret

80104e1f <cli>:
{
80104e1f:	55                   	push   %ebp
80104e20:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
80104e22:	fa                   	cli
}
80104e23:	90                   	nop
80104e24:	5d                   	pop    %ebp
80104e25:	c3                   	ret

80104e26 <sti>:
{
80104e26:	55                   	push   %ebp
80104e27:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80104e29:	fb                   	sti
}
80104e2a:	90                   	nop
80104e2b:	5d                   	pop    %ebp
80104e2c:	c3                   	ret

80104e2d <xchg>:
{
80104e2d:	55                   	push   %ebp
80104e2e:	89 e5                	mov    %esp,%ebp
80104e30:	83 ec 10             	sub    $0x10,%esp
  asm volatile("lock; xchgl %0, %1" :
80104e33:	8b 55 08             	mov    0x8(%ebp),%edx
80104e36:	8b 45 0c             	mov    0xc(%ebp),%eax
80104e39:	8b 4d 08             	mov    0x8(%ebp),%ecx
80104e3c:	f0 87 02             	lock xchg %eax,(%edx)
80104e3f:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return result;
80104e42:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80104e45:	c9                   	leave
80104e46:	c3                   	ret

80104e47 <initlock>:
#include "proc.h"
#include "spinlock.h"

void
initlock(struct spinlock *lk, char *name)
{
80104e47:	55                   	push   %ebp
80104e48:	89 e5                	mov    %esp,%ebp
  lk->name = name;
80104e4a:	8b 45 08             	mov    0x8(%ebp),%eax
80104e4d:	8b 55 0c             	mov    0xc(%ebp),%edx
80104e50:	89 50 04             	mov    %edx,0x4(%eax)
  lk->locked = 0;
80104e53:	8b 45 08             	mov    0x8(%ebp),%eax
80104e56:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->cpu = 0;
80104e5c:	8b 45 08             	mov    0x8(%ebp),%eax
80104e5f:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
}
80104e66:	90                   	nop
80104e67:	5d                   	pop    %ebp
80104e68:	c3                   	ret

80104e69 <acquire>:
// Loops (spins) until the lock is acquired.
// Holding a lock for a long time may cause
// other CPUs to waste time spinning to acquire it.
void
acquire(struct spinlock *lk)
{
80104e69:	55                   	push   %ebp
80104e6a:	89 e5                	mov    %esp,%ebp
80104e6c:	53                   	push   %ebx
80104e6d:	83 ec 04             	sub    $0x4,%esp
  pushcli(); // disable interrupts to avoid deadlock.
80104e70:	e8 5f 01 00 00       	call   80104fd4 <pushcli>
  if(holding(lk)){
80104e75:	8b 45 08             	mov    0x8(%ebp),%eax
80104e78:	83 ec 0c             	sub    $0xc,%esp
80104e7b:	50                   	push   %eax
80104e7c:	e8 23 01 00 00       	call   80104fa4 <holding>
80104e81:	83 c4 10             	add    $0x10,%esp
80104e84:	85 c0                	test   %eax,%eax
80104e86:	74 0d                	je     80104e95 <acquire+0x2c>
    panic("acquire");
80104e88:	83 ec 0c             	sub    $0xc,%esp
80104e8b:	68 2e ab 10 80       	push   $0x8010ab2e
80104e90:	e8 14 b7 ff ff       	call   801005a9 <panic>
  }

  // The xchg is atomic.
  while(xchg(&lk->locked, 1) != 0)
80104e95:	90                   	nop
80104e96:	8b 45 08             	mov    0x8(%ebp),%eax
80104e99:	83 ec 08             	sub    $0x8,%esp
80104e9c:	6a 01                	push   $0x1
80104e9e:	50                   	push   %eax
80104e9f:	e8 89 ff ff ff       	call   80104e2d <xchg>
80104ea4:	83 c4 10             	add    $0x10,%esp
80104ea7:	85 c0                	test   %eax,%eax
80104ea9:	75 eb                	jne    80104e96 <acquire+0x2d>
    ;

  // Tell the C compiler and the processor to not move loads or stores
  // past this point, to ensure that the critical section's memory
  // references happen after the lock is acquired.
  __sync_synchronize();
80104eab:	f0 83 0c 24 00       	lock orl $0x0,(%esp)

  // Record info about lock acquisition for debugging.
  lk->cpu = mycpu();
80104eb0:	8b 5d 08             	mov    0x8(%ebp),%ebx
80104eb3:	e8 e2 ef ff ff       	call   80103e9a <mycpu>
80104eb8:	89 43 08             	mov    %eax,0x8(%ebx)
  getcallerpcs(&lk, lk->pcs);
80104ebb:	8b 45 08             	mov    0x8(%ebp),%eax
80104ebe:	83 c0 0c             	add    $0xc,%eax
80104ec1:	83 ec 08             	sub    $0x8,%esp
80104ec4:	50                   	push   %eax
80104ec5:	8d 45 08             	lea    0x8(%ebp),%eax
80104ec8:	50                   	push   %eax
80104ec9:	e8 5b 00 00 00       	call   80104f29 <getcallerpcs>
80104ece:	83 c4 10             	add    $0x10,%esp
}
80104ed1:	90                   	nop
80104ed2:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104ed5:	c9                   	leave
80104ed6:	c3                   	ret

80104ed7 <release>:

// Release the lock.
void
release(struct spinlock *lk)
{
80104ed7:	55                   	push   %ebp
80104ed8:	89 e5                	mov    %esp,%ebp
80104eda:	83 ec 08             	sub    $0x8,%esp
  if(!holding(lk))
80104edd:	83 ec 0c             	sub    $0xc,%esp
80104ee0:	ff 75 08             	push   0x8(%ebp)
80104ee3:	e8 bc 00 00 00       	call   80104fa4 <holding>
80104ee8:	83 c4 10             	add    $0x10,%esp
80104eeb:	85 c0                	test   %eax,%eax
80104eed:	75 0d                	jne    80104efc <release+0x25>
    panic("release");
80104eef:	83 ec 0c             	sub    $0xc,%esp
80104ef2:	68 36 ab 10 80       	push   $0x8010ab36
80104ef7:	e8 ad b6 ff ff       	call   801005a9 <panic>

  lk->pcs[0] = 0;
80104efc:	8b 45 08             	mov    0x8(%ebp),%eax
80104eff:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
  lk->cpu = 0;
80104f06:	8b 45 08             	mov    0x8(%ebp),%eax
80104f09:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
  // Tell the C compiler and the processor to not move loads or stores
  // past this point, to ensure that all the stores in the critical
  // section are visible to other cores before the lock is released.
  // Both the C compiler and the hardware may re-order loads and
  // stores; __sync_synchronize() tells them both not to.
  __sync_synchronize();
80104f10:	f0 83 0c 24 00       	lock orl $0x0,(%esp)

  // Release the lock, equivalent to lk->locked = 0.
  // This code can't use a C assignment, since it might
  // not be atomic. A real OS would use C atomics here.
  asm volatile("movl $0, %0" : "+m" (lk->locked) : );
80104f15:	8b 45 08             	mov    0x8(%ebp),%eax
80104f18:	8b 55 08             	mov    0x8(%ebp),%edx
80104f1b:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  popcli();
80104f21:	e8 fb 00 00 00       	call   80105021 <popcli>
}
80104f26:	90                   	nop
80104f27:	c9                   	leave
80104f28:	c3                   	ret

80104f29 <getcallerpcs>:

// Record the current call stack in pcs[] by following the %ebp chain.
void
getcallerpcs(void *v, uint pcs[])
{
80104f29:	55                   	push   %ebp
80104f2a:	89 e5                	mov    %esp,%ebp
80104f2c:	83 ec 10             	sub    $0x10,%esp
  uint *ebp;
  int i;

  ebp = (uint*)v - 2;
80104f2f:	8b 45 08             	mov    0x8(%ebp),%eax
80104f32:	83 e8 08             	sub    $0x8,%eax
80104f35:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80104f38:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80104f3f:	eb 38                	jmp    80104f79 <getcallerpcs+0x50>
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
80104f41:	83 7d fc 00          	cmpl   $0x0,-0x4(%ebp)
80104f45:	74 53                	je     80104f9a <getcallerpcs+0x71>
80104f47:	81 7d fc ff ff ff 7f 	cmpl   $0x7fffffff,-0x4(%ebp)
80104f4e:	76 4a                	jbe    80104f9a <getcallerpcs+0x71>
80104f50:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%ebp)
80104f54:	74 44                	je     80104f9a <getcallerpcs+0x71>
      break;
    pcs[i] = ebp[1];     // saved %eip
80104f56:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104f59:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80104f60:	8b 45 0c             	mov    0xc(%ebp),%eax
80104f63:	01 c2                	add    %eax,%edx
80104f65:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104f68:	8b 40 04             	mov    0x4(%eax),%eax
80104f6b:	89 02                	mov    %eax,(%edx)
    ebp = (uint*)ebp[0]; // saved %ebp
80104f6d:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104f70:	8b 00                	mov    (%eax),%eax
80104f72:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80104f75:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80104f79:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80104f7d:	7e c2                	jle    80104f41 <getcallerpcs+0x18>
  }
  for(; i < 10; i++)
80104f7f:	eb 19                	jmp    80104f9a <getcallerpcs+0x71>
    pcs[i] = 0;
80104f81:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104f84:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80104f8b:	8b 45 0c             	mov    0xc(%ebp),%eax
80104f8e:	01 d0                	add    %edx,%eax
80104f90:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
80104f96:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80104f9a:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80104f9e:	7e e1                	jle    80104f81 <getcallerpcs+0x58>
}
80104fa0:	90                   	nop
80104fa1:	90                   	nop
80104fa2:	c9                   	leave
80104fa3:	c3                   	ret

80104fa4 <holding>:

// Check whether this cpu is holding the lock.
int
holding(struct spinlock *lock)
{
80104fa4:	55                   	push   %ebp
80104fa5:	89 e5                	mov    %esp,%ebp
80104fa7:	53                   	push   %ebx
80104fa8:	83 ec 04             	sub    $0x4,%esp
  return lock->locked && lock->cpu == mycpu();
80104fab:	8b 45 08             	mov    0x8(%ebp),%eax
80104fae:	8b 00                	mov    (%eax),%eax
80104fb0:	85 c0                	test   %eax,%eax
80104fb2:	74 16                	je     80104fca <holding+0x26>
80104fb4:	8b 45 08             	mov    0x8(%ebp),%eax
80104fb7:	8b 58 08             	mov    0x8(%eax),%ebx
80104fba:	e8 db ee ff ff       	call   80103e9a <mycpu>
80104fbf:	39 c3                	cmp    %eax,%ebx
80104fc1:	75 07                	jne    80104fca <holding+0x26>
80104fc3:	b8 01 00 00 00       	mov    $0x1,%eax
80104fc8:	eb 05                	jmp    80104fcf <holding+0x2b>
80104fca:	b8 00 00 00 00       	mov    $0x0,%eax
}
80104fcf:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104fd2:	c9                   	leave
80104fd3:	c3                   	ret

80104fd4 <pushcli>:
// it takes two popcli to undo two pushcli.  Also, if interrupts
// are off, then pushcli, popcli leaves them off.

void
pushcli(void)
{
80104fd4:	55                   	push   %ebp
80104fd5:	89 e5                	mov    %esp,%ebp
80104fd7:	83 ec 18             	sub    $0x18,%esp
  int eflags;

  eflags = readeflags();
80104fda:	e8 30 fe ff ff       	call   80104e0f <readeflags>
80104fdf:	89 45 f4             	mov    %eax,-0xc(%ebp)
  cli();
80104fe2:	e8 38 fe ff ff       	call   80104e1f <cli>
  if(mycpu()->ncli == 0)
80104fe7:	e8 ae ee ff ff       	call   80103e9a <mycpu>
80104fec:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80104ff2:	85 c0                	test   %eax,%eax
80104ff4:	75 14                	jne    8010500a <pushcli+0x36>
    mycpu()->intena = eflags & FL_IF;
80104ff6:	e8 9f ee ff ff       	call   80103e9a <mycpu>
80104ffb:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104ffe:	81 e2 00 02 00 00    	and    $0x200,%edx
80105004:	89 90 a8 00 00 00    	mov    %edx,0xa8(%eax)
  mycpu()->ncli += 1;
8010500a:	e8 8b ee ff ff       	call   80103e9a <mycpu>
8010500f:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
80105015:	83 c2 01             	add    $0x1,%edx
80105018:	89 90 a4 00 00 00    	mov    %edx,0xa4(%eax)
}
8010501e:	90                   	nop
8010501f:	c9                   	leave
80105020:	c3                   	ret

80105021 <popcli>:

void
popcli(void)
{
80105021:	55                   	push   %ebp
80105022:	89 e5                	mov    %esp,%ebp
80105024:	83 ec 08             	sub    $0x8,%esp
  if(readeflags()&FL_IF)
80105027:	e8 e3 fd ff ff       	call   80104e0f <readeflags>
8010502c:	25 00 02 00 00       	and    $0x200,%eax
80105031:	85 c0                	test   %eax,%eax
80105033:	74 0d                	je     80105042 <popcli+0x21>
    panic("popcli - interruptible");
80105035:	83 ec 0c             	sub    $0xc,%esp
80105038:	68 3e ab 10 80       	push   $0x8010ab3e
8010503d:	e8 67 b5 ff ff       	call   801005a9 <panic>
  if(--mycpu()->ncli < 0)
80105042:	e8 53 ee ff ff       	call   80103e9a <mycpu>
80105047:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
8010504d:	83 ea 01             	sub    $0x1,%edx
80105050:	89 90 a4 00 00 00    	mov    %edx,0xa4(%eax)
80105056:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
8010505c:	85 c0                	test   %eax,%eax
8010505e:	79 0d                	jns    8010506d <popcli+0x4c>
    panic("popcli");
80105060:	83 ec 0c             	sub    $0xc,%esp
80105063:	68 55 ab 10 80       	push   $0x8010ab55
80105068:	e8 3c b5 ff ff       	call   801005a9 <panic>
  if(mycpu()->ncli == 0 && mycpu()->intena)
8010506d:	e8 28 ee ff ff       	call   80103e9a <mycpu>
80105072:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80105078:	85 c0                	test   %eax,%eax
8010507a:	75 14                	jne    80105090 <popcli+0x6f>
8010507c:	e8 19 ee ff ff       	call   80103e9a <mycpu>
80105081:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
80105087:	85 c0                	test   %eax,%eax
80105089:	74 05                	je     80105090 <popcli+0x6f>
    sti();
8010508b:	e8 96 fd ff ff       	call   80104e26 <sti>
}
80105090:	90                   	nop
80105091:	c9                   	leave
80105092:	c3                   	ret

80105093 <stosb>:
{
80105093:	55                   	push   %ebp
80105094:	89 e5                	mov    %esp,%ebp
80105096:	57                   	push   %edi
80105097:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
80105098:	8b 4d 08             	mov    0x8(%ebp),%ecx
8010509b:	8b 55 10             	mov    0x10(%ebp),%edx
8010509e:	8b 45 0c             	mov    0xc(%ebp),%eax
801050a1:	89 cb                	mov    %ecx,%ebx
801050a3:	89 df                	mov    %ebx,%edi
801050a5:	89 d1                	mov    %edx,%ecx
801050a7:	fc                   	cld
801050a8:	f3 aa                	rep stos %al,%es:(%edi)
801050aa:	89 ca                	mov    %ecx,%edx
801050ac:	89 fb                	mov    %edi,%ebx
801050ae:	89 5d 08             	mov    %ebx,0x8(%ebp)
801050b1:	89 55 10             	mov    %edx,0x10(%ebp)
}
801050b4:	90                   	nop
801050b5:	5b                   	pop    %ebx
801050b6:	5f                   	pop    %edi
801050b7:	5d                   	pop    %ebp
801050b8:	c3                   	ret

801050b9 <stosl>:
{
801050b9:	55                   	push   %ebp
801050ba:	89 e5                	mov    %esp,%ebp
801050bc:	57                   	push   %edi
801050bd:	53                   	push   %ebx
  asm volatile("cld; rep stosl" :
801050be:	8b 4d 08             	mov    0x8(%ebp),%ecx
801050c1:	8b 55 10             	mov    0x10(%ebp),%edx
801050c4:	8b 45 0c             	mov    0xc(%ebp),%eax
801050c7:	89 cb                	mov    %ecx,%ebx
801050c9:	89 df                	mov    %ebx,%edi
801050cb:	89 d1                	mov    %edx,%ecx
801050cd:	fc                   	cld
801050ce:	f3 ab                	rep stos %eax,%es:(%edi)
801050d0:	89 ca                	mov    %ecx,%edx
801050d2:	89 fb                	mov    %edi,%ebx
801050d4:	89 5d 08             	mov    %ebx,0x8(%ebp)
801050d7:	89 55 10             	mov    %edx,0x10(%ebp)
}
801050da:	90                   	nop
801050db:	5b                   	pop    %ebx
801050dc:	5f                   	pop    %edi
801050dd:	5d                   	pop    %ebp
801050de:	c3                   	ret

801050df <memset>:
#include "types.h"
#include "x86.h"

void*
memset(void *dst, int c, uint n)
{
801050df:	55                   	push   %ebp
801050e0:	89 e5                	mov    %esp,%ebp
  if ((int)dst%4 == 0 && n%4 == 0){
801050e2:	8b 45 08             	mov    0x8(%ebp),%eax
801050e5:	83 e0 03             	and    $0x3,%eax
801050e8:	85 c0                	test   %eax,%eax
801050ea:	75 43                	jne    8010512f <memset+0x50>
801050ec:	8b 45 10             	mov    0x10(%ebp),%eax
801050ef:	83 e0 03             	and    $0x3,%eax
801050f2:	85 c0                	test   %eax,%eax
801050f4:	75 39                	jne    8010512f <memset+0x50>
    c &= 0xFF;
801050f6:	81 65 0c ff 00 00 00 	andl   $0xff,0xc(%ebp)
    stosl(dst, (c<<24)|(c<<16)|(c<<8)|c, n/4);
801050fd:	8b 45 10             	mov    0x10(%ebp),%eax
80105100:	c1 e8 02             	shr    $0x2,%eax
80105103:	89 c1                	mov    %eax,%ecx
80105105:	8b 45 0c             	mov    0xc(%ebp),%eax
80105108:	c1 e0 18             	shl    $0x18,%eax
8010510b:	89 c2                	mov    %eax,%edx
8010510d:	8b 45 0c             	mov    0xc(%ebp),%eax
80105110:	c1 e0 10             	shl    $0x10,%eax
80105113:	09 c2                	or     %eax,%edx
80105115:	8b 45 0c             	mov    0xc(%ebp),%eax
80105118:	c1 e0 08             	shl    $0x8,%eax
8010511b:	09 d0                	or     %edx,%eax
8010511d:	0b 45 0c             	or     0xc(%ebp),%eax
80105120:	51                   	push   %ecx
80105121:	50                   	push   %eax
80105122:	ff 75 08             	push   0x8(%ebp)
80105125:	e8 8f ff ff ff       	call   801050b9 <stosl>
8010512a:	83 c4 0c             	add    $0xc,%esp
8010512d:	eb 12                	jmp    80105141 <memset+0x62>
  } else
    stosb(dst, c, n);
8010512f:	8b 45 10             	mov    0x10(%ebp),%eax
80105132:	50                   	push   %eax
80105133:	ff 75 0c             	push   0xc(%ebp)
80105136:	ff 75 08             	push   0x8(%ebp)
80105139:	e8 55 ff ff ff       	call   80105093 <stosb>
8010513e:	83 c4 0c             	add    $0xc,%esp
  return dst;
80105141:	8b 45 08             	mov    0x8(%ebp),%eax
}
80105144:	c9                   	leave
80105145:	c3                   	ret

80105146 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
80105146:	55                   	push   %ebp
80105147:	89 e5                	mov    %esp,%ebp
80105149:	83 ec 10             	sub    $0x10,%esp
  const uchar *s1, *s2;

  s1 = v1;
8010514c:	8b 45 08             	mov    0x8(%ebp),%eax
8010514f:	89 45 fc             	mov    %eax,-0x4(%ebp)
  s2 = v2;
80105152:	8b 45 0c             	mov    0xc(%ebp),%eax
80105155:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0){
80105158:	eb 2e                	jmp    80105188 <memcmp+0x42>
    if(*s1 != *s2)
8010515a:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010515d:	0f b6 10             	movzbl (%eax),%edx
80105160:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105163:	0f b6 00             	movzbl (%eax),%eax
80105166:	38 c2                	cmp    %al,%dl
80105168:	74 16                	je     80105180 <memcmp+0x3a>
      return *s1 - *s2;
8010516a:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010516d:	0f b6 00             	movzbl (%eax),%eax
80105170:	0f b6 d0             	movzbl %al,%edx
80105173:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105176:	0f b6 00             	movzbl (%eax),%eax
80105179:	0f b6 c0             	movzbl %al,%eax
8010517c:	29 c2                	sub    %eax,%edx
8010517e:	eb 1a                	jmp    8010519a <memcmp+0x54>
    s1++, s2++;
80105180:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105184:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
  while(n-- > 0){
80105188:	8b 45 10             	mov    0x10(%ebp),%eax
8010518b:	8d 50 ff             	lea    -0x1(%eax),%edx
8010518e:	89 55 10             	mov    %edx,0x10(%ebp)
80105191:	85 c0                	test   %eax,%eax
80105193:	75 c5                	jne    8010515a <memcmp+0x14>
  }

  return 0;
80105195:	ba 00 00 00 00       	mov    $0x0,%edx
}
8010519a:	89 d0                	mov    %edx,%eax
8010519c:	c9                   	leave
8010519d:	c3                   	ret

8010519e <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
8010519e:	55                   	push   %ebp
8010519f:	89 e5                	mov    %esp,%ebp
801051a1:	83 ec 10             	sub    $0x10,%esp
  const char *s;
  char *d;

  s = src;
801051a4:	8b 45 0c             	mov    0xc(%ebp),%eax
801051a7:	89 45 fc             	mov    %eax,-0x4(%ebp)
  d = dst;
801051aa:	8b 45 08             	mov    0x8(%ebp),%eax
801051ad:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(s < d && s + n > d){
801051b0:	8b 45 fc             	mov    -0x4(%ebp),%eax
801051b3:	3b 45 f8             	cmp    -0x8(%ebp),%eax
801051b6:	73 54                	jae    8010520c <memmove+0x6e>
801051b8:	8b 55 fc             	mov    -0x4(%ebp),%edx
801051bb:	8b 45 10             	mov    0x10(%ebp),%eax
801051be:	01 d0                	add    %edx,%eax
801051c0:	39 45 f8             	cmp    %eax,-0x8(%ebp)
801051c3:	73 47                	jae    8010520c <memmove+0x6e>
    s += n;
801051c5:	8b 45 10             	mov    0x10(%ebp),%eax
801051c8:	01 45 fc             	add    %eax,-0x4(%ebp)
    d += n;
801051cb:	8b 45 10             	mov    0x10(%ebp),%eax
801051ce:	01 45 f8             	add    %eax,-0x8(%ebp)
    while(n-- > 0)
801051d1:	eb 13                	jmp    801051e6 <memmove+0x48>
      *--d = *--s;
801051d3:	83 6d fc 01          	subl   $0x1,-0x4(%ebp)
801051d7:	83 6d f8 01          	subl   $0x1,-0x8(%ebp)
801051db:	8b 45 fc             	mov    -0x4(%ebp),%eax
801051de:	0f b6 10             	movzbl (%eax),%edx
801051e1:	8b 45 f8             	mov    -0x8(%ebp),%eax
801051e4:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
801051e6:	8b 45 10             	mov    0x10(%ebp),%eax
801051e9:	8d 50 ff             	lea    -0x1(%eax),%edx
801051ec:	89 55 10             	mov    %edx,0x10(%ebp)
801051ef:	85 c0                	test   %eax,%eax
801051f1:	75 e0                	jne    801051d3 <memmove+0x35>
  if(s < d && s + n > d){
801051f3:	eb 24                	jmp    80105219 <memmove+0x7b>
  } else
    while(n-- > 0)
      *d++ = *s++;
801051f5:	8b 55 fc             	mov    -0x4(%ebp),%edx
801051f8:	8d 42 01             	lea    0x1(%edx),%eax
801051fb:	89 45 fc             	mov    %eax,-0x4(%ebp)
801051fe:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105201:	8d 48 01             	lea    0x1(%eax),%ecx
80105204:	89 4d f8             	mov    %ecx,-0x8(%ebp)
80105207:	0f b6 12             	movzbl (%edx),%edx
8010520a:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
8010520c:	8b 45 10             	mov    0x10(%ebp),%eax
8010520f:	8d 50 ff             	lea    -0x1(%eax),%edx
80105212:	89 55 10             	mov    %edx,0x10(%ebp)
80105215:	85 c0                	test   %eax,%eax
80105217:	75 dc                	jne    801051f5 <memmove+0x57>

  return dst;
80105219:	8b 45 08             	mov    0x8(%ebp),%eax
}
8010521c:	c9                   	leave
8010521d:	c3                   	ret

8010521e <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
8010521e:	55                   	push   %ebp
8010521f:	89 e5                	mov    %esp,%ebp
  return memmove(dst, src, n);
80105221:	ff 75 10             	push   0x10(%ebp)
80105224:	ff 75 0c             	push   0xc(%ebp)
80105227:	ff 75 08             	push   0x8(%ebp)
8010522a:	e8 6f ff ff ff       	call   8010519e <memmove>
8010522f:	83 c4 0c             	add    $0xc,%esp
}
80105232:	c9                   	leave
80105233:	c3                   	ret

80105234 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
80105234:	55                   	push   %ebp
80105235:	89 e5                	mov    %esp,%ebp
  while(n > 0 && *p && *p == *q)
80105237:	eb 0c                	jmp    80105245 <strncmp+0x11>
    n--, p++, q++;
80105239:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
8010523d:	83 45 08 01          	addl   $0x1,0x8(%ebp)
80105241:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(n > 0 && *p && *p == *q)
80105245:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105249:	74 1a                	je     80105265 <strncmp+0x31>
8010524b:	8b 45 08             	mov    0x8(%ebp),%eax
8010524e:	0f b6 00             	movzbl (%eax),%eax
80105251:	84 c0                	test   %al,%al
80105253:	74 10                	je     80105265 <strncmp+0x31>
80105255:	8b 45 08             	mov    0x8(%ebp),%eax
80105258:	0f b6 10             	movzbl (%eax),%edx
8010525b:	8b 45 0c             	mov    0xc(%ebp),%eax
8010525e:	0f b6 00             	movzbl (%eax),%eax
80105261:	38 c2                	cmp    %al,%dl
80105263:	74 d4                	je     80105239 <strncmp+0x5>
  if(n == 0)
80105265:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105269:	75 07                	jne    80105272 <strncmp+0x3e>
    return 0;
8010526b:	ba 00 00 00 00       	mov    $0x0,%edx
80105270:	eb 14                	jmp    80105286 <strncmp+0x52>
  return (uchar)*p - (uchar)*q;
80105272:	8b 45 08             	mov    0x8(%ebp),%eax
80105275:	0f b6 00             	movzbl (%eax),%eax
80105278:	0f b6 d0             	movzbl %al,%edx
8010527b:	8b 45 0c             	mov    0xc(%ebp),%eax
8010527e:	0f b6 00             	movzbl (%eax),%eax
80105281:	0f b6 c0             	movzbl %al,%eax
80105284:	29 c2                	sub    %eax,%edx
}
80105286:	89 d0                	mov    %edx,%eax
80105288:	5d                   	pop    %ebp
80105289:	c3                   	ret

8010528a <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
8010528a:	55                   	push   %ebp
8010528b:	89 e5                	mov    %esp,%ebp
8010528d:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
80105290:	8b 45 08             	mov    0x8(%ebp),%eax
80105293:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while(n-- > 0 && (*s++ = *t++) != 0)
80105296:	90                   	nop
80105297:	8b 45 10             	mov    0x10(%ebp),%eax
8010529a:	8d 50 ff             	lea    -0x1(%eax),%edx
8010529d:	89 55 10             	mov    %edx,0x10(%ebp)
801052a0:	85 c0                	test   %eax,%eax
801052a2:	7e 2c                	jle    801052d0 <strncpy+0x46>
801052a4:	8b 55 0c             	mov    0xc(%ebp),%edx
801052a7:	8d 42 01             	lea    0x1(%edx),%eax
801052aa:	89 45 0c             	mov    %eax,0xc(%ebp)
801052ad:	8b 45 08             	mov    0x8(%ebp),%eax
801052b0:	8d 48 01             	lea    0x1(%eax),%ecx
801052b3:	89 4d 08             	mov    %ecx,0x8(%ebp)
801052b6:	0f b6 12             	movzbl (%edx),%edx
801052b9:	88 10                	mov    %dl,(%eax)
801052bb:	0f b6 00             	movzbl (%eax),%eax
801052be:	84 c0                	test   %al,%al
801052c0:	75 d5                	jne    80105297 <strncpy+0xd>
    ;
  while(n-- > 0)
801052c2:	eb 0c                	jmp    801052d0 <strncpy+0x46>
    *s++ = 0;
801052c4:	8b 45 08             	mov    0x8(%ebp),%eax
801052c7:	8d 50 01             	lea    0x1(%eax),%edx
801052ca:	89 55 08             	mov    %edx,0x8(%ebp)
801052cd:	c6 00 00             	movb   $0x0,(%eax)
  while(n-- > 0)
801052d0:	8b 45 10             	mov    0x10(%ebp),%eax
801052d3:	8d 50 ff             	lea    -0x1(%eax),%edx
801052d6:	89 55 10             	mov    %edx,0x10(%ebp)
801052d9:	85 c0                	test   %eax,%eax
801052db:	7f e7                	jg     801052c4 <strncpy+0x3a>
  return os;
801052dd:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801052e0:	c9                   	leave
801052e1:	c3                   	ret

801052e2 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
801052e2:	55                   	push   %ebp
801052e3:	89 e5                	mov    %esp,%ebp
801052e5:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
801052e8:	8b 45 08             	mov    0x8(%ebp),%eax
801052eb:	89 45 fc             	mov    %eax,-0x4(%ebp)
  if(n <= 0)
801052ee:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801052f2:	7f 05                	jg     801052f9 <safestrcpy+0x17>
    return os;
801052f4:	8b 45 fc             	mov    -0x4(%ebp),%eax
801052f7:	eb 32                	jmp    8010532b <safestrcpy+0x49>
  while(--n > 0 && (*s++ = *t++) != 0)
801052f9:	90                   	nop
801052fa:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
801052fe:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105302:	7e 1e                	jle    80105322 <safestrcpy+0x40>
80105304:	8b 55 0c             	mov    0xc(%ebp),%edx
80105307:	8d 42 01             	lea    0x1(%edx),%eax
8010530a:	89 45 0c             	mov    %eax,0xc(%ebp)
8010530d:	8b 45 08             	mov    0x8(%ebp),%eax
80105310:	8d 48 01             	lea    0x1(%eax),%ecx
80105313:	89 4d 08             	mov    %ecx,0x8(%ebp)
80105316:	0f b6 12             	movzbl (%edx),%edx
80105319:	88 10                	mov    %dl,(%eax)
8010531b:	0f b6 00             	movzbl (%eax),%eax
8010531e:	84 c0                	test   %al,%al
80105320:	75 d8                	jne    801052fa <safestrcpy+0x18>
    ;
  *s = 0;
80105322:	8b 45 08             	mov    0x8(%ebp),%eax
80105325:	c6 00 00             	movb   $0x0,(%eax)
  return os;
80105328:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010532b:	c9                   	leave
8010532c:	c3                   	ret

8010532d <strlen>:

int
strlen(const char *s)
{
8010532d:	55                   	push   %ebp
8010532e:	89 e5                	mov    %esp,%ebp
80105330:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
80105333:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
8010533a:	eb 04                	jmp    80105340 <strlen+0x13>
8010533c:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105340:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105343:	8b 45 08             	mov    0x8(%ebp),%eax
80105346:	01 d0                	add    %edx,%eax
80105348:	0f b6 00             	movzbl (%eax),%eax
8010534b:	84 c0                	test   %al,%al
8010534d:	75 ed                	jne    8010533c <strlen+0xf>
    ;
  return n;
8010534f:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105352:	c9                   	leave
80105353:	c3                   	ret

80105354 <swtch>:
# a struct context, and save its address in *old.
# Switch stacks to new and pop previously-saved registers.

.globl swtch
swtch:
  movl 4(%esp), %eax
80105354:	8b 44 24 04          	mov    0x4(%esp),%eax
  movl 8(%esp), %edx
80105358:	8b 54 24 08          	mov    0x8(%esp),%edx

  # Save old callee-save registers
  pushl %ebp
8010535c:	55                   	push   %ebp
  pushl %ebx
8010535d:	53                   	push   %ebx
  pushl %esi
8010535e:	56                   	push   %esi
  pushl %edi
8010535f:	57                   	push   %edi

  # Switch stacks
  movl %esp, (%eax)
80105360:	89 20                	mov    %esp,(%eax)
  movl %edx, %esp
80105362:	89 d4                	mov    %edx,%esp

  # Load new callee-save registers
  popl %edi
80105364:	5f                   	pop    %edi
  popl %esi
80105365:	5e                   	pop    %esi
  popl %ebx
80105366:	5b                   	pop    %ebx
  popl %ebp
80105367:	5d                   	pop    %ebp
  ret
80105368:	c3                   	ret

80105369 <fetchint>:
// to a saved program counter, and then the first argument.

// Fetch the int at addr from the current process.
int
fetchint(uint addr, int *ip)
{
80105369:	55                   	push   %ebp
8010536a:	89 e5                	mov    %esp,%ebp
8010536c:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
8010536f:	e8 9e eb ff ff       	call   80103f12 <myproc>
80105374:	89 45 f4             	mov    %eax,-0xc(%ebp)

  if(addr >= curproc->sz || addr+4 > curproc->sz)
80105377:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010537a:	8b 00                	mov    (%eax),%eax
8010537c:	39 45 08             	cmp    %eax,0x8(%ebp)
8010537f:	73 0f                	jae    80105390 <fetchint+0x27>
80105381:	8b 45 08             	mov    0x8(%ebp),%eax
80105384:	8d 50 04             	lea    0x4(%eax),%edx
80105387:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010538a:	8b 00                	mov    (%eax),%eax
8010538c:	39 d0                	cmp    %edx,%eax
8010538e:	73 07                	jae    80105397 <fetchint+0x2e>
    return -1;
80105390:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105395:	eb 0f                	jmp    801053a6 <fetchint+0x3d>
  *ip = *(int*)(addr);
80105397:	8b 45 08             	mov    0x8(%ebp),%eax
8010539a:	8b 10                	mov    (%eax),%edx
8010539c:	8b 45 0c             	mov    0xc(%ebp),%eax
8010539f:	89 10                	mov    %edx,(%eax)
  return 0;
801053a1:	b8 00 00 00 00       	mov    $0x0,%eax
}
801053a6:	c9                   	leave
801053a7:	c3                   	ret

801053a8 <fetchstr>:
// Fetch the nul-terminated string at addr from the current process.
// Doesn't actually copy the string - just sets *pp to point at it.
// Returns length of string, not including nul.
int
fetchstr(uint addr, char **pp)
{
801053a8:	55                   	push   %ebp
801053a9:	89 e5                	mov    %esp,%ebp
801053ab:	83 ec 18             	sub    $0x18,%esp
  char *s, *ep;
  struct proc *curproc = myproc();
801053ae:	e8 5f eb ff ff       	call   80103f12 <myproc>
801053b3:	89 45 f0             	mov    %eax,-0x10(%ebp)

  if(addr >= curproc->sz)
801053b6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801053b9:	8b 00                	mov    (%eax),%eax
801053bb:	39 45 08             	cmp    %eax,0x8(%ebp)
801053be:	72 07                	jb     801053c7 <fetchstr+0x1f>
    return -1;
801053c0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801053c5:	eb 41                	jmp    80105408 <fetchstr+0x60>
  *pp = (char*)addr;
801053c7:	8b 55 08             	mov    0x8(%ebp),%edx
801053ca:	8b 45 0c             	mov    0xc(%ebp),%eax
801053cd:	89 10                	mov    %edx,(%eax)
  ep = (char*)curproc->sz;
801053cf:	8b 45 f0             	mov    -0x10(%ebp),%eax
801053d2:	8b 00                	mov    (%eax),%eax
801053d4:	89 45 ec             	mov    %eax,-0x14(%ebp)
  for(s = *pp; s < ep; s++){
801053d7:	8b 45 0c             	mov    0xc(%ebp),%eax
801053da:	8b 00                	mov    (%eax),%eax
801053dc:	89 45 f4             	mov    %eax,-0xc(%ebp)
801053df:	eb 1a                	jmp    801053fb <fetchstr+0x53>
    if(*s == 0)
801053e1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801053e4:	0f b6 00             	movzbl (%eax),%eax
801053e7:	84 c0                	test   %al,%al
801053e9:	75 0c                	jne    801053f7 <fetchstr+0x4f>
      return s - *pp;
801053eb:	8b 45 0c             	mov    0xc(%ebp),%eax
801053ee:	8b 10                	mov    (%eax),%edx
801053f0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801053f3:	29 d0                	sub    %edx,%eax
801053f5:	eb 11                	jmp    80105408 <fetchstr+0x60>
  for(s = *pp; s < ep; s++){
801053f7:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801053fb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801053fe:	3b 45 ec             	cmp    -0x14(%ebp),%eax
80105401:	72 de                	jb     801053e1 <fetchstr+0x39>
  }
  return -1;
80105403:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105408:	c9                   	leave
80105409:	c3                   	ret

8010540a <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
8010540a:	55                   	push   %ebp
8010540b:	89 e5                	mov    %esp,%ebp
8010540d:	83 ec 08             	sub    $0x8,%esp
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
80105410:	e8 fd ea ff ff       	call   80103f12 <myproc>
80105415:	8b 40 18             	mov    0x18(%eax),%eax
80105418:	8b 40 44             	mov    0x44(%eax),%eax
8010541b:	8b 55 08             	mov    0x8(%ebp),%edx
8010541e:	c1 e2 02             	shl    $0x2,%edx
80105421:	01 d0                	add    %edx,%eax
80105423:	83 c0 04             	add    $0x4,%eax
80105426:	83 ec 08             	sub    $0x8,%esp
80105429:	ff 75 0c             	push   0xc(%ebp)
8010542c:	50                   	push   %eax
8010542d:	e8 37 ff ff ff       	call   80105369 <fetchint>
80105432:	83 c4 10             	add    $0x10,%esp
}
80105435:	c9                   	leave
80105436:	c3                   	ret

80105437 <argptr>:
// Fetch the nth word-sized system call argument as a pointer
// to a block of memory of size bytes.  Check that the pointer
// lies within the process address space.
int
argptr(int n, char **pp, int size)
{
80105437:	55                   	push   %ebp
80105438:	89 e5                	mov    %esp,%ebp
8010543a:	83 ec 18             	sub    $0x18,%esp
  int i;
  struct proc *curproc = myproc();
8010543d:	e8 d0 ea ff ff       	call   80103f12 <myproc>
80105442:	89 45 f4             	mov    %eax,-0xc(%ebp)
 
  if(argint(n, &i) < 0)
80105445:	83 ec 08             	sub    $0x8,%esp
80105448:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010544b:	50                   	push   %eax
8010544c:	ff 75 08             	push   0x8(%ebp)
8010544f:	e8 b6 ff ff ff       	call   8010540a <argint>
80105454:	83 c4 10             	add    $0x10,%esp
80105457:	85 c0                	test   %eax,%eax
80105459:	79 07                	jns    80105462 <argptr+0x2b>
    return -1;
8010545b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105460:	eb 3b                	jmp    8010549d <argptr+0x66>
  if(size < 0 || (uint)i >= curproc->sz || (uint)i+size > curproc->sz)
80105462:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105466:	78 1f                	js     80105487 <argptr+0x50>
80105468:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010546b:	8b 00                	mov    (%eax),%eax
8010546d:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105470:	39 c2                	cmp    %eax,%edx
80105472:	73 13                	jae    80105487 <argptr+0x50>
80105474:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105477:	89 c2                	mov    %eax,%edx
80105479:	8b 45 10             	mov    0x10(%ebp),%eax
8010547c:	01 c2                	add    %eax,%edx
8010547e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105481:	8b 00                	mov    (%eax),%eax
80105483:	39 d0                	cmp    %edx,%eax
80105485:	73 07                	jae    8010548e <argptr+0x57>
    return -1;
80105487:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010548c:	eb 0f                	jmp    8010549d <argptr+0x66>
  *pp = (char*)i;
8010548e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105491:	89 c2                	mov    %eax,%edx
80105493:	8b 45 0c             	mov    0xc(%ebp),%eax
80105496:	89 10                	mov    %edx,(%eax)
  return 0;
80105498:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010549d:	c9                   	leave
8010549e:	c3                   	ret

8010549f <argstr>:
// Check that the pointer is valid and the string is nul-terminated.
// (There is no shared writable memory, so the string can't change
// between this check and being used by the kernel.)
int
argstr(int n, char **pp)
{
8010549f:	55                   	push   %ebp
801054a0:	89 e5                	mov    %esp,%ebp
801054a2:	83 ec 18             	sub    $0x18,%esp
  int addr;
  if(argint(n, &addr) < 0)
801054a5:	83 ec 08             	sub    $0x8,%esp
801054a8:	8d 45 f4             	lea    -0xc(%ebp),%eax
801054ab:	50                   	push   %eax
801054ac:	ff 75 08             	push   0x8(%ebp)
801054af:	e8 56 ff ff ff       	call   8010540a <argint>
801054b4:	83 c4 10             	add    $0x10,%esp
801054b7:	85 c0                	test   %eax,%eax
801054b9:	79 07                	jns    801054c2 <argstr+0x23>
    return -1;
801054bb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801054c0:	eb 12                	jmp    801054d4 <argstr+0x35>
  return fetchstr(addr, pp);
801054c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801054c5:	83 ec 08             	sub    $0x8,%esp
801054c8:	ff 75 0c             	push   0xc(%ebp)
801054cb:	50                   	push   %eax
801054cc:	e8 d7 fe ff ff       	call   801053a8 <fetchstr>
801054d1:	83 c4 10             	add    $0x10,%esp
}
801054d4:	c9                   	leave
801054d5:	c3                   	ret

801054d6 <syscall>:
[SYS_uthread_reset]   sys_uthread_reset,
};

void
syscall(void)
{
801054d6:	55                   	push   %ebp
801054d7:	89 e5                	mov    %esp,%ebp
801054d9:	83 ec 18             	sub    $0x18,%esp
  int num;
  struct proc *curproc = myproc();
801054dc:	e8 31 ea ff ff       	call   80103f12 <myproc>
801054e1:	89 45 f4             	mov    %eax,-0xc(%ebp)

  num = curproc->tf->eax;
801054e4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801054e7:	8b 40 18             	mov    0x18(%eax),%eax
801054ea:	8b 40 1c             	mov    0x1c(%eax),%eax
801054ed:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
801054f0:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801054f4:	7e 2f                	jle    80105525 <syscall+0x4f>
801054f6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801054f9:	83 f8 19             	cmp    $0x19,%eax
801054fc:	77 27                	ja     80105525 <syscall+0x4f>
801054fe:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105501:	8b 04 85 20 f0 10 80 	mov    -0x7fef0fe0(,%eax,4),%eax
80105508:	85 c0                	test   %eax,%eax
8010550a:	74 19                	je     80105525 <syscall+0x4f>
    curproc->tf->eax = syscalls[num]();
8010550c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010550f:	8b 04 85 20 f0 10 80 	mov    -0x7fef0fe0(,%eax,4),%eax
80105516:	ff d0                	call   *%eax
80105518:	89 c2                	mov    %eax,%edx
8010551a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010551d:	8b 40 18             	mov    0x18(%eax),%eax
80105520:	89 50 1c             	mov    %edx,0x1c(%eax)
80105523:	eb 2c                	jmp    80105551 <syscall+0x7b>
  } else {
    cprintf("%d %s: unknown sys call %d\n",
            curproc->pid, curproc->name, num);
80105525:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105528:	8d 50 6c             	lea    0x6c(%eax),%edx
    cprintf("%d %s: unknown sys call %d\n",
8010552b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010552e:	8b 40 10             	mov    0x10(%eax),%eax
80105531:	ff 75 f0             	push   -0x10(%ebp)
80105534:	52                   	push   %edx
80105535:	50                   	push   %eax
80105536:	68 5c ab 10 80       	push   $0x8010ab5c
8010553b:	e8 b4 ae ff ff       	call   801003f4 <cprintf>
80105540:	83 c4 10             	add    $0x10,%esp
    curproc->tf->eax = -1;
80105543:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105546:	8b 40 18             	mov    0x18(%eax),%eax
80105549:	c7 40 1c ff ff ff ff 	movl   $0xffffffff,0x1c(%eax)
  }
}
80105550:	90                   	nop
80105551:	90                   	nop
80105552:	c9                   	leave
80105553:	c3                   	ret

80105554 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
80105554:	55                   	push   %ebp
80105555:	89 e5                	mov    %esp,%ebp
80105557:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
8010555a:	83 ec 08             	sub    $0x8,%esp
8010555d:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105560:	50                   	push   %eax
80105561:	ff 75 08             	push   0x8(%ebp)
80105564:	e8 a1 fe ff ff       	call   8010540a <argint>
80105569:	83 c4 10             	add    $0x10,%esp
8010556c:	85 c0                	test   %eax,%eax
8010556e:	79 07                	jns    80105577 <argfd+0x23>
    return -1;
80105570:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105575:	eb 4f                	jmp    801055c6 <argfd+0x72>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
80105577:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010557a:	85 c0                	test   %eax,%eax
8010557c:	78 20                	js     8010559e <argfd+0x4a>
8010557e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105581:	83 f8 0f             	cmp    $0xf,%eax
80105584:	7f 18                	jg     8010559e <argfd+0x4a>
80105586:	e8 87 e9 ff ff       	call   80103f12 <myproc>
8010558b:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010558e:	83 c2 08             	add    $0x8,%edx
80105591:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80105595:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105598:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010559c:	75 07                	jne    801055a5 <argfd+0x51>
    return -1;
8010559e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801055a3:	eb 21                	jmp    801055c6 <argfd+0x72>
  if(pfd)
801055a5:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
801055a9:	74 08                	je     801055b3 <argfd+0x5f>
    *pfd = fd;
801055ab:	8b 55 f0             	mov    -0x10(%ebp),%edx
801055ae:	8b 45 0c             	mov    0xc(%ebp),%eax
801055b1:	89 10                	mov    %edx,(%eax)
  if(pf)
801055b3:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801055b7:	74 08                	je     801055c1 <argfd+0x6d>
    *pf = f;
801055b9:	8b 45 10             	mov    0x10(%ebp),%eax
801055bc:	8b 55 f4             	mov    -0xc(%ebp),%edx
801055bf:	89 10                	mov    %edx,(%eax)
  return 0;
801055c1:	b8 00 00 00 00       	mov    $0x0,%eax
}
801055c6:	c9                   	leave
801055c7:	c3                   	ret

801055c8 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
801055c8:	55                   	push   %ebp
801055c9:	89 e5                	mov    %esp,%ebp
801055cb:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct proc *curproc = myproc();
801055ce:	e8 3f e9 ff ff       	call   80103f12 <myproc>
801055d3:	89 45 f0             	mov    %eax,-0x10(%ebp)

  for(fd = 0; fd < NOFILE; fd++){
801055d6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801055dd:	eb 2a                	jmp    80105609 <fdalloc+0x41>
    if(curproc->ofile[fd] == 0){
801055df:	8b 45 f0             	mov    -0x10(%ebp),%eax
801055e2:	8b 55 f4             	mov    -0xc(%ebp),%edx
801055e5:	83 c2 08             	add    $0x8,%edx
801055e8:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801055ec:	85 c0                	test   %eax,%eax
801055ee:	75 15                	jne    80105605 <fdalloc+0x3d>
      curproc->ofile[fd] = f;
801055f0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801055f3:	8b 55 f4             	mov    -0xc(%ebp),%edx
801055f6:	8d 4a 08             	lea    0x8(%edx),%ecx
801055f9:	8b 55 08             	mov    0x8(%ebp),%edx
801055fc:	89 54 88 08          	mov    %edx,0x8(%eax,%ecx,4)
      return fd;
80105600:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105603:	eb 0f                	jmp    80105614 <fdalloc+0x4c>
  for(fd = 0; fd < NOFILE; fd++){
80105605:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80105609:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
8010560d:	7e d0                	jle    801055df <fdalloc+0x17>
    }
  }
  return -1;
8010560f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105614:	c9                   	leave
80105615:	c3                   	ret

80105616 <sys_dup>:

int
sys_dup(void)
{
80105616:	55                   	push   %ebp
80105617:	89 e5                	mov    %esp,%ebp
80105619:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int fd;

  if(argfd(0, 0, &f) < 0)
8010561c:	83 ec 04             	sub    $0x4,%esp
8010561f:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105622:	50                   	push   %eax
80105623:	6a 00                	push   $0x0
80105625:	6a 00                	push   $0x0
80105627:	e8 28 ff ff ff       	call   80105554 <argfd>
8010562c:	83 c4 10             	add    $0x10,%esp
8010562f:	85 c0                	test   %eax,%eax
80105631:	79 07                	jns    8010563a <sys_dup+0x24>
    return -1;
80105633:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105638:	eb 31                	jmp    8010566b <sys_dup+0x55>
  if((fd=fdalloc(f)) < 0)
8010563a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010563d:	83 ec 0c             	sub    $0xc,%esp
80105640:	50                   	push   %eax
80105641:	e8 82 ff ff ff       	call   801055c8 <fdalloc>
80105646:	83 c4 10             	add    $0x10,%esp
80105649:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010564c:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105650:	79 07                	jns    80105659 <sys_dup+0x43>
    return -1;
80105652:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105657:	eb 12                	jmp    8010566b <sys_dup+0x55>
  filedup(f);
80105659:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010565c:	83 ec 0c             	sub    $0xc,%esp
8010565f:	50                   	push   %eax
80105660:	e8 ef b9 ff ff       	call   80101054 <filedup>
80105665:	83 c4 10             	add    $0x10,%esp
  return fd;
80105668:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010566b:	c9                   	leave
8010566c:	c3                   	ret

8010566d <sys_read>:

int
sys_read(void)
{
8010566d:	55                   	push   %ebp
8010566e:	89 e5                	mov    %esp,%ebp
80105670:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105673:	83 ec 04             	sub    $0x4,%esp
80105676:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105679:	50                   	push   %eax
8010567a:	6a 00                	push   $0x0
8010567c:	6a 00                	push   $0x0
8010567e:	e8 d1 fe ff ff       	call   80105554 <argfd>
80105683:	83 c4 10             	add    $0x10,%esp
80105686:	85 c0                	test   %eax,%eax
80105688:	78 2e                	js     801056b8 <sys_read+0x4b>
8010568a:	83 ec 08             	sub    $0x8,%esp
8010568d:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105690:	50                   	push   %eax
80105691:	6a 02                	push   $0x2
80105693:	e8 72 fd ff ff       	call   8010540a <argint>
80105698:	83 c4 10             	add    $0x10,%esp
8010569b:	85 c0                	test   %eax,%eax
8010569d:	78 19                	js     801056b8 <sys_read+0x4b>
8010569f:	8b 45 f0             	mov    -0x10(%ebp),%eax
801056a2:	83 ec 04             	sub    $0x4,%esp
801056a5:	50                   	push   %eax
801056a6:	8d 45 ec             	lea    -0x14(%ebp),%eax
801056a9:	50                   	push   %eax
801056aa:	6a 01                	push   $0x1
801056ac:	e8 86 fd ff ff       	call   80105437 <argptr>
801056b1:	83 c4 10             	add    $0x10,%esp
801056b4:	85 c0                	test   %eax,%eax
801056b6:	79 07                	jns    801056bf <sys_read+0x52>
    return -1;
801056b8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801056bd:	eb 17                	jmp    801056d6 <sys_read+0x69>
  return fileread(f, p, n);
801056bf:	8b 4d f0             	mov    -0x10(%ebp),%ecx
801056c2:	8b 55 ec             	mov    -0x14(%ebp),%edx
801056c5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801056c8:	83 ec 04             	sub    $0x4,%esp
801056cb:	51                   	push   %ecx
801056cc:	52                   	push   %edx
801056cd:	50                   	push   %eax
801056ce:	e8 11 bb ff ff       	call   801011e4 <fileread>
801056d3:	83 c4 10             	add    $0x10,%esp
}
801056d6:	c9                   	leave
801056d7:	c3                   	ret

801056d8 <sys_write>:

int
sys_write(void)
{
801056d8:	55                   	push   %ebp
801056d9:	89 e5                	mov    %esp,%ebp
801056db:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
801056de:	83 ec 04             	sub    $0x4,%esp
801056e1:	8d 45 f4             	lea    -0xc(%ebp),%eax
801056e4:	50                   	push   %eax
801056e5:	6a 00                	push   $0x0
801056e7:	6a 00                	push   $0x0
801056e9:	e8 66 fe ff ff       	call   80105554 <argfd>
801056ee:	83 c4 10             	add    $0x10,%esp
801056f1:	85 c0                	test   %eax,%eax
801056f3:	78 2e                	js     80105723 <sys_write+0x4b>
801056f5:	83 ec 08             	sub    $0x8,%esp
801056f8:	8d 45 f0             	lea    -0x10(%ebp),%eax
801056fb:	50                   	push   %eax
801056fc:	6a 02                	push   $0x2
801056fe:	e8 07 fd ff ff       	call   8010540a <argint>
80105703:	83 c4 10             	add    $0x10,%esp
80105706:	85 c0                	test   %eax,%eax
80105708:	78 19                	js     80105723 <sys_write+0x4b>
8010570a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010570d:	83 ec 04             	sub    $0x4,%esp
80105710:	50                   	push   %eax
80105711:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105714:	50                   	push   %eax
80105715:	6a 01                	push   $0x1
80105717:	e8 1b fd ff ff       	call   80105437 <argptr>
8010571c:	83 c4 10             	add    $0x10,%esp
8010571f:	85 c0                	test   %eax,%eax
80105721:	79 07                	jns    8010572a <sys_write+0x52>
    return -1;
80105723:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105728:	eb 17                	jmp    80105741 <sys_write+0x69>
  return filewrite(f, p, n);
8010572a:	8b 4d f0             	mov    -0x10(%ebp),%ecx
8010572d:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105730:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105733:	83 ec 04             	sub    $0x4,%esp
80105736:	51                   	push   %ecx
80105737:	52                   	push   %edx
80105738:	50                   	push   %eax
80105739:	e8 5e bb ff ff       	call   8010129c <filewrite>
8010573e:	83 c4 10             	add    $0x10,%esp
}
80105741:	c9                   	leave
80105742:	c3                   	ret

80105743 <sys_close>:

int
sys_close(void)
{
80105743:	55                   	push   %ebp
80105744:	89 e5                	mov    %esp,%ebp
80105746:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argfd(0, &fd, &f) < 0)
80105749:	83 ec 04             	sub    $0x4,%esp
8010574c:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010574f:	50                   	push   %eax
80105750:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105753:	50                   	push   %eax
80105754:	6a 00                	push   $0x0
80105756:	e8 f9 fd ff ff       	call   80105554 <argfd>
8010575b:	83 c4 10             	add    $0x10,%esp
8010575e:	85 c0                	test   %eax,%eax
80105760:	79 07                	jns    80105769 <sys_close+0x26>
    return -1;
80105762:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105767:	eb 27                	jmp    80105790 <sys_close+0x4d>
  myproc()->ofile[fd] = 0;
80105769:	e8 a4 e7 ff ff       	call   80103f12 <myproc>
8010576e:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105771:	83 c2 08             	add    $0x8,%edx
80105774:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
8010577b:	00 
  fileclose(f);
8010577c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010577f:	83 ec 0c             	sub    $0xc,%esp
80105782:	50                   	push   %eax
80105783:	e8 1d b9 ff ff       	call   801010a5 <fileclose>
80105788:	83 c4 10             	add    $0x10,%esp
  return 0;
8010578b:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105790:	c9                   	leave
80105791:	c3                   	ret

80105792 <sys_fstat>:

int
sys_fstat(void)
{
80105792:	55                   	push   %ebp
80105793:	89 e5                	mov    %esp,%ebp
80105795:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  struct stat *st;

  if(argfd(0, 0, &f) < 0 || argptr(1, (void*)&st, sizeof(*st)) < 0)
80105798:	83 ec 04             	sub    $0x4,%esp
8010579b:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010579e:	50                   	push   %eax
8010579f:	6a 00                	push   $0x0
801057a1:	6a 00                	push   $0x0
801057a3:	e8 ac fd ff ff       	call   80105554 <argfd>
801057a8:	83 c4 10             	add    $0x10,%esp
801057ab:	85 c0                	test   %eax,%eax
801057ad:	78 17                	js     801057c6 <sys_fstat+0x34>
801057af:	83 ec 04             	sub    $0x4,%esp
801057b2:	6a 14                	push   $0x14
801057b4:	8d 45 f0             	lea    -0x10(%ebp),%eax
801057b7:	50                   	push   %eax
801057b8:	6a 01                	push   $0x1
801057ba:	e8 78 fc ff ff       	call   80105437 <argptr>
801057bf:	83 c4 10             	add    $0x10,%esp
801057c2:	85 c0                	test   %eax,%eax
801057c4:	79 07                	jns    801057cd <sys_fstat+0x3b>
    return -1;
801057c6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801057cb:	eb 13                	jmp    801057e0 <sys_fstat+0x4e>
  return filestat(f, st);
801057cd:	8b 55 f0             	mov    -0x10(%ebp),%edx
801057d0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801057d3:	83 ec 08             	sub    $0x8,%esp
801057d6:	52                   	push   %edx
801057d7:	50                   	push   %eax
801057d8:	e8 b0 b9 ff ff       	call   8010118d <filestat>
801057dd:	83 c4 10             	add    $0x10,%esp
}
801057e0:	c9                   	leave
801057e1:	c3                   	ret

801057e2 <sys_link>:

// Create the path new as a link to the same inode as old.
int
sys_link(void)
{
801057e2:	55                   	push   %ebp
801057e3:	89 e5                	mov    %esp,%ebp
801057e5:	83 ec 28             	sub    $0x28,%esp
  char name[DIRSIZ], *new, *old;
  struct inode *dp, *ip;

  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
801057e8:	83 ec 08             	sub    $0x8,%esp
801057eb:	8d 45 d8             	lea    -0x28(%ebp),%eax
801057ee:	50                   	push   %eax
801057ef:	6a 00                	push   $0x0
801057f1:	e8 a9 fc ff ff       	call   8010549f <argstr>
801057f6:	83 c4 10             	add    $0x10,%esp
801057f9:	85 c0                	test   %eax,%eax
801057fb:	78 15                	js     80105812 <sys_link+0x30>
801057fd:	83 ec 08             	sub    $0x8,%esp
80105800:	8d 45 dc             	lea    -0x24(%ebp),%eax
80105803:	50                   	push   %eax
80105804:	6a 01                	push   $0x1
80105806:	e8 94 fc ff ff       	call   8010549f <argstr>
8010580b:	83 c4 10             	add    $0x10,%esp
8010580e:	85 c0                	test   %eax,%eax
80105810:	79 0a                	jns    8010581c <sys_link+0x3a>
    return -1;
80105812:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105817:	e9 68 01 00 00       	jmp    80105984 <sys_link+0x1a2>

  begin_op();
8010581c:	e8 ff dc ff ff       	call   80103520 <begin_op>
  if((ip = namei(old)) == 0){
80105821:	8b 45 d8             	mov    -0x28(%ebp),%eax
80105824:	83 ec 0c             	sub    $0xc,%esp
80105827:	50                   	push   %eax
80105828:	e8 f8 cc ff ff       	call   80102525 <namei>
8010582d:	83 c4 10             	add    $0x10,%esp
80105830:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105833:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105837:	75 0f                	jne    80105848 <sys_link+0x66>
    end_op();
80105839:	e8 6e dd ff ff       	call   801035ac <end_op>
    return -1;
8010583e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105843:	e9 3c 01 00 00       	jmp    80105984 <sys_link+0x1a2>
  }

  ilock(ip);
80105848:	83 ec 0c             	sub    $0xc,%esp
8010584b:	ff 75 f4             	push   -0xc(%ebp)
8010584e:	e8 9f c1 ff ff       	call   801019f2 <ilock>
80105853:	83 c4 10             	add    $0x10,%esp
  if(ip->type == T_DIR){
80105856:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105859:	0f b7 40 50          	movzwl 0x50(%eax),%eax
8010585d:	66 83 f8 01          	cmp    $0x1,%ax
80105861:	75 1d                	jne    80105880 <sys_link+0x9e>
    iunlockput(ip);
80105863:	83 ec 0c             	sub    $0xc,%esp
80105866:	ff 75 f4             	push   -0xc(%ebp)
80105869:	e8 b5 c3 ff ff       	call   80101c23 <iunlockput>
8010586e:	83 c4 10             	add    $0x10,%esp
    end_op();
80105871:	e8 36 dd ff ff       	call   801035ac <end_op>
    return -1;
80105876:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010587b:	e9 04 01 00 00       	jmp    80105984 <sys_link+0x1a2>
  }

  ip->nlink++;
80105880:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105883:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105887:	83 c0 01             	add    $0x1,%eax
8010588a:	89 c2                	mov    %eax,%edx
8010588c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010588f:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
80105893:	83 ec 0c             	sub    $0xc,%esp
80105896:	ff 75 f4             	push   -0xc(%ebp)
80105899:	e8 77 bf ff ff       	call   80101815 <iupdate>
8010589e:	83 c4 10             	add    $0x10,%esp
  iunlock(ip);
801058a1:	83 ec 0c             	sub    $0xc,%esp
801058a4:	ff 75 f4             	push   -0xc(%ebp)
801058a7:	e8 59 c2 ff ff       	call   80101b05 <iunlock>
801058ac:	83 c4 10             	add    $0x10,%esp

  if((dp = nameiparent(new, name)) == 0)
801058af:	8b 45 dc             	mov    -0x24(%ebp),%eax
801058b2:	83 ec 08             	sub    $0x8,%esp
801058b5:	8d 55 e2             	lea    -0x1e(%ebp),%edx
801058b8:	52                   	push   %edx
801058b9:	50                   	push   %eax
801058ba:	e8 82 cc ff ff       	call   80102541 <nameiparent>
801058bf:	83 c4 10             	add    $0x10,%esp
801058c2:	89 45 f0             	mov    %eax,-0x10(%ebp)
801058c5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801058c9:	74 71                	je     8010593c <sys_link+0x15a>
    goto bad;
  ilock(dp);
801058cb:	83 ec 0c             	sub    $0xc,%esp
801058ce:	ff 75 f0             	push   -0x10(%ebp)
801058d1:	e8 1c c1 ff ff       	call   801019f2 <ilock>
801058d6:	83 c4 10             	add    $0x10,%esp
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
801058d9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801058dc:	8b 10                	mov    (%eax),%edx
801058de:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058e1:	8b 00                	mov    (%eax),%eax
801058e3:	39 c2                	cmp    %eax,%edx
801058e5:	75 1d                	jne    80105904 <sys_link+0x122>
801058e7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058ea:	8b 40 04             	mov    0x4(%eax),%eax
801058ed:	83 ec 04             	sub    $0x4,%esp
801058f0:	50                   	push   %eax
801058f1:	8d 45 e2             	lea    -0x1e(%ebp),%eax
801058f4:	50                   	push   %eax
801058f5:	ff 75 f0             	push   -0x10(%ebp)
801058f8:	e8 91 c9 ff ff       	call   8010228e <dirlink>
801058fd:	83 c4 10             	add    $0x10,%esp
80105900:	85 c0                	test   %eax,%eax
80105902:	79 10                	jns    80105914 <sys_link+0x132>
    iunlockput(dp);
80105904:	83 ec 0c             	sub    $0xc,%esp
80105907:	ff 75 f0             	push   -0x10(%ebp)
8010590a:	e8 14 c3 ff ff       	call   80101c23 <iunlockput>
8010590f:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105912:	eb 29                	jmp    8010593d <sys_link+0x15b>
  }
  iunlockput(dp);
80105914:	83 ec 0c             	sub    $0xc,%esp
80105917:	ff 75 f0             	push   -0x10(%ebp)
8010591a:	e8 04 c3 ff ff       	call   80101c23 <iunlockput>
8010591f:	83 c4 10             	add    $0x10,%esp
  iput(ip);
80105922:	83 ec 0c             	sub    $0xc,%esp
80105925:	ff 75 f4             	push   -0xc(%ebp)
80105928:	e8 26 c2 ff ff       	call   80101b53 <iput>
8010592d:	83 c4 10             	add    $0x10,%esp

  end_op();
80105930:	e8 77 dc ff ff       	call   801035ac <end_op>

  return 0;
80105935:	b8 00 00 00 00       	mov    $0x0,%eax
8010593a:	eb 48                	jmp    80105984 <sys_link+0x1a2>
    goto bad;
8010593c:	90                   	nop

bad:
  ilock(ip);
8010593d:	83 ec 0c             	sub    $0xc,%esp
80105940:	ff 75 f4             	push   -0xc(%ebp)
80105943:	e8 aa c0 ff ff       	call   801019f2 <ilock>
80105948:	83 c4 10             	add    $0x10,%esp
  ip->nlink--;
8010594b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010594e:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105952:	83 e8 01             	sub    $0x1,%eax
80105955:	89 c2                	mov    %eax,%edx
80105957:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010595a:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
8010595e:	83 ec 0c             	sub    $0xc,%esp
80105961:	ff 75 f4             	push   -0xc(%ebp)
80105964:	e8 ac be ff ff       	call   80101815 <iupdate>
80105969:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
8010596c:	83 ec 0c             	sub    $0xc,%esp
8010596f:	ff 75 f4             	push   -0xc(%ebp)
80105972:	e8 ac c2 ff ff       	call   80101c23 <iunlockput>
80105977:	83 c4 10             	add    $0x10,%esp
  end_op();
8010597a:	e8 2d dc ff ff       	call   801035ac <end_op>
  return -1;
8010597f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105984:	c9                   	leave
80105985:	c3                   	ret

80105986 <isdirempty>:

// Is the directory dp empty except for "." and ".." ?
static int
isdirempty(struct inode *dp)
{
80105986:	55                   	push   %ebp
80105987:	89 e5                	mov    %esp,%ebp
80105989:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;

  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
8010598c:	c7 45 f4 20 00 00 00 	movl   $0x20,-0xc(%ebp)
80105993:	eb 40                	jmp    801059d5 <isdirempty+0x4f>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105995:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105998:	6a 10                	push   $0x10
8010599a:	50                   	push   %eax
8010599b:	8d 45 e4             	lea    -0x1c(%ebp),%eax
8010599e:	50                   	push   %eax
8010599f:	ff 75 08             	push   0x8(%ebp)
801059a2:	e8 37 c5 ff ff       	call   80101ede <readi>
801059a7:	83 c4 10             	add    $0x10,%esp
801059aa:	83 f8 10             	cmp    $0x10,%eax
801059ad:	74 0d                	je     801059bc <isdirempty+0x36>
      panic("isdirempty: readi");
801059af:	83 ec 0c             	sub    $0xc,%esp
801059b2:	68 78 ab 10 80       	push   $0x8010ab78
801059b7:	e8 ed ab ff ff       	call   801005a9 <panic>
    if(de.inum != 0)
801059bc:	0f b7 45 e4          	movzwl -0x1c(%ebp),%eax
801059c0:	66 85 c0             	test   %ax,%ax
801059c3:	74 07                	je     801059cc <isdirempty+0x46>
      return 0;
801059c5:	b8 00 00 00 00       	mov    $0x0,%eax
801059ca:	eb 1b                	jmp    801059e7 <isdirempty+0x61>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
801059cc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801059cf:	83 c0 10             	add    $0x10,%eax
801059d2:	89 45 f4             	mov    %eax,-0xc(%ebp)
801059d5:	8b 45 08             	mov    0x8(%ebp),%eax
801059d8:	8b 40 58             	mov    0x58(%eax),%eax
801059db:	8b 55 f4             	mov    -0xc(%ebp),%edx
801059de:	39 c2                	cmp    %eax,%edx
801059e0:	72 b3                	jb     80105995 <isdirempty+0xf>
  }
  return 1;
801059e2:	b8 01 00 00 00       	mov    $0x1,%eax
}
801059e7:	c9                   	leave
801059e8:	c3                   	ret

801059e9 <sys_unlink>:

//PAGEBREAK!
int
sys_unlink(void)
{
801059e9:	55                   	push   %ebp
801059ea:	89 e5                	mov    %esp,%ebp
801059ec:	83 ec 38             	sub    $0x38,%esp
  struct inode *ip, *dp;
  struct dirent de;
  char name[DIRSIZ], *path;
  uint off;

  if(argstr(0, &path) < 0)
801059ef:	83 ec 08             	sub    $0x8,%esp
801059f2:	8d 45 cc             	lea    -0x34(%ebp),%eax
801059f5:	50                   	push   %eax
801059f6:	6a 00                	push   $0x0
801059f8:	e8 a2 fa ff ff       	call   8010549f <argstr>
801059fd:	83 c4 10             	add    $0x10,%esp
80105a00:	85 c0                	test   %eax,%eax
80105a02:	79 0a                	jns    80105a0e <sys_unlink+0x25>
    return -1;
80105a04:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a09:	e9 bf 01 00 00       	jmp    80105bcd <sys_unlink+0x1e4>

  begin_op();
80105a0e:	e8 0d db ff ff       	call   80103520 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
80105a13:	8b 45 cc             	mov    -0x34(%ebp),%eax
80105a16:	83 ec 08             	sub    $0x8,%esp
80105a19:	8d 55 d2             	lea    -0x2e(%ebp),%edx
80105a1c:	52                   	push   %edx
80105a1d:	50                   	push   %eax
80105a1e:	e8 1e cb ff ff       	call   80102541 <nameiparent>
80105a23:	83 c4 10             	add    $0x10,%esp
80105a26:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105a29:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105a2d:	75 0f                	jne    80105a3e <sys_unlink+0x55>
    end_op();
80105a2f:	e8 78 db ff ff       	call   801035ac <end_op>
    return -1;
80105a34:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a39:	e9 8f 01 00 00       	jmp    80105bcd <sys_unlink+0x1e4>
  }

  ilock(dp);
80105a3e:	83 ec 0c             	sub    $0xc,%esp
80105a41:	ff 75 f4             	push   -0xc(%ebp)
80105a44:	e8 a9 bf ff ff       	call   801019f2 <ilock>
80105a49:	83 c4 10             	add    $0x10,%esp

  // Cannot unlink "." or "..".
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
80105a4c:	83 ec 08             	sub    $0x8,%esp
80105a4f:	68 8a ab 10 80       	push   $0x8010ab8a
80105a54:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105a57:	50                   	push   %eax
80105a58:	e8 5c c7 ff ff       	call   801021b9 <namecmp>
80105a5d:	83 c4 10             	add    $0x10,%esp
80105a60:	85 c0                	test   %eax,%eax
80105a62:	0f 84 49 01 00 00    	je     80105bb1 <sys_unlink+0x1c8>
80105a68:	83 ec 08             	sub    $0x8,%esp
80105a6b:	68 8c ab 10 80       	push   $0x8010ab8c
80105a70:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105a73:	50                   	push   %eax
80105a74:	e8 40 c7 ff ff       	call   801021b9 <namecmp>
80105a79:	83 c4 10             	add    $0x10,%esp
80105a7c:	85 c0                	test   %eax,%eax
80105a7e:	0f 84 2d 01 00 00    	je     80105bb1 <sys_unlink+0x1c8>
    goto bad;

  if((ip = dirlookup(dp, name, &off)) == 0)
80105a84:	83 ec 04             	sub    $0x4,%esp
80105a87:	8d 45 c8             	lea    -0x38(%ebp),%eax
80105a8a:	50                   	push   %eax
80105a8b:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105a8e:	50                   	push   %eax
80105a8f:	ff 75 f4             	push   -0xc(%ebp)
80105a92:	e8 3d c7 ff ff       	call   801021d4 <dirlookup>
80105a97:	83 c4 10             	add    $0x10,%esp
80105a9a:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105a9d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105aa1:	0f 84 0d 01 00 00    	je     80105bb4 <sys_unlink+0x1cb>
    goto bad;
  ilock(ip);
80105aa7:	83 ec 0c             	sub    $0xc,%esp
80105aaa:	ff 75 f0             	push   -0x10(%ebp)
80105aad:	e8 40 bf ff ff       	call   801019f2 <ilock>
80105ab2:	83 c4 10             	add    $0x10,%esp

  if(ip->nlink < 1)
80105ab5:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ab8:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105abc:	66 85 c0             	test   %ax,%ax
80105abf:	7f 0d                	jg     80105ace <sys_unlink+0xe5>
    panic("unlink: nlink < 1");
80105ac1:	83 ec 0c             	sub    $0xc,%esp
80105ac4:	68 8f ab 10 80       	push   $0x8010ab8f
80105ac9:	e8 db aa ff ff       	call   801005a9 <panic>
  if(ip->type == T_DIR && !isdirempty(ip)){
80105ace:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ad1:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105ad5:	66 83 f8 01          	cmp    $0x1,%ax
80105ad9:	75 25                	jne    80105b00 <sys_unlink+0x117>
80105adb:	83 ec 0c             	sub    $0xc,%esp
80105ade:	ff 75 f0             	push   -0x10(%ebp)
80105ae1:	e8 a0 fe ff ff       	call   80105986 <isdirempty>
80105ae6:	83 c4 10             	add    $0x10,%esp
80105ae9:	85 c0                	test   %eax,%eax
80105aeb:	75 13                	jne    80105b00 <sys_unlink+0x117>
    iunlockput(ip);
80105aed:	83 ec 0c             	sub    $0xc,%esp
80105af0:	ff 75 f0             	push   -0x10(%ebp)
80105af3:	e8 2b c1 ff ff       	call   80101c23 <iunlockput>
80105af8:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105afb:	e9 b5 00 00 00       	jmp    80105bb5 <sys_unlink+0x1cc>
  }

  memset(&de, 0, sizeof(de));
80105b00:	83 ec 04             	sub    $0x4,%esp
80105b03:	6a 10                	push   $0x10
80105b05:	6a 00                	push   $0x0
80105b07:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105b0a:	50                   	push   %eax
80105b0b:	e8 cf f5 ff ff       	call   801050df <memset>
80105b10:	83 c4 10             	add    $0x10,%esp
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105b13:	8b 45 c8             	mov    -0x38(%ebp),%eax
80105b16:	6a 10                	push   $0x10
80105b18:	50                   	push   %eax
80105b19:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105b1c:	50                   	push   %eax
80105b1d:	ff 75 f4             	push   -0xc(%ebp)
80105b20:	e8 0e c5 ff ff       	call   80102033 <writei>
80105b25:	83 c4 10             	add    $0x10,%esp
80105b28:	83 f8 10             	cmp    $0x10,%eax
80105b2b:	74 0d                	je     80105b3a <sys_unlink+0x151>
    panic("unlink: writei");
80105b2d:	83 ec 0c             	sub    $0xc,%esp
80105b30:	68 a1 ab 10 80       	push   $0x8010aba1
80105b35:	e8 6f aa ff ff       	call   801005a9 <panic>
  if(ip->type == T_DIR){
80105b3a:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b3d:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105b41:	66 83 f8 01          	cmp    $0x1,%ax
80105b45:	75 21                	jne    80105b68 <sys_unlink+0x17f>
    dp->nlink--;
80105b47:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105b4a:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105b4e:	83 e8 01             	sub    $0x1,%eax
80105b51:	89 c2                	mov    %eax,%edx
80105b53:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105b56:	66 89 50 56          	mov    %dx,0x56(%eax)
    iupdate(dp);
80105b5a:	83 ec 0c             	sub    $0xc,%esp
80105b5d:	ff 75 f4             	push   -0xc(%ebp)
80105b60:	e8 b0 bc ff ff       	call   80101815 <iupdate>
80105b65:	83 c4 10             	add    $0x10,%esp
  }
  iunlockput(dp);
80105b68:	83 ec 0c             	sub    $0xc,%esp
80105b6b:	ff 75 f4             	push   -0xc(%ebp)
80105b6e:	e8 b0 c0 ff ff       	call   80101c23 <iunlockput>
80105b73:	83 c4 10             	add    $0x10,%esp

  ip->nlink--;
80105b76:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b79:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105b7d:	83 e8 01             	sub    $0x1,%eax
80105b80:	89 c2                	mov    %eax,%edx
80105b82:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b85:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
80105b89:	83 ec 0c             	sub    $0xc,%esp
80105b8c:	ff 75 f0             	push   -0x10(%ebp)
80105b8f:	e8 81 bc ff ff       	call   80101815 <iupdate>
80105b94:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80105b97:	83 ec 0c             	sub    $0xc,%esp
80105b9a:	ff 75 f0             	push   -0x10(%ebp)
80105b9d:	e8 81 c0 ff ff       	call   80101c23 <iunlockput>
80105ba2:	83 c4 10             	add    $0x10,%esp

  end_op();
80105ba5:	e8 02 da ff ff       	call   801035ac <end_op>

  return 0;
80105baa:	b8 00 00 00 00       	mov    $0x0,%eax
80105baf:	eb 1c                	jmp    80105bcd <sys_unlink+0x1e4>
    goto bad;
80105bb1:	90                   	nop
80105bb2:	eb 01                	jmp    80105bb5 <sys_unlink+0x1cc>
    goto bad;
80105bb4:	90                   	nop

bad:
  iunlockput(dp);
80105bb5:	83 ec 0c             	sub    $0xc,%esp
80105bb8:	ff 75 f4             	push   -0xc(%ebp)
80105bbb:	e8 63 c0 ff ff       	call   80101c23 <iunlockput>
80105bc0:	83 c4 10             	add    $0x10,%esp
  end_op();
80105bc3:	e8 e4 d9 ff ff       	call   801035ac <end_op>
  return -1;
80105bc8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105bcd:	c9                   	leave
80105bce:	c3                   	ret

80105bcf <create>:

static struct inode*
create(char *path, short type, short major, short minor)
{
80105bcf:	55                   	push   %ebp
80105bd0:	89 e5                	mov    %esp,%ebp
80105bd2:	83 ec 38             	sub    $0x38,%esp
80105bd5:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80105bd8:	8b 55 10             	mov    0x10(%ebp),%edx
80105bdb:	8b 45 14             	mov    0x14(%ebp),%eax
80105bde:	66 89 4d d4          	mov    %cx,-0x2c(%ebp)
80105be2:	66 89 55 d0          	mov    %dx,-0x30(%ebp)
80105be6:	66 89 45 cc          	mov    %ax,-0x34(%ebp)
  uint off;
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
80105bea:	83 ec 08             	sub    $0x8,%esp
80105bed:	8d 45 de             	lea    -0x22(%ebp),%eax
80105bf0:	50                   	push   %eax
80105bf1:	ff 75 08             	push   0x8(%ebp)
80105bf4:	e8 48 c9 ff ff       	call   80102541 <nameiparent>
80105bf9:	83 c4 10             	add    $0x10,%esp
80105bfc:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105bff:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105c03:	75 0a                	jne    80105c0f <create+0x40>
    return 0;
80105c05:	b8 00 00 00 00       	mov    $0x0,%eax
80105c0a:	e9 90 01 00 00       	jmp    80105d9f <create+0x1d0>
  ilock(dp);
80105c0f:	83 ec 0c             	sub    $0xc,%esp
80105c12:	ff 75 f4             	push   -0xc(%ebp)
80105c15:	e8 d8 bd ff ff       	call   801019f2 <ilock>
80105c1a:	83 c4 10             	add    $0x10,%esp

  if((ip = dirlookup(dp, name, &off)) != 0){
80105c1d:	83 ec 04             	sub    $0x4,%esp
80105c20:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105c23:	50                   	push   %eax
80105c24:	8d 45 de             	lea    -0x22(%ebp),%eax
80105c27:	50                   	push   %eax
80105c28:	ff 75 f4             	push   -0xc(%ebp)
80105c2b:	e8 a4 c5 ff ff       	call   801021d4 <dirlookup>
80105c30:	83 c4 10             	add    $0x10,%esp
80105c33:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105c36:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105c3a:	74 50                	je     80105c8c <create+0xbd>
    iunlockput(dp);
80105c3c:	83 ec 0c             	sub    $0xc,%esp
80105c3f:	ff 75 f4             	push   -0xc(%ebp)
80105c42:	e8 dc bf ff ff       	call   80101c23 <iunlockput>
80105c47:	83 c4 10             	add    $0x10,%esp
    ilock(ip);
80105c4a:	83 ec 0c             	sub    $0xc,%esp
80105c4d:	ff 75 f0             	push   -0x10(%ebp)
80105c50:	e8 9d bd ff ff       	call   801019f2 <ilock>
80105c55:	83 c4 10             	add    $0x10,%esp
    if(type == T_FILE && ip->type == T_FILE)
80105c58:	66 83 7d d4 02       	cmpw   $0x2,-0x2c(%ebp)
80105c5d:	75 15                	jne    80105c74 <create+0xa5>
80105c5f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c62:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105c66:	66 83 f8 02          	cmp    $0x2,%ax
80105c6a:	75 08                	jne    80105c74 <create+0xa5>
      return ip;
80105c6c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c6f:	e9 2b 01 00 00       	jmp    80105d9f <create+0x1d0>
    iunlockput(ip);
80105c74:	83 ec 0c             	sub    $0xc,%esp
80105c77:	ff 75 f0             	push   -0x10(%ebp)
80105c7a:	e8 a4 bf ff ff       	call   80101c23 <iunlockput>
80105c7f:	83 c4 10             	add    $0x10,%esp
    return 0;
80105c82:	b8 00 00 00 00       	mov    $0x0,%eax
80105c87:	e9 13 01 00 00       	jmp    80105d9f <create+0x1d0>
  }

  if((ip = ialloc(dp->dev, type)) == 0)
80105c8c:	0f bf 55 d4          	movswl -0x2c(%ebp),%edx
80105c90:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105c93:	8b 00                	mov    (%eax),%eax
80105c95:	83 ec 08             	sub    $0x8,%esp
80105c98:	52                   	push   %edx
80105c99:	50                   	push   %eax
80105c9a:	e8 a0 ba ff ff       	call   8010173f <ialloc>
80105c9f:	83 c4 10             	add    $0x10,%esp
80105ca2:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105ca5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105ca9:	75 0d                	jne    80105cb8 <create+0xe9>
    panic("create: ialloc");
80105cab:	83 ec 0c             	sub    $0xc,%esp
80105cae:	68 b0 ab 10 80       	push   $0x8010abb0
80105cb3:	e8 f1 a8 ff ff       	call   801005a9 <panic>

  ilock(ip);
80105cb8:	83 ec 0c             	sub    $0xc,%esp
80105cbb:	ff 75 f0             	push   -0x10(%ebp)
80105cbe:	e8 2f bd ff ff       	call   801019f2 <ilock>
80105cc3:	83 c4 10             	add    $0x10,%esp
  ip->major = major;
80105cc6:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105cc9:	0f b7 55 d0          	movzwl -0x30(%ebp),%edx
80105ccd:	66 89 50 52          	mov    %dx,0x52(%eax)
  ip->minor = minor;
80105cd1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105cd4:	0f b7 55 cc          	movzwl -0x34(%ebp),%edx
80105cd8:	66 89 50 54          	mov    %dx,0x54(%eax)
  ip->nlink = 1;
80105cdc:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105cdf:	66 c7 40 56 01 00    	movw   $0x1,0x56(%eax)
  iupdate(ip);
80105ce5:	83 ec 0c             	sub    $0xc,%esp
80105ce8:	ff 75 f0             	push   -0x10(%ebp)
80105ceb:	e8 25 bb ff ff       	call   80101815 <iupdate>
80105cf0:	83 c4 10             	add    $0x10,%esp

  if(type == T_DIR){  // Create . and .. entries.
80105cf3:	66 83 7d d4 01       	cmpw   $0x1,-0x2c(%ebp)
80105cf8:	75 6a                	jne    80105d64 <create+0x195>
    dp->nlink++;  // for ".."
80105cfa:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105cfd:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105d01:	83 c0 01             	add    $0x1,%eax
80105d04:	89 c2                	mov    %eax,%edx
80105d06:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d09:	66 89 50 56          	mov    %dx,0x56(%eax)
    iupdate(dp);
80105d0d:	83 ec 0c             	sub    $0xc,%esp
80105d10:	ff 75 f4             	push   -0xc(%ebp)
80105d13:	e8 fd ba ff ff       	call   80101815 <iupdate>
80105d18:	83 c4 10             	add    $0x10,%esp
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
80105d1b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d1e:	8b 40 04             	mov    0x4(%eax),%eax
80105d21:	83 ec 04             	sub    $0x4,%esp
80105d24:	50                   	push   %eax
80105d25:	68 8a ab 10 80       	push   $0x8010ab8a
80105d2a:	ff 75 f0             	push   -0x10(%ebp)
80105d2d:	e8 5c c5 ff ff       	call   8010228e <dirlink>
80105d32:	83 c4 10             	add    $0x10,%esp
80105d35:	85 c0                	test   %eax,%eax
80105d37:	78 1e                	js     80105d57 <create+0x188>
80105d39:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d3c:	8b 40 04             	mov    0x4(%eax),%eax
80105d3f:	83 ec 04             	sub    $0x4,%esp
80105d42:	50                   	push   %eax
80105d43:	68 8c ab 10 80       	push   $0x8010ab8c
80105d48:	ff 75 f0             	push   -0x10(%ebp)
80105d4b:	e8 3e c5 ff ff       	call   8010228e <dirlink>
80105d50:	83 c4 10             	add    $0x10,%esp
80105d53:	85 c0                	test   %eax,%eax
80105d55:	79 0d                	jns    80105d64 <create+0x195>
      panic("create dots");
80105d57:	83 ec 0c             	sub    $0xc,%esp
80105d5a:	68 bf ab 10 80       	push   $0x8010abbf
80105d5f:	e8 45 a8 ff ff       	call   801005a9 <panic>
  }

  if(dirlink(dp, name, ip->inum) < 0)
80105d64:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d67:	8b 40 04             	mov    0x4(%eax),%eax
80105d6a:	83 ec 04             	sub    $0x4,%esp
80105d6d:	50                   	push   %eax
80105d6e:	8d 45 de             	lea    -0x22(%ebp),%eax
80105d71:	50                   	push   %eax
80105d72:	ff 75 f4             	push   -0xc(%ebp)
80105d75:	e8 14 c5 ff ff       	call   8010228e <dirlink>
80105d7a:	83 c4 10             	add    $0x10,%esp
80105d7d:	85 c0                	test   %eax,%eax
80105d7f:	79 0d                	jns    80105d8e <create+0x1bf>
    panic("create: dirlink");
80105d81:	83 ec 0c             	sub    $0xc,%esp
80105d84:	68 cb ab 10 80       	push   $0x8010abcb
80105d89:	e8 1b a8 ff ff       	call   801005a9 <panic>

  iunlockput(dp);
80105d8e:	83 ec 0c             	sub    $0xc,%esp
80105d91:	ff 75 f4             	push   -0xc(%ebp)
80105d94:	e8 8a be ff ff       	call   80101c23 <iunlockput>
80105d99:	83 c4 10             	add    $0x10,%esp

  return ip;
80105d9c:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80105d9f:	c9                   	leave
80105da0:	c3                   	ret

80105da1 <sys_open>:

int
sys_open(void)
{
80105da1:	55                   	push   %ebp
80105da2:	89 e5                	mov    %esp,%ebp
80105da4:	83 ec 28             	sub    $0x28,%esp
  char *path;
  int fd, omode;
  struct file *f;
  struct inode *ip;

  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
80105da7:	83 ec 08             	sub    $0x8,%esp
80105daa:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105dad:	50                   	push   %eax
80105dae:	6a 00                	push   $0x0
80105db0:	e8 ea f6 ff ff       	call   8010549f <argstr>
80105db5:	83 c4 10             	add    $0x10,%esp
80105db8:	85 c0                	test   %eax,%eax
80105dba:	78 15                	js     80105dd1 <sys_open+0x30>
80105dbc:	83 ec 08             	sub    $0x8,%esp
80105dbf:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105dc2:	50                   	push   %eax
80105dc3:	6a 01                	push   $0x1
80105dc5:	e8 40 f6 ff ff       	call   8010540a <argint>
80105dca:	83 c4 10             	add    $0x10,%esp
80105dcd:	85 c0                	test   %eax,%eax
80105dcf:	79 0a                	jns    80105ddb <sys_open+0x3a>
    return -1;
80105dd1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105dd6:	e9 61 01 00 00       	jmp    80105f3c <sys_open+0x19b>

  begin_op();
80105ddb:	e8 40 d7 ff ff       	call   80103520 <begin_op>

  if(omode & O_CREATE){
80105de0:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105de3:	25 00 02 00 00       	and    $0x200,%eax
80105de8:	85 c0                	test   %eax,%eax
80105dea:	74 2a                	je     80105e16 <sys_open+0x75>
    ip = create(path, T_FILE, 0, 0);
80105dec:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105def:	6a 00                	push   $0x0
80105df1:	6a 00                	push   $0x0
80105df3:	6a 02                	push   $0x2
80105df5:	50                   	push   %eax
80105df6:	e8 d4 fd ff ff       	call   80105bcf <create>
80105dfb:	83 c4 10             	add    $0x10,%esp
80105dfe:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(ip == 0){
80105e01:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105e05:	75 75                	jne    80105e7c <sys_open+0xdb>
      end_op();
80105e07:	e8 a0 d7 ff ff       	call   801035ac <end_op>
      return -1;
80105e0c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e11:	e9 26 01 00 00       	jmp    80105f3c <sys_open+0x19b>
    }
  } else {
    if((ip = namei(path)) == 0){
80105e16:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105e19:	83 ec 0c             	sub    $0xc,%esp
80105e1c:	50                   	push   %eax
80105e1d:	e8 03 c7 ff ff       	call   80102525 <namei>
80105e22:	83 c4 10             	add    $0x10,%esp
80105e25:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105e28:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105e2c:	75 0f                	jne    80105e3d <sys_open+0x9c>
      end_op();
80105e2e:	e8 79 d7 ff ff       	call   801035ac <end_op>
      return -1;
80105e33:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e38:	e9 ff 00 00 00       	jmp    80105f3c <sys_open+0x19b>
    }
    ilock(ip);
80105e3d:	83 ec 0c             	sub    $0xc,%esp
80105e40:	ff 75 f4             	push   -0xc(%ebp)
80105e43:	e8 aa bb ff ff       	call   801019f2 <ilock>
80105e48:	83 c4 10             	add    $0x10,%esp
    if(ip->type == T_DIR && omode != O_RDONLY){
80105e4b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e4e:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105e52:	66 83 f8 01          	cmp    $0x1,%ax
80105e56:	75 24                	jne    80105e7c <sys_open+0xdb>
80105e58:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105e5b:	85 c0                	test   %eax,%eax
80105e5d:	74 1d                	je     80105e7c <sys_open+0xdb>
      iunlockput(ip);
80105e5f:	83 ec 0c             	sub    $0xc,%esp
80105e62:	ff 75 f4             	push   -0xc(%ebp)
80105e65:	e8 b9 bd ff ff       	call   80101c23 <iunlockput>
80105e6a:	83 c4 10             	add    $0x10,%esp
      end_op();
80105e6d:	e8 3a d7 ff ff       	call   801035ac <end_op>
      return -1;
80105e72:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e77:	e9 c0 00 00 00       	jmp    80105f3c <sys_open+0x19b>
    }
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
80105e7c:	e8 66 b1 ff ff       	call   80100fe7 <filealloc>
80105e81:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105e84:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105e88:	74 17                	je     80105ea1 <sys_open+0x100>
80105e8a:	83 ec 0c             	sub    $0xc,%esp
80105e8d:	ff 75 f0             	push   -0x10(%ebp)
80105e90:	e8 33 f7 ff ff       	call   801055c8 <fdalloc>
80105e95:	83 c4 10             	add    $0x10,%esp
80105e98:	89 45 ec             	mov    %eax,-0x14(%ebp)
80105e9b:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80105e9f:	79 2e                	jns    80105ecf <sys_open+0x12e>
    if(f)
80105ea1:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105ea5:	74 0e                	je     80105eb5 <sys_open+0x114>
      fileclose(f);
80105ea7:	83 ec 0c             	sub    $0xc,%esp
80105eaa:	ff 75 f0             	push   -0x10(%ebp)
80105ead:	e8 f3 b1 ff ff       	call   801010a5 <fileclose>
80105eb2:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
80105eb5:	83 ec 0c             	sub    $0xc,%esp
80105eb8:	ff 75 f4             	push   -0xc(%ebp)
80105ebb:	e8 63 bd ff ff       	call   80101c23 <iunlockput>
80105ec0:	83 c4 10             	add    $0x10,%esp
    end_op();
80105ec3:	e8 e4 d6 ff ff       	call   801035ac <end_op>
    return -1;
80105ec8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ecd:	eb 6d                	jmp    80105f3c <sys_open+0x19b>
  }
  iunlock(ip);
80105ecf:	83 ec 0c             	sub    $0xc,%esp
80105ed2:	ff 75 f4             	push   -0xc(%ebp)
80105ed5:	e8 2b bc ff ff       	call   80101b05 <iunlock>
80105eda:	83 c4 10             	add    $0x10,%esp
  end_op();
80105edd:	e8 ca d6 ff ff       	call   801035ac <end_op>

  f->type = FD_INODE;
80105ee2:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ee5:	c7 00 02 00 00 00    	movl   $0x2,(%eax)
  f->ip = ip;
80105eeb:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105eee:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105ef1:	89 50 10             	mov    %edx,0x10(%eax)
  f->off = 0;
80105ef4:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ef7:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  f->readable = !(omode & O_WRONLY);
80105efe:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105f01:	83 e0 01             	and    $0x1,%eax
80105f04:	85 c0                	test   %eax,%eax
80105f06:	0f 94 c0             	sete   %al
80105f09:	89 c2                	mov    %eax,%edx
80105f0b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f0e:	88 50 08             	mov    %dl,0x8(%eax)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
80105f11:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105f14:	83 e0 01             	and    $0x1,%eax
80105f17:	85 c0                	test   %eax,%eax
80105f19:	75 0a                	jne    80105f25 <sys_open+0x184>
80105f1b:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105f1e:	83 e0 02             	and    $0x2,%eax
80105f21:	85 c0                	test   %eax,%eax
80105f23:	74 07                	je     80105f2c <sys_open+0x18b>
80105f25:	b8 01 00 00 00       	mov    $0x1,%eax
80105f2a:	eb 05                	jmp    80105f31 <sys_open+0x190>
80105f2c:	b8 00 00 00 00       	mov    $0x0,%eax
80105f31:	89 c2                	mov    %eax,%edx
80105f33:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f36:	88 50 09             	mov    %dl,0x9(%eax)
  return fd;
80105f39:	8b 45 ec             	mov    -0x14(%ebp),%eax
}
80105f3c:	c9                   	leave
80105f3d:	c3                   	ret

80105f3e <sys_mkdir>:

int
sys_mkdir(void)
{
80105f3e:	55                   	push   %ebp
80105f3f:	89 e5                	mov    %esp,%ebp
80105f41:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
80105f44:	e8 d7 d5 ff ff       	call   80103520 <begin_op>
  if(argstr(0, &path) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
80105f49:	83 ec 08             	sub    $0x8,%esp
80105f4c:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105f4f:	50                   	push   %eax
80105f50:	6a 00                	push   $0x0
80105f52:	e8 48 f5 ff ff       	call   8010549f <argstr>
80105f57:	83 c4 10             	add    $0x10,%esp
80105f5a:	85 c0                	test   %eax,%eax
80105f5c:	78 1b                	js     80105f79 <sys_mkdir+0x3b>
80105f5e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f61:	6a 00                	push   $0x0
80105f63:	6a 00                	push   $0x0
80105f65:	6a 01                	push   $0x1
80105f67:	50                   	push   %eax
80105f68:	e8 62 fc ff ff       	call   80105bcf <create>
80105f6d:	83 c4 10             	add    $0x10,%esp
80105f70:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105f73:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105f77:	75 0c                	jne    80105f85 <sys_mkdir+0x47>
    end_op();
80105f79:	e8 2e d6 ff ff       	call   801035ac <end_op>
    return -1;
80105f7e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105f83:	eb 18                	jmp    80105f9d <sys_mkdir+0x5f>
  }
  iunlockput(ip);
80105f85:	83 ec 0c             	sub    $0xc,%esp
80105f88:	ff 75 f4             	push   -0xc(%ebp)
80105f8b:	e8 93 bc ff ff       	call   80101c23 <iunlockput>
80105f90:	83 c4 10             	add    $0x10,%esp
  end_op();
80105f93:	e8 14 d6 ff ff       	call   801035ac <end_op>
  return 0;
80105f98:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105f9d:	c9                   	leave
80105f9e:	c3                   	ret

80105f9f <sys_mknod>:

int
sys_mknod(void)
{
80105f9f:	55                   	push   %ebp
80105fa0:	89 e5                	mov    %esp,%ebp
80105fa2:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip;
  char *path;
  int major, minor;

  begin_op();
80105fa5:	e8 76 d5 ff ff       	call   80103520 <begin_op>
  if((argstr(0, &path)) < 0 ||
80105faa:	83 ec 08             	sub    $0x8,%esp
80105fad:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105fb0:	50                   	push   %eax
80105fb1:	6a 00                	push   $0x0
80105fb3:	e8 e7 f4 ff ff       	call   8010549f <argstr>
80105fb8:	83 c4 10             	add    $0x10,%esp
80105fbb:	85 c0                	test   %eax,%eax
80105fbd:	78 4f                	js     8010600e <sys_mknod+0x6f>
     argint(1, &major) < 0 ||
80105fbf:	83 ec 08             	sub    $0x8,%esp
80105fc2:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105fc5:	50                   	push   %eax
80105fc6:	6a 01                	push   $0x1
80105fc8:	e8 3d f4 ff ff       	call   8010540a <argint>
80105fcd:	83 c4 10             	add    $0x10,%esp
  if((argstr(0, &path)) < 0 ||
80105fd0:	85 c0                	test   %eax,%eax
80105fd2:	78 3a                	js     8010600e <sys_mknod+0x6f>
     argint(2, &minor) < 0 ||
80105fd4:	83 ec 08             	sub    $0x8,%esp
80105fd7:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105fda:	50                   	push   %eax
80105fdb:	6a 02                	push   $0x2
80105fdd:	e8 28 f4 ff ff       	call   8010540a <argint>
80105fe2:	83 c4 10             	add    $0x10,%esp
     argint(1, &major) < 0 ||
80105fe5:	85 c0                	test   %eax,%eax
80105fe7:	78 25                	js     8010600e <sys_mknod+0x6f>
     (ip = create(path, T_DEV, major, minor)) == 0){
80105fe9:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105fec:	0f bf c8             	movswl %ax,%ecx
80105fef:	8b 45 ec             	mov    -0x14(%ebp),%eax
80105ff2:	0f bf d0             	movswl %ax,%edx
80105ff5:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ff8:	51                   	push   %ecx
80105ff9:	52                   	push   %edx
80105ffa:	6a 03                	push   $0x3
80105ffc:	50                   	push   %eax
80105ffd:	e8 cd fb ff ff       	call   80105bcf <create>
80106002:	83 c4 10             	add    $0x10,%esp
80106005:	89 45 f4             	mov    %eax,-0xc(%ebp)
     argint(2, &minor) < 0 ||
80106008:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010600c:	75 0c                	jne    8010601a <sys_mknod+0x7b>
    end_op();
8010600e:	e8 99 d5 ff ff       	call   801035ac <end_op>
    return -1;
80106013:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106018:	eb 18                	jmp    80106032 <sys_mknod+0x93>
  }
  iunlockput(ip);
8010601a:	83 ec 0c             	sub    $0xc,%esp
8010601d:	ff 75 f4             	push   -0xc(%ebp)
80106020:	e8 fe bb ff ff       	call   80101c23 <iunlockput>
80106025:	83 c4 10             	add    $0x10,%esp
  end_op();
80106028:	e8 7f d5 ff ff       	call   801035ac <end_op>
  return 0;
8010602d:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106032:	c9                   	leave
80106033:	c3                   	ret

80106034 <sys_chdir>:

int
sys_chdir(void)
{
80106034:	55                   	push   %ebp
80106035:	89 e5                	mov    %esp,%ebp
80106037:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;
  struct proc *curproc = myproc();
8010603a:	e8 d3 de ff ff       	call   80103f12 <myproc>
8010603f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  begin_op();
80106042:	e8 d9 d4 ff ff       	call   80103520 <begin_op>
  if(argstr(0, &path) < 0 || (ip = namei(path)) == 0){
80106047:	83 ec 08             	sub    $0x8,%esp
8010604a:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010604d:	50                   	push   %eax
8010604e:	6a 00                	push   $0x0
80106050:	e8 4a f4 ff ff       	call   8010549f <argstr>
80106055:	83 c4 10             	add    $0x10,%esp
80106058:	85 c0                	test   %eax,%eax
8010605a:	78 18                	js     80106074 <sys_chdir+0x40>
8010605c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010605f:	83 ec 0c             	sub    $0xc,%esp
80106062:	50                   	push   %eax
80106063:	e8 bd c4 ff ff       	call   80102525 <namei>
80106068:	83 c4 10             	add    $0x10,%esp
8010606b:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010606e:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80106072:	75 0c                	jne    80106080 <sys_chdir+0x4c>
    end_op();
80106074:	e8 33 d5 ff ff       	call   801035ac <end_op>
    return -1;
80106079:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010607e:	eb 68                	jmp    801060e8 <sys_chdir+0xb4>
  }
  ilock(ip);
80106080:	83 ec 0c             	sub    $0xc,%esp
80106083:	ff 75 f0             	push   -0x10(%ebp)
80106086:	e8 67 b9 ff ff       	call   801019f2 <ilock>
8010608b:	83 c4 10             	add    $0x10,%esp
  if(ip->type != T_DIR){
8010608e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106091:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80106095:	66 83 f8 01          	cmp    $0x1,%ax
80106099:	74 1a                	je     801060b5 <sys_chdir+0x81>
    iunlockput(ip);
8010609b:	83 ec 0c             	sub    $0xc,%esp
8010609e:	ff 75 f0             	push   -0x10(%ebp)
801060a1:	e8 7d bb ff ff       	call   80101c23 <iunlockput>
801060a6:	83 c4 10             	add    $0x10,%esp
    end_op();
801060a9:	e8 fe d4 ff ff       	call   801035ac <end_op>
    return -1;
801060ae:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801060b3:	eb 33                	jmp    801060e8 <sys_chdir+0xb4>
  }
  iunlock(ip);
801060b5:	83 ec 0c             	sub    $0xc,%esp
801060b8:	ff 75 f0             	push   -0x10(%ebp)
801060bb:	e8 45 ba ff ff       	call   80101b05 <iunlock>
801060c0:	83 c4 10             	add    $0x10,%esp
  iput(curproc->cwd);
801060c3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801060c6:	8b 40 68             	mov    0x68(%eax),%eax
801060c9:	83 ec 0c             	sub    $0xc,%esp
801060cc:	50                   	push   %eax
801060cd:	e8 81 ba ff ff       	call   80101b53 <iput>
801060d2:	83 c4 10             	add    $0x10,%esp
  end_op();
801060d5:	e8 d2 d4 ff ff       	call   801035ac <end_op>
  curproc->cwd = ip;
801060da:	8b 45 f4             	mov    -0xc(%ebp),%eax
801060dd:	8b 55 f0             	mov    -0x10(%ebp),%edx
801060e0:	89 50 68             	mov    %edx,0x68(%eax)
  return 0;
801060e3:	b8 00 00 00 00       	mov    $0x0,%eax
}
801060e8:	c9                   	leave
801060e9:	c3                   	ret

801060ea <sys_exec>:

int
sys_exec(void)
{
801060ea:	55                   	push   %ebp
801060eb:	89 e5                	mov    %esp,%ebp
801060ed:	81 ec 98 00 00 00    	sub    $0x98,%esp
  char *path, *argv[MAXARG];
  int i;
  uint uargv, uarg;

  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
801060f3:	83 ec 08             	sub    $0x8,%esp
801060f6:	8d 45 f0             	lea    -0x10(%ebp),%eax
801060f9:	50                   	push   %eax
801060fa:	6a 00                	push   $0x0
801060fc:	e8 9e f3 ff ff       	call   8010549f <argstr>
80106101:	83 c4 10             	add    $0x10,%esp
80106104:	85 c0                	test   %eax,%eax
80106106:	78 18                	js     80106120 <sys_exec+0x36>
80106108:	83 ec 08             	sub    $0x8,%esp
8010610b:	8d 85 6c ff ff ff    	lea    -0x94(%ebp),%eax
80106111:	50                   	push   %eax
80106112:	6a 01                	push   $0x1
80106114:	e8 f1 f2 ff ff       	call   8010540a <argint>
80106119:	83 c4 10             	add    $0x10,%esp
8010611c:	85 c0                	test   %eax,%eax
8010611e:	79 0a                	jns    8010612a <sys_exec+0x40>
    return -1;
80106120:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106125:	e9 c6 00 00 00       	jmp    801061f0 <sys_exec+0x106>
  }
  memset(argv, 0, sizeof(argv));
8010612a:	83 ec 04             	sub    $0x4,%esp
8010612d:	68 80 00 00 00       	push   $0x80
80106132:	6a 00                	push   $0x0
80106134:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
8010613a:	50                   	push   %eax
8010613b:	e8 9f ef ff ff       	call   801050df <memset>
80106140:	83 c4 10             	add    $0x10,%esp
  for(i=0;; i++){
80106143:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    if(i >= NELEM(argv))
8010614a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010614d:	83 f8 1f             	cmp    $0x1f,%eax
80106150:	76 0a                	jbe    8010615c <sys_exec+0x72>
      return -1;
80106152:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106157:	e9 94 00 00 00       	jmp    801061f0 <sys_exec+0x106>
    if(fetchint(uargv+4*i, (int*)&uarg) < 0)
8010615c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010615f:	c1 e0 02             	shl    $0x2,%eax
80106162:	89 c2                	mov    %eax,%edx
80106164:	8b 85 6c ff ff ff    	mov    -0x94(%ebp),%eax
8010616a:	01 c2                	add    %eax,%edx
8010616c:	83 ec 08             	sub    $0x8,%esp
8010616f:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
80106175:	50                   	push   %eax
80106176:	52                   	push   %edx
80106177:	e8 ed f1 ff ff       	call   80105369 <fetchint>
8010617c:	83 c4 10             	add    $0x10,%esp
8010617f:	85 c0                	test   %eax,%eax
80106181:	79 07                	jns    8010618a <sys_exec+0xa0>
      return -1;
80106183:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106188:	eb 66                	jmp    801061f0 <sys_exec+0x106>
    if(uarg == 0){
8010618a:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
80106190:	85 c0                	test   %eax,%eax
80106192:	75 27                	jne    801061bb <sys_exec+0xd1>
      argv[i] = 0;
80106194:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106197:	c7 84 85 70 ff ff ff 	movl   $0x0,-0x90(%ebp,%eax,4)
8010619e:	00 00 00 00 
      break;
801061a2:	90                   	nop
    }
    if(fetchstr(uarg, &argv[i]) < 0)
      return -1;
  }
  return exec(path, argv);
801061a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801061a6:	83 ec 08             	sub    $0x8,%esp
801061a9:	8d 95 70 ff ff ff    	lea    -0x90(%ebp),%edx
801061af:	52                   	push   %edx
801061b0:	50                   	push   %eax
801061b1:	e8 d4 a9 ff ff       	call   80100b8a <exec>
801061b6:	83 c4 10             	add    $0x10,%esp
801061b9:	eb 35                	jmp    801061f0 <sys_exec+0x106>
    if(fetchstr(uarg, &argv[i]) < 0)
801061bb:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
801061c1:	8b 55 f4             	mov    -0xc(%ebp),%edx
801061c4:	c1 e2 02             	shl    $0x2,%edx
801061c7:	01 c2                	add    %eax,%edx
801061c9:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
801061cf:	83 ec 08             	sub    $0x8,%esp
801061d2:	52                   	push   %edx
801061d3:	50                   	push   %eax
801061d4:	e8 cf f1 ff ff       	call   801053a8 <fetchstr>
801061d9:	83 c4 10             	add    $0x10,%esp
801061dc:	85 c0                	test   %eax,%eax
801061de:	79 07                	jns    801061e7 <sys_exec+0xfd>
      return -1;
801061e0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801061e5:	eb 09                	jmp    801061f0 <sys_exec+0x106>
  for(i=0;; i++){
801061e7:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    if(i >= NELEM(argv))
801061eb:	e9 5a ff ff ff       	jmp    8010614a <sys_exec+0x60>
}
801061f0:	c9                   	leave
801061f1:	c3                   	ret

801061f2 <sys_pipe>:

int
sys_pipe(void)
{
801061f2:	55                   	push   %ebp
801061f3:	89 e5                	mov    %esp,%ebp
801061f5:	83 ec 28             	sub    $0x28,%esp
  int *fd;
  struct file *rf, *wf;
  int fd0, fd1;

  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
801061f8:	83 ec 04             	sub    $0x4,%esp
801061fb:	6a 08                	push   $0x8
801061fd:	8d 45 ec             	lea    -0x14(%ebp),%eax
80106200:	50                   	push   %eax
80106201:	6a 00                	push   $0x0
80106203:	e8 2f f2 ff ff       	call   80105437 <argptr>
80106208:	83 c4 10             	add    $0x10,%esp
8010620b:	85 c0                	test   %eax,%eax
8010620d:	79 0a                	jns    80106219 <sys_pipe+0x27>
    return -1;
8010620f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106214:	e9 ae 00 00 00       	jmp    801062c7 <sys_pipe+0xd5>
  if(pipealloc(&rf, &wf) < 0)
80106219:	83 ec 08             	sub    $0x8,%esp
8010621c:	8d 45 e4             	lea    -0x1c(%ebp),%eax
8010621f:	50                   	push   %eax
80106220:	8d 45 e8             	lea    -0x18(%ebp),%eax
80106223:	50                   	push   %eax
80106224:	e8 26 d8 ff ff       	call   80103a4f <pipealloc>
80106229:	83 c4 10             	add    $0x10,%esp
8010622c:	85 c0                	test   %eax,%eax
8010622e:	79 0a                	jns    8010623a <sys_pipe+0x48>
    return -1;
80106230:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106235:	e9 8d 00 00 00       	jmp    801062c7 <sys_pipe+0xd5>
  fd0 = -1;
8010623a:	c7 45 f4 ff ff ff ff 	movl   $0xffffffff,-0xc(%ebp)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
80106241:	8b 45 e8             	mov    -0x18(%ebp),%eax
80106244:	83 ec 0c             	sub    $0xc,%esp
80106247:	50                   	push   %eax
80106248:	e8 7b f3 ff ff       	call   801055c8 <fdalloc>
8010624d:	83 c4 10             	add    $0x10,%esp
80106250:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106253:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106257:	78 18                	js     80106271 <sys_pipe+0x7f>
80106259:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010625c:	83 ec 0c             	sub    $0xc,%esp
8010625f:	50                   	push   %eax
80106260:	e8 63 f3 ff ff       	call   801055c8 <fdalloc>
80106265:	83 c4 10             	add    $0x10,%esp
80106268:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010626b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010626f:	79 3e                	jns    801062af <sys_pipe+0xbd>
    if(fd0 >= 0)
80106271:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106275:	78 13                	js     8010628a <sys_pipe+0x98>
      myproc()->ofile[fd0] = 0;
80106277:	e8 96 dc ff ff       	call   80103f12 <myproc>
8010627c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010627f:	83 c2 08             	add    $0x8,%edx
80106282:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80106289:	00 
    fileclose(rf);
8010628a:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010628d:	83 ec 0c             	sub    $0xc,%esp
80106290:	50                   	push   %eax
80106291:	e8 0f ae ff ff       	call   801010a5 <fileclose>
80106296:	83 c4 10             	add    $0x10,%esp
    fileclose(wf);
80106299:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010629c:	83 ec 0c             	sub    $0xc,%esp
8010629f:	50                   	push   %eax
801062a0:	e8 00 ae ff ff       	call   801010a5 <fileclose>
801062a5:	83 c4 10             	add    $0x10,%esp
    return -1;
801062a8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801062ad:	eb 18                	jmp    801062c7 <sys_pipe+0xd5>
  }
  fd[0] = fd0;
801062af:	8b 45 ec             	mov    -0x14(%ebp),%eax
801062b2:	8b 55 f4             	mov    -0xc(%ebp),%edx
801062b5:	89 10                	mov    %edx,(%eax)
  fd[1] = fd1;
801062b7:	8b 45 ec             	mov    -0x14(%ebp),%eax
801062ba:	8d 50 04             	lea    0x4(%eax),%edx
801062bd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801062c0:	89 02                	mov    %eax,(%edx)
  return 0;
801062c2:	b8 00 00 00 00       	mov    $0x0,%eax
}
801062c7:	c9                   	leave
801062c8:	c3                   	ret

801062c9 <sys_fork>:
#include "mmu.h"
#include "proc.h"

int
sys_fork(void)
{
801062c9:	55                   	push   %ebp
801062ca:	89 e5                	mov    %esp,%ebp
801062cc:	83 ec 08             	sub    $0x8,%esp
  return fork();
801062cf:	e8 5a df ff ff       	call   8010422e <fork>
}
801062d4:	c9                   	leave
801062d5:	c3                   	ret

801062d6 <sys_exit>:

int
sys_exit(void)
{
801062d6:	55                   	push   %ebp
801062d7:	89 e5                	mov    %esp,%ebp
801062d9:	83 ec 08             	sub    $0x8,%esp
  exit();
801062dc:	e8 c6 e0 ff ff       	call   801043a7 <exit>
  return 0;  // not reached
801062e1:	b8 00 00 00 00       	mov    $0x0,%eax
}
801062e6:	c9                   	leave
801062e7:	c3                   	ret

801062e8 <sys_wait>:

int
sys_wait(void)
{
801062e8:	55                   	push   %ebp
801062e9:	89 e5                	mov    %esp,%ebp
801062eb:	83 ec 08             	sub    $0x8,%esp
  return wait();
801062ee:	e8 d7 e1 ff ff       	call   801044ca <wait>
}
801062f3:	c9                   	leave
801062f4:	c3                   	ret

801062f5 <sys_kill>:

int
sys_kill(void)
{
801062f5:	55                   	push   %ebp
801062f6:	89 e5                	mov    %esp,%ebp
801062f8:	83 ec 18             	sub    $0x18,%esp
  int pid;

  if(argint(0, &pid) < 0)
801062fb:	83 ec 08             	sub    $0x8,%esp
801062fe:	8d 45 f4             	lea    -0xc(%ebp),%eax
80106301:	50                   	push   %eax
80106302:	6a 00                	push   $0x0
80106304:	e8 01 f1 ff ff       	call   8010540a <argint>
80106309:	83 c4 10             	add    $0x10,%esp
8010630c:	85 c0                	test   %eax,%eax
8010630e:	79 07                	jns    80106317 <sys_kill+0x22>
    return -1;
80106310:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106315:	eb 0f                	jmp    80106326 <sys_kill+0x31>
  return kill(pid);
80106317:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010631a:	83 ec 0c             	sub    $0xc,%esp
8010631d:	50                   	push   %eax
8010631e:	e8 43 e8 ff ff       	call   80104b66 <kill>
80106323:	83 c4 10             	add    $0x10,%esp
}
80106326:	c9                   	leave
80106327:	c3                   	ret

80106328 <sys_getpid>:

int
sys_getpid(void)
{
80106328:	55                   	push   %ebp
80106329:	89 e5                	mov    %esp,%ebp
8010632b:	83 ec 08             	sub    $0x8,%esp
  return myproc()->pid;
8010632e:	e8 df db ff ff       	call   80103f12 <myproc>
80106333:	8b 40 10             	mov    0x10(%eax),%eax
}
80106336:	c9                   	leave
80106337:	c3                   	ret

80106338 <sys_sbrk>:

int
sys_sbrk(void)
{
80106338:	55                   	push   %ebp
80106339:	89 e5                	mov    %esp,%ebp
8010633b:	83 ec 18             	sub    $0x18,%esp
  int addr;
  int n;

  if(argint(0, &n) < 0)
8010633e:	83 ec 08             	sub    $0x8,%esp
80106341:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106344:	50                   	push   %eax
80106345:	6a 00                	push   $0x0
80106347:	e8 be f0 ff ff       	call   8010540a <argint>
8010634c:	83 c4 10             	add    $0x10,%esp
8010634f:	85 c0                	test   %eax,%eax
80106351:	79 07                	jns    8010635a <sys_sbrk+0x22>
    return -1;
80106353:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106358:	eb 27                	jmp    80106381 <sys_sbrk+0x49>
  addr = myproc()->sz;
8010635a:	e8 b3 db ff ff       	call   80103f12 <myproc>
8010635f:	8b 00                	mov    (%eax),%eax
80106361:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(growproc(n) < 0)
80106364:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106367:	83 ec 0c             	sub    $0xc,%esp
8010636a:	50                   	push   %eax
8010636b:	e8 23 de ff ff       	call   80104193 <growproc>
80106370:	83 c4 10             	add    $0x10,%esp
80106373:	85 c0                	test   %eax,%eax
80106375:	79 07                	jns    8010637e <sys_sbrk+0x46>
    return -1;
80106377:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010637c:	eb 03                	jmp    80106381 <sys_sbrk+0x49>
  return addr;
8010637e:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80106381:	c9                   	leave
80106382:	c3                   	ret

80106383 <sys_sleep>:

int
sys_sleep(void)
{
80106383:	55                   	push   %ebp
80106384:	89 e5                	mov    %esp,%ebp
80106386:	83 ec 18             	sub    $0x18,%esp
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
80106389:	83 ec 08             	sub    $0x8,%esp
8010638c:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010638f:	50                   	push   %eax
80106390:	6a 00                	push   $0x0
80106392:	e8 73 f0 ff ff       	call   8010540a <argint>
80106397:	83 c4 10             	add    $0x10,%esp
8010639a:	85 c0                	test   %eax,%eax
8010639c:	79 07                	jns    801063a5 <sys_sleep+0x22>
    return -1;
8010639e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801063a3:	eb 76                	jmp    8010641b <sys_sleep+0x98>
  acquire(&tickslock);
801063a5:	83 ec 0c             	sub    $0xc,%esp
801063a8:	68 80 9c 11 80       	push   $0x80119c80
801063ad:	e8 b7 ea ff ff       	call   80104e69 <acquire>
801063b2:	83 c4 10             	add    $0x10,%esp
  ticks0 = ticks;
801063b5:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
801063ba:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(ticks - ticks0 < n){
801063bd:	eb 38                	jmp    801063f7 <sys_sleep+0x74>
    if(myproc()->killed){
801063bf:	e8 4e db ff ff       	call   80103f12 <myproc>
801063c4:	8b 40 24             	mov    0x24(%eax),%eax
801063c7:	85 c0                	test   %eax,%eax
801063c9:	74 17                	je     801063e2 <sys_sleep+0x5f>
      release(&tickslock);
801063cb:	83 ec 0c             	sub    $0xc,%esp
801063ce:	68 80 9c 11 80       	push   $0x80119c80
801063d3:	e8 ff ea ff ff       	call   80104ed7 <release>
801063d8:	83 c4 10             	add    $0x10,%esp
      return -1;
801063db:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801063e0:	eb 39                	jmp    8010641b <sys_sleep+0x98>
    }
    sleep(&ticks, &tickslock);
801063e2:	83 ec 08             	sub    $0x8,%esp
801063e5:	68 80 9c 11 80       	push   $0x80119c80
801063ea:	68 b4 9c 11 80       	push   $0x80119cb4
801063ef:	e8 51 e6 ff ff       	call   80104a45 <sleep>
801063f4:	83 c4 10             	add    $0x10,%esp
  while(ticks - ticks0 < n){
801063f7:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
801063fc:	2b 45 f4             	sub    -0xc(%ebp),%eax
801063ff:	8b 55 f0             	mov    -0x10(%ebp),%edx
80106402:	39 d0                	cmp    %edx,%eax
80106404:	72 b9                	jb     801063bf <sys_sleep+0x3c>
  }
  release(&tickslock);
80106406:	83 ec 0c             	sub    $0xc,%esp
80106409:	68 80 9c 11 80       	push   $0x80119c80
8010640e:	e8 c4 ea ff ff       	call   80104ed7 <release>
80106413:	83 c4 10             	add    $0x10,%esp
  return 0;
80106416:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010641b:	c9                   	leave
8010641c:	c3                   	ret

8010641d <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
8010641d:	55                   	push   %ebp
8010641e:	89 e5                	mov    %esp,%ebp
80106420:	83 ec 18             	sub    $0x18,%esp
  uint xticks;

  acquire(&tickslock);
80106423:	83 ec 0c             	sub    $0xc,%esp
80106426:	68 80 9c 11 80       	push   $0x80119c80
8010642b:	e8 39 ea ff ff       	call   80104e69 <acquire>
80106430:	83 c4 10             	add    $0x10,%esp
  xticks = ticks;
80106433:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
80106438:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&tickslock);
8010643b:	83 ec 0c             	sub    $0xc,%esp
8010643e:	68 80 9c 11 80       	push   $0x80119c80
80106443:	e8 8f ea ff ff       	call   80104ed7 <release>
80106448:	83 c4 10             	add    $0x10,%esp
  return xticks;
8010644b:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010644e:	c9                   	leave
8010644f:	c3                   	ret

80106450 <sys_exit2>:

int
sys_exit2(void)
{
80106450:	55                   	push   %ebp
80106451:	89 e5                	mov    %esp,%ebp
80106453:	83 ec 18             	sub    $0x18,%esp
  int status;
  // 유저가 넘긴 첫 번째 인자(status)를 정수형으로 가져옵니다.
  if(argint(0, &status) < 0)
80106456:	83 ec 08             	sub    $0x8,%esp
80106459:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010645c:	50                   	push   %eax
8010645d:	6a 00                	push   $0x0
8010645f:	e8 a6 ef ff ff       	call   8010540a <argint>
80106464:	83 c4 10             	add    $0x10,%esp
80106467:	85 c0                	test   %eax,%eax
80106469:	79 07                	jns    80106472 <sys_exit2+0x22>
    return -1;
8010646b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106470:	eb 14                	jmp    80106486 <sys_exit2+0x36>
  
  exit2(status);
80106472:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106475:	83 ec 0c             	sub    $0xc,%esp
80106478:	50                   	push   %eax
80106479:	e8 6f e1 ff ff       	call   801045ed <exit2>
8010647e:	83 c4 10             	add    $0x10,%esp
  return 0;  // not reached
80106481:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106486:	c9                   	leave
80106487:	c3                   	ret

80106488 <sys_wait2>:

int
sys_wait2(void)
{
80106488:	55                   	push   %ebp
80106489:	89 e5                	mov    %esp,%ebp
8010648b:	83 ec 18             	sub    $0x18,%esp
  int *status;
  // 유저가 넘긴 첫 번째 인자(포인터 주소)를 가져옵니다.
  if(argptr(0, (void*)&status, sizeof(int)) < 0)
8010648e:	83 ec 04             	sub    $0x4,%esp
80106491:	6a 04                	push   $0x4
80106493:	8d 45 f4             	lea    -0xc(%ebp),%eax
80106496:	50                   	push   %eax
80106497:	6a 00                	push   $0x0
80106499:	e8 99 ef ff ff       	call   80105437 <argptr>
8010649e:	83 c4 10             	add    $0x10,%esp
801064a1:	85 c0                	test   %eax,%eax
801064a3:	79 07                	jns    801064ac <sys_wait2+0x24>
    return -1;
801064a5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801064aa:	eb 0f                	jmp    801064bb <sys_wait2+0x33>
  
  return wait2(status);
801064ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801064af:	83 ec 0c             	sub    $0xc,%esp
801064b2:	50                   	push   %eax
801064b3:	e8 61 e2 ff ff       	call   80104719 <wait2>
801064b8:	83 c4 10             	add    $0x10,%esp
}
801064bb:	c9                   	leave
801064bc:	c3                   	ret

801064bd <sys_uthread_init>:

// sysproc.c
int
sys_uthread_init(void)
{
801064bd:	55                   	push   %ebp
801064be:	89 e5                	mov    %esp,%ebp
801064c0:	53                   	push   %ebx
801064c1:	83 ec 14             	sub    $0x14,%esp
  int addr;
  if(argint(0, &addr) < 0) // 유저가 보낸 주소값을 읽어옴
801064c4:	83 ec 08             	sub    $0x8,%esp
801064c7:	8d 45 f4             	lea    -0xc(%ebp),%eax
801064ca:	50                   	push   %eax
801064cb:	6a 00                	push   $0x0
801064cd:	e8 38 ef ff ff       	call   8010540a <argint>
801064d2:	83 c4 10             	add    $0x10,%esp
801064d5:	85 c0                	test   %eax,%eax
801064d7:	79 07                	jns    801064e0 <sys_uthread_init+0x23>
    return -1;
801064d9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801064de:	eb 24                	jmp    80106504 <sys_uthread_init+0x47>

  myproc()->scheduler = (uint)addr; // proc 구조체에 저장
801064e0:	8b 5d f4             	mov    -0xc(%ebp),%ebx
801064e3:	e8 2a da ff ff       	call   80103f12 <myproc>
801064e8:	89 da                	mov    %ebx,%edx
801064ea:	89 90 80 00 00 00    	mov    %edx,0x80(%eax)
  myproc()->is_scheduling = 0;    // 플래그 초기화
801064f0:	e8 1d da ff ff       	call   80103f12 <myproc>
801064f5:	c7 80 84 00 00 00 00 	movl   $0x0,0x84(%eax)
801064fc:	00 00 00 
  return 0;
801064ff:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106504:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106507:	c9                   	leave
80106508:	c3                   	ret

80106509 <sys_uthread_reset>:

// sysproc.c
int
sys_uthread_reset(void)
{
80106509:	55                   	push   %ebp
8010650a:	89 e5                	mov    %esp,%ebp
8010650c:	83 ec 08             	sub    $0x8,%esp
  myproc()->is_scheduling = 0; // 플래그를 다시 0으로 초기화
8010650f:	e8 fe d9 ff ff       	call   80103f12 <myproc>
80106514:	c7 80 84 00 00 00 00 	movl   $0x0,0x84(%eax)
8010651b:	00 00 00 
  return 0;
8010651e:	b8 00 00 00 00       	mov    $0x0,%eax
80106523:	c9                   	leave
80106524:	c3                   	ret

80106525 <alltraps>:

  # vectors.S sends all traps here.
.globl alltraps
alltraps:
  # Build trap frame.
  pushl %ds
80106525:	1e                   	push   %ds
  pushl %es
80106526:	06                   	push   %es
  pushl %fs
80106527:	0f a0                	push   %fs
  pushl %gs
80106529:	0f a8                	push   %gs
  pushal
8010652b:	60                   	pusha
  
  # Set up data segments.
  movw $(SEG_KDATA<<3), %ax
8010652c:	66 b8 10 00          	mov    $0x10,%ax
  movw %ax, %ds
80106530:	8e d8                	mov    %eax,%ds
  movw %ax, %es
80106532:	8e c0                	mov    %eax,%es

  # Call trap(tf), where tf=%esp
  pushl %esp
80106534:	54                   	push   %esp
  call trap
80106535:	e8 d7 01 00 00       	call   80106711 <trap>
  addl $4, %esp
8010653a:	83 c4 04             	add    $0x4,%esp

8010653d <trapret>:

  # Return falls through to trapret...
.globl trapret
trapret:
  popal
8010653d:	61                   	popa
  popl %gs
8010653e:	0f a9                	pop    %gs
  popl %fs
80106540:	0f a1                	pop    %fs
  popl %es
80106542:	07                   	pop    %es
  popl %ds
80106543:	1f                   	pop    %ds
  addl $0x8, %esp  # trapno and errcode
80106544:	83 c4 08             	add    $0x8,%esp
  iret
80106547:	cf                   	iret

80106548 <lidt>:
{
80106548:	55                   	push   %ebp
80106549:	89 e5                	mov    %esp,%ebp
8010654b:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
8010654e:	8b 45 0c             	mov    0xc(%ebp),%eax
80106551:	83 e8 01             	sub    $0x1,%eax
80106554:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80106558:	8b 45 08             	mov    0x8(%ebp),%eax
8010655b:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
8010655f:	8b 45 08             	mov    0x8(%ebp),%eax
80106562:	c1 e8 10             	shr    $0x10,%eax
80106565:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lidt (%0)" : : "r" (pd));
80106569:	8d 45 fa             	lea    -0x6(%ebp),%eax
8010656c:	0f 01 18             	lidtl  (%eax)
}
8010656f:	90                   	nop
80106570:	c9                   	leave
80106571:	c3                   	ret

80106572 <rcr2>:

static inline uint
rcr2(void)
{
80106572:	55                   	push   %ebp
80106573:	89 e5                	mov    %esp,%ebp
80106575:	83 ec 10             	sub    $0x10,%esp
  uint val;
  asm volatile("movl %%cr2,%0" : "=r" (val));
80106578:	0f 20 d0             	mov    %cr2,%eax
8010657b:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return val;
8010657e:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80106581:	c9                   	leave
80106582:	c3                   	ret

80106583 <tvinit>:
struct spinlock tickslock;
uint ticks;

void
tvinit(void)
{
80106583:	55                   	push   %ebp
80106584:	89 e5                	mov    %esp,%ebp
80106586:	83 ec 18             	sub    $0x18,%esp
  int i;

  for(i = 0; i < 256; i++)
80106589:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80106590:	e9 c3 00 00 00       	jmp    80106658 <tvinit+0xd5>
    SETGATE(idt[i], 0, SEG_KCODE<<3, vectors[i], 0);
80106595:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106598:	8b 04 85 88 f0 10 80 	mov    -0x7fef0f78(,%eax,4),%eax
8010659f:	89 c2                	mov    %eax,%edx
801065a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065a4:	66 89 14 c5 80 94 11 	mov    %dx,-0x7fee6b80(,%eax,8)
801065ab:	80 
801065ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065af:	66 c7 04 c5 82 94 11 	movw   $0x8,-0x7fee6b7e(,%eax,8)
801065b6:	80 08 00 
801065b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065bc:	0f b6 14 c5 84 94 11 	movzbl -0x7fee6b7c(,%eax,8),%edx
801065c3:	80 
801065c4:	83 e2 e0             	and    $0xffffffe0,%edx
801065c7:	88 14 c5 84 94 11 80 	mov    %dl,-0x7fee6b7c(,%eax,8)
801065ce:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065d1:	0f b6 14 c5 84 94 11 	movzbl -0x7fee6b7c(,%eax,8),%edx
801065d8:	80 
801065d9:	83 e2 1f             	and    $0x1f,%edx
801065dc:	88 14 c5 84 94 11 80 	mov    %dl,-0x7fee6b7c(,%eax,8)
801065e3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065e6:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
801065ed:	80 
801065ee:	83 e2 f0             	and    $0xfffffff0,%edx
801065f1:	83 ca 0e             	or     $0xe,%edx
801065f4:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
801065fb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065fe:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
80106605:	80 
80106606:	83 e2 ef             	and    $0xffffffef,%edx
80106609:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
80106610:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106613:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
8010661a:	80 
8010661b:	83 e2 9f             	and    $0xffffff9f,%edx
8010661e:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
80106625:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106628:	0f b6 14 c5 85 94 11 	movzbl -0x7fee6b7b(,%eax,8),%edx
8010662f:	80 
80106630:	83 ca 80             	or     $0xffffff80,%edx
80106633:	88 14 c5 85 94 11 80 	mov    %dl,-0x7fee6b7b(,%eax,8)
8010663a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010663d:	8b 04 85 88 f0 10 80 	mov    -0x7fef0f78(,%eax,4),%eax
80106644:	c1 e8 10             	shr    $0x10,%eax
80106647:	89 c2                	mov    %eax,%edx
80106649:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010664c:	66 89 14 c5 86 94 11 	mov    %dx,-0x7fee6b7a(,%eax,8)
80106653:	80 
  for(i = 0; i < 256; i++)
80106654:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106658:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
8010665f:	0f 8e 30 ff ff ff    	jle    80106595 <tvinit+0x12>
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
80106665:	a1 88 f1 10 80       	mov    0x8010f188,%eax
8010666a:	66 a3 80 96 11 80    	mov    %ax,0x80119680
80106670:	66 c7 05 82 96 11 80 	movw   $0x8,0x80119682
80106677:	08 00 
80106679:	0f b6 05 84 96 11 80 	movzbl 0x80119684,%eax
80106680:	83 e0 e0             	and    $0xffffffe0,%eax
80106683:	a2 84 96 11 80       	mov    %al,0x80119684
80106688:	0f b6 05 84 96 11 80 	movzbl 0x80119684,%eax
8010668f:	83 e0 1f             	and    $0x1f,%eax
80106692:	a2 84 96 11 80       	mov    %al,0x80119684
80106697:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
8010669e:	83 c8 0f             	or     $0xf,%eax
801066a1:	a2 85 96 11 80       	mov    %al,0x80119685
801066a6:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
801066ad:	83 e0 ef             	and    $0xffffffef,%eax
801066b0:	a2 85 96 11 80       	mov    %al,0x80119685
801066b5:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
801066bc:	83 c8 60             	or     $0x60,%eax
801066bf:	a2 85 96 11 80       	mov    %al,0x80119685
801066c4:	0f b6 05 85 96 11 80 	movzbl 0x80119685,%eax
801066cb:	83 c8 80             	or     $0xffffff80,%eax
801066ce:	a2 85 96 11 80       	mov    %al,0x80119685
801066d3:	a1 88 f1 10 80       	mov    0x8010f188,%eax
801066d8:	c1 e8 10             	shr    $0x10,%eax
801066db:	66 a3 86 96 11 80    	mov    %ax,0x80119686

  initlock(&tickslock, "time");
801066e1:	83 ec 08             	sub    $0x8,%esp
801066e4:	68 dc ab 10 80       	push   $0x8010abdc
801066e9:	68 80 9c 11 80       	push   $0x80119c80
801066ee:	e8 54 e7 ff ff       	call   80104e47 <initlock>
801066f3:	83 c4 10             	add    $0x10,%esp
}
801066f6:	90                   	nop
801066f7:	c9                   	leave
801066f8:	c3                   	ret

801066f9 <idtinit>:

void
idtinit(void)
{
801066f9:	55                   	push   %ebp
801066fa:	89 e5                	mov    %esp,%ebp
  lidt(idt, sizeof(idt));
801066fc:	68 00 08 00 00       	push   $0x800
80106701:	68 80 94 11 80       	push   $0x80119480
80106706:	e8 3d fe ff ff       	call   80106548 <lidt>
8010670b:	83 c4 08             	add    $0x8,%esp
}
8010670e:	90                   	nop
8010670f:	c9                   	leave
80106710:	c3                   	ret

80106711 <trap>:

//PAGEBREAK: 41
void
trap(struct trapframe *tf)
{
80106711:	55                   	push   %ebp
80106712:	89 e5                	mov    %esp,%ebp
80106714:	57                   	push   %edi
80106715:	56                   	push   %esi
80106716:	53                   	push   %ebx
80106717:	83 ec 1c             	sub    $0x1c,%esp
  if(tf->trapno == T_SYSCALL){
8010671a:	8b 45 08             	mov    0x8(%ebp),%eax
8010671d:	8b 40 30             	mov    0x30(%eax),%eax
80106720:	83 f8 40             	cmp    $0x40,%eax
80106723:	75 3b                	jne    80106760 <trap+0x4f>
    if(myproc()->killed)
80106725:	e8 e8 d7 ff ff       	call   80103f12 <myproc>
8010672a:	8b 40 24             	mov    0x24(%eax),%eax
8010672d:	85 c0                	test   %eax,%eax
8010672f:	74 05                	je     80106736 <trap+0x25>
      exit();
80106731:	e8 71 dc ff ff       	call   801043a7 <exit>
    myproc()->tf = tf;
80106736:	e8 d7 d7 ff ff       	call   80103f12 <myproc>
8010673b:	8b 55 08             	mov    0x8(%ebp),%edx
8010673e:	89 50 18             	mov    %edx,0x18(%eax)
    syscall();
80106741:	e8 90 ed ff ff       	call   801054d6 <syscall>
    if(myproc()->killed)
80106746:	e8 c7 d7 ff ff       	call   80103f12 <myproc>
8010674b:	8b 40 24             	mov    0x24(%eax),%eax
8010674e:	85 c0                	test   %eax,%eax
80106750:	0f 84 8d 02 00 00    	je     801069e3 <trap+0x2d2>
      exit();
80106756:	e8 4c dc ff ff       	call   801043a7 <exit>
    return;
8010675b:	e9 83 02 00 00       	jmp    801069e3 <trap+0x2d2>
  }

  switch(tf->trapno){
80106760:	8b 45 08             	mov    0x8(%ebp),%eax
80106763:	8b 40 30             	mov    0x30(%eax),%eax
80106766:	83 e8 20             	sub    $0x20,%eax
80106769:	83 f8 1f             	cmp    $0x1f,%eax
8010676c:	0f 87 3c 01 00 00    	ja     801068ae <trap+0x19d>
80106772:	8b 04 85 84 ac 10 80 	mov    -0x7fef537c(,%eax,4),%eax
80106779:	ff e0                	jmp    *%eax
  case T_IRQ0 + IRQ_TIMER:
    if(cpuid() == 0){
8010677b:	e8 ff d6 ff ff       	call   80103e7f <cpuid>
80106780:	85 c0                	test   %eax,%eax
80106782:	75 3d                	jne    801067c1 <trap+0xb0>
      acquire(&tickslock);
80106784:	83 ec 0c             	sub    $0xc,%esp
80106787:	68 80 9c 11 80       	push   $0x80119c80
8010678c:	e8 d8 e6 ff ff       	call   80104e69 <acquire>
80106791:	83 c4 10             	add    $0x10,%esp
      ticks++;
80106794:	a1 b4 9c 11 80       	mov    0x80119cb4,%eax
80106799:	83 c0 01             	add    $0x1,%eax
8010679c:	a3 b4 9c 11 80       	mov    %eax,0x80119cb4
      wakeup(&ticks);
801067a1:	83 ec 0c             	sub    $0xc,%esp
801067a4:	68 b4 9c 11 80       	push   $0x80119cb4
801067a9:	e8 81 e3 ff ff       	call   80104b2f <wakeup>
801067ae:	83 c4 10             	add    $0x10,%esp
      release(&tickslock);
801067b1:	83 ec 0c             	sub    $0xc,%esp
801067b4:	68 80 9c 11 80       	push   $0x80119c80
801067b9:	e8 19 e7 ff ff       	call   80104ed7 <release>
801067be:	83 c4 10             	add    $0x10,%esp
    }

    if(myproc() && (tf->cs & 3) == DPL_USER && myproc()->scheduler != 0 && myproc()->is_scheduling == 0){
801067c1:	e8 4c d7 ff ff       	call   80103f12 <myproc>
801067c6:	85 c0                	test   %eax,%eax
801067c8:	74 6f                	je     80106839 <trap+0x128>
801067ca:	8b 45 08             	mov    0x8(%ebp),%eax
801067cd:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
801067d1:	0f b7 c0             	movzwl %ax,%eax
801067d4:	83 e0 03             	and    $0x3,%eax
801067d7:	83 f8 03             	cmp    $0x3,%eax
801067da:	75 5d                	jne    80106839 <trap+0x128>
801067dc:	e8 31 d7 ff ff       	call   80103f12 <myproc>
801067e1:	8b 80 80 00 00 00    	mov    0x80(%eax),%eax
801067e7:	85 c0                	test   %eax,%eax
801067e9:	74 4e                	je     80106839 <trap+0x128>
801067eb:	e8 22 d7 ff ff       	call   80103f12 <myproc>
801067f0:	8b 80 84 00 00 00    	mov    0x84(%eax),%eax
801067f6:	85 c0                	test   %eax,%eax
801067f8:	75 3f                	jne    80106839 <trap+0x128>
      myproc()->is_scheduling = 1; // 스케줄러 진입 표시
801067fa:	e8 13 d7 ff ff       	call   80103f12 <myproc>
801067ff:	c7 80 84 00 00 00 01 	movl   $0x1,0x84(%eax)
80106806:	00 00 00 

      tf->esp -= 4; 
80106809:	8b 45 08             	mov    0x8(%ebp),%eax
8010680c:	8b 40 44             	mov    0x44(%eax),%eax
8010680f:	8d 50 fc             	lea    -0x4(%eax),%edx
80106812:	8b 45 08             	mov    0x8(%ebp),%eax
80106815:	89 50 44             	mov    %edx,0x44(%eax)
      *((uint*)(tf->esp)) = tf->eip;
80106818:	8b 45 08             	mov    0x8(%ebp),%eax
8010681b:	8b 40 44             	mov    0x44(%eax),%eax
8010681e:	89 c2                	mov    %eax,%edx
80106820:	8b 45 08             	mov    0x8(%ebp),%eax
80106823:	8b 40 38             	mov    0x38(%eax),%eax
80106826:	89 02                	mov    %eax,(%edx)

      tf->eip = myproc()->scheduler;
80106828:	e8 e5 d6 ff ff       	call   80103f12 <myproc>
8010682d:	8b 90 80 00 00 00    	mov    0x80(%eax),%edx
80106833:	8b 45 08             	mov    0x8(%ebp),%eax
80106836:	89 50 38             	mov    %edx,0x38(%eax)
}

    lapiceoi();
80106839:	e8 c2 c7 ff ff       	call   80103000 <lapiceoi>
    break;
8010683e:	e9 20 01 00 00       	jmp    80106963 <trap+0x252>
  case T_IRQ0 + IRQ_IDE:
    ideintr();
80106843:	e8 14 c0 ff ff       	call   8010285c <ideintr>
    lapiceoi();
80106848:	e8 b3 c7 ff ff       	call   80103000 <lapiceoi>
    break;
8010684d:	e9 11 01 00 00       	jmp    80106963 <trap+0x252>
  case T_IRQ0 + IRQ_IDE+1:
    // Bochs generates spurious IDE1 interrupts.
    break;
  case T_IRQ0 + IRQ_KBD:
    kbdintr();
80106852:	e8 f4 c5 ff ff       	call   80102e4b <kbdintr>
    lapiceoi();
80106857:	e8 a4 c7 ff ff       	call   80103000 <lapiceoi>
    break;
8010685c:	e9 02 01 00 00       	jmp    80106963 <trap+0x252>
  case T_IRQ0 + IRQ_COM1:
    uartintr();
80106861:	e8 51 03 00 00       	call   80106bb7 <uartintr>
    lapiceoi();
80106866:	e8 95 c7 ff ff       	call   80103000 <lapiceoi>
    break;
8010686b:	e9 f3 00 00 00       	jmp    80106963 <trap+0x252>
  case T_IRQ0 + 0xB:
    i8254_intr();
80106870:	e8 77 2b 00 00       	call   801093ec <i8254_intr>
    lapiceoi();
80106875:	e8 86 c7 ff ff       	call   80103000 <lapiceoi>
    break;
8010687a:	e9 e4 00 00 00       	jmp    80106963 <trap+0x252>
  case T_IRQ0 + IRQ_SPURIOUS:
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
8010687f:	8b 45 08             	mov    0x8(%ebp),%eax
80106882:	8b 70 38             	mov    0x38(%eax),%esi
            cpuid(), tf->cs, tf->eip);
80106885:	8b 45 08             	mov    0x8(%ebp),%eax
80106888:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
8010688c:	0f b7 d8             	movzwl %ax,%ebx
8010688f:	e8 eb d5 ff ff       	call   80103e7f <cpuid>
80106894:	56                   	push   %esi
80106895:	53                   	push   %ebx
80106896:	50                   	push   %eax
80106897:	68 e4 ab 10 80       	push   $0x8010abe4
8010689c:	e8 53 9b ff ff       	call   801003f4 <cprintf>
801068a1:	83 c4 10             	add    $0x10,%esp
    lapiceoi();
801068a4:	e8 57 c7 ff ff       	call   80103000 <lapiceoi>
    break;
801068a9:	e9 b5 00 00 00       	jmp    80106963 <trap+0x252>

  //PAGEBREAK: 13
  default:
    if(myproc() == 0 || (tf->cs&3) == 0){
801068ae:	e8 5f d6 ff ff       	call   80103f12 <myproc>
801068b3:	85 c0                	test   %eax,%eax
801068b5:	74 11                	je     801068c8 <trap+0x1b7>
801068b7:	8b 45 08             	mov    0x8(%ebp),%eax
801068ba:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
801068be:	0f b7 c0             	movzwl %ax,%eax
801068c1:	83 e0 03             	and    $0x3,%eax
801068c4:	85 c0                	test   %eax,%eax
801068c6:	75 39                	jne    80106901 <trap+0x1f0>
      // In kernel, it must be our mistake.
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
801068c8:	e8 a5 fc ff ff       	call   80106572 <rcr2>
801068cd:	89 c3                	mov    %eax,%ebx
801068cf:	8b 45 08             	mov    0x8(%ebp),%eax
801068d2:	8b 70 38             	mov    0x38(%eax),%esi
801068d5:	e8 a5 d5 ff ff       	call   80103e7f <cpuid>
801068da:	8b 55 08             	mov    0x8(%ebp),%edx
801068dd:	8b 52 30             	mov    0x30(%edx),%edx
801068e0:	83 ec 0c             	sub    $0xc,%esp
801068e3:	53                   	push   %ebx
801068e4:	56                   	push   %esi
801068e5:	50                   	push   %eax
801068e6:	52                   	push   %edx
801068e7:	68 08 ac 10 80       	push   $0x8010ac08
801068ec:	e8 03 9b ff ff       	call   801003f4 <cprintf>
801068f1:	83 c4 20             	add    $0x20,%esp
              tf->trapno, cpuid(), tf->eip, rcr2());
      panic("trap");
801068f4:	83 ec 0c             	sub    $0xc,%esp
801068f7:	68 3a ac 10 80       	push   $0x8010ac3a
801068fc:	e8 a8 9c ff ff       	call   801005a9 <panic>
    }
    // In user space, assume process misbehaved.
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106901:	e8 6c fc ff ff       	call   80106572 <rcr2>
80106906:	89 c6                	mov    %eax,%esi
80106908:	8b 45 08             	mov    0x8(%ebp),%eax
8010690b:	8b 40 38             	mov    0x38(%eax),%eax
8010690e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80106911:	e8 69 d5 ff ff       	call   80103e7f <cpuid>
80106916:	89 c3                	mov    %eax,%ebx
80106918:	8b 45 08             	mov    0x8(%ebp),%eax
8010691b:	8b 48 34             	mov    0x34(%eax),%ecx
8010691e:	89 4d e0             	mov    %ecx,-0x20(%ebp)
80106921:	8b 45 08             	mov    0x8(%ebp),%eax
80106924:	8b 78 30             	mov    0x30(%eax),%edi
            "eip 0x%x addr 0x%x--kill proc\n",
            myproc()->pid, myproc()->name, tf->trapno,
80106927:	e8 e6 d5 ff ff       	call   80103f12 <myproc>
8010692c:	8d 50 6c             	lea    0x6c(%eax),%edx
8010692f:	89 55 dc             	mov    %edx,-0x24(%ebp)
80106932:	e8 db d5 ff ff       	call   80103f12 <myproc>
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106937:	8b 40 10             	mov    0x10(%eax),%eax
8010693a:	56                   	push   %esi
8010693b:	ff 75 e4             	push   -0x1c(%ebp)
8010693e:	53                   	push   %ebx
8010693f:	ff 75 e0             	push   -0x20(%ebp)
80106942:	57                   	push   %edi
80106943:	ff 75 dc             	push   -0x24(%ebp)
80106946:	50                   	push   %eax
80106947:	68 40 ac 10 80       	push   $0x8010ac40
8010694c:	e8 a3 9a ff ff       	call   801003f4 <cprintf>
80106951:	83 c4 20             	add    $0x20,%esp
            tf->err, cpuid(), tf->eip, rcr2());
    myproc()->killed = 1;
80106954:	e8 b9 d5 ff ff       	call   80103f12 <myproc>
80106959:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
80106960:	eb 01                	jmp    80106963 <trap+0x252>
    break;
80106962:	90                   	nop
  }

  // Force process exit if it has been killed and is in user space.
  // (If it is still executing in the kernel, let it keep running
  // until it gets to the regular system call return.)
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80106963:	e8 aa d5 ff ff       	call   80103f12 <myproc>
80106968:	85 c0                	test   %eax,%eax
8010696a:	74 23                	je     8010698f <trap+0x27e>
8010696c:	e8 a1 d5 ff ff       	call   80103f12 <myproc>
80106971:	8b 40 24             	mov    0x24(%eax),%eax
80106974:	85 c0                	test   %eax,%eax
80106976:	74 17                	je     8010698f <trap+0x27e>
80106978:	8b 45 08             	mov    0x8(%ebp),%eax
8010697b:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010697f:	0f b7 c0             	movzwl %ax,%eax
80106982:	83 e0 03             	and    $0x3,%eax
80106985:	83 f8 03             	cmp    $0x3,%eax
80106988:	75 05                	jne    8010698f <trap+0x27e>
    exit();
8010698a:	e8 18 da ff ff       	call   801043a7 <exit>

  // Force process to give up CPU on clock tick.
  // If interrupts were on while locks held, would need to check nlock.
  if(myproc() && myproc()->state == RUNNING &&
8010698f:	e8 7e d5 ff ff       	call   80103f12 <myproc>
80106994:	85 c0                	test   %eax,%eax
80106996:	74 1d                	je     801069b5 <trap+0x2a4>
80106998:	e8 75 d5 ff ff       	call   80103f12 <myproc>
8010699d:	8b 40 0c             	mov    0xc(%eax),%eax
801069a0:	83 f8 04             	cmp    $0x4,%eax
801069a3:	75 10                	jne    801069b5 <trap+0x2a4>
     tf->trapno == T_IRQ0+IRQ_TIMER)
801069a5:	8b 45 08             	mov    0x8(%ebp),%eax
801069a8:	8b 40 30             	mov    0x30(%eax),%eax
  if(myproc() && myproc()->state == RUNNING &&
801069ab:	83 f8 20             	cmp    $0x20,%eax
801069ae:	75 05                	jne    801069b5 <trap+0x2a4>
    yield();
801069b0:	e8 10 e0 ff ff       	call   801049c5 <yield>

  // Check if the process has been killed since we yielded
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
801069b5:	e8 58 d5 ff ff       	call   80103f12 <myproc>
801069ba:	85 c0                	test   %eax,%eax
801069bc:	74 26                	je     801069e4 <trap+0x2d3>
801069be:	e8 4f d5 ff ff       	call   80103f12 <myproc>
801069c3:	8b 40 24             	mov    0x24(%eax),%eax
801069c6:	85 c0                	test   %eax,%eax
801069c8:	74 1a                	je     801069e4 <trap+0x2d3>
801069ca:	8b 45 08             	mov    0x8(%ebp),%eax
801069cd:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
801069d1:	0f b7 c0             	movzwl %ax,%eax
801069d4:	83 e0 03             	and    $0x3,%eax
801069d7:	83 f8 03             	cmp    $0x3,%eax
801069da:	75 08                	jne    801069e4 <trap+0x2d3>
    exit();
801069dc:	e8 c6 d9 ff ff       	call   801043a7 <exit>
801069e1:	eb 01                	jmp    801069e4 <trap+0x2d3>
    return;
801069e3:	90                   	nop
}
801069e4:	8d 65 f4             	lea    -0xc(%ebp),%esp
801069e7:	5b                   	pop    %ebx
801069e8:	5e                   	pop    %esi
801069e9:	5f                   	pop    %edi
801069ea:	5d                   	pop    %ebp
801069eb:	c3                   	ret

801069ec <inb>:
{
801069ec:	55                   	push   %ebp
801069ed:	89 e5                	mov    %esp,%ebp
801069ef:	83 ec 14             	sub    $0x14,%esp
801069f2:	8b 45 08             	mov    0x8(%ebp),%eax
801069f5:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801069f9:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
801069fd:	89 c2                	mov    %eax,%edx
801069ff:	ec                   	in     (%dx),%al
80106a00:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80106a03:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80106a07:	c9                   	leave
80106a08:	c3                   	ret

80106a09 <outb>:
{
80106a09:	55                   	push   %ebp
80106a0a:	89 e5                	mov    %esp,%ebp
80106a0c:	83 ec 08             	sub    $0x8,%esp
80106a0f:	8b 55 08             	mov    0x8(%ebp),%edx
80106a12:	8b 45 0c             	mov    0xc(%ebp),%eax
80106a15:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
80106a19:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80106a1c:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80106a20:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80106a24:	ee                   	out    %al,(%dx)
}
80106a25:	90                   	nop
80106a26:	c9                   	leave
80106a27:	c3                   	ret

80106a28 <uartinit>:

static int uart;    // is there a uart?

void
uartinit(void)
{
80106a28:	55                   	push   %ebp
80106a29:	89 e5                	mov    %esp,%ebp
80106a2b:	83 ec 18             	sub    $0x18,%esp
  char *p;

  // Turn off the FIFO
  outb(COM1+2, 0);
80106a2e:	6a 00                	push   $0x0
80106a30:	68 fa 03 00 00       	push   $0x3fa
80106a35:	e8 cf ff ff ff       	call   80106a09 <outb>
80106a3a:	83 c4 08             	add    $0x8,%esp

  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
80106a3d:	68 80 00 00 00       	push   $0x80
80106a42:	68 fb 03 00 00       	push   $0x3fb
80106a47:	e8 bd ff ff ff       	call   80106a09 <outb>
80106a4c:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
80106a4f:	6a 0c                	push   $0xc
80106a51:	68 f8 03 00 00       	push   $0x3f8
80106a56:	e8 ae ff ff ff       	call   80106a09 <outb>
80106a5b:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
80106a5e:	6a 00                	push   $0x0
80106a60:	68 f9 03 00 00       	push   $0x3f9
80106a65:	e8 9f ff ff ff       	call   80106a09 <outb>
80106a6a:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
80106a6d:	6a 03                	push   $0x3
80106a6f:	68 fb 03 00 00       	push   $0x3fb
80106a74:	e8 90 ff ff ff       	call   80106a09 <outb>
80106a79:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
80106a7c:	6a 00                	push   $0x0
80106a7e:	68 fc 03 00 00       	push   $0x3fc
80106a83:	e8 81 ff ff ff       	call   80106a09 <outb>
80106a88:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0x01);    // Enable receive interrupts.
80106a8b:	6a 01                	push   $0x1
80106a8d:	68 f9 03 00 00       	push   $0x3f9
80106a92:	e8 72 ff ff ff       	call   80106a09 <outb>
80106a97:	83 c4 08             	add    $0x8,%esp

  // If status is 0xFF, no serial port.
  if(inb(COM1+5) == 0xFF)
80106a9a:	68 fd 03 00 00       	push   $0x3fd
80106a9f:	e8 48 ff ff ff       	call   801069ec <inb>
80106aa4:	83 c4 04             	add    $0x4,%esp
80106aa7:	3c ff                	cmp    $0xff,%al
80106aa9:	74 61                	je     80106b0c <uartinit+0xe4>
    return;
  uart = 1;
80106aab:	c7 05 b8 9c 11 80 01 	movl   $0x1,0x80119cb8
80106ab2:	00 00 00 

  // Acknowledge pre-existing interrupt conditions;
  // enable interrupts.
  inb(COM1+2);
80106ab5:	68 fa 03 00 00       	push   $0x3fa
80106aba:	e8 2d ff ff ff       	call   801069ec <inb>
80106abf:	83 c4 04             	add    $0x4,%esp
  inb(COM1+0);
80106ac2:	68 f8 03 00 00       	push   $0x3f8
80106ac7:	e8 20 ff ff ff       	call   801069ec <inb>
80106acc:	83 c4 04             	add    $0x4,%esp
  ioapicenable(IRQ_COM1, 0);
80106acf:	83 ec 08             	sub    $0x8,%esp
80106ad2:	6a 00                	push   $0x0
80106ad4:	6a 04                	push   $0x4
80106ad6:	e8 3d c0 ff ff       	call   80102b18 <ioapicenable>
80106adb:	83 c4 10             	add    $0x10,%esp

  // Announce that we're here.
  for(p="xv6...\n"; *p; p++)
80106ade:	c7 45 f4 04 ad 10 80 	movl   $0x8010ad04,-0xc(%ebp)
80106ae5:	eb 19                	jmp    80106b00 <uartinit+0xd8>
    uartputc(*p);
80106ae7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106aea:	0f b6 00             	movzbl (%eax),%eax
80106aed:	0f be c0             	movsbl %al,%eax
80106af0:	83 ec 0c             	sub    $0xc,%esp
80106af3:	50                   	push   %eax
80106af4:	e8 16 00 00 00       	call   80106b0f <uartputc>
80106af9:	83 c4 10             	add    $0x10,%esp
  for(p="xv6...\n"; *p; p++)
80106afc:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106b00:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b03:	0f b6 00             	movzbl (%eax),%eax
80106b06:	84 c0                	test   %al,%al
80106b08:	75 dd                	jne    80106ae7 <uartinit+0xbf>
80106b0a:	eb 01                	jmp    80106b0d <uartinit+0xe5>
    return;
80106b0c:	90                   	nop
}
80106b0d:	c9                   	leave
80106b0e:	c3                   	ret

80106b0f <uartputc>:

void
uartputc(int c)
{
80106b0f:	55                   	push   %ebp
80106b10:	89 e5                	mov    %esp,%ebp
80106b12:	83 ec 18             	sub    $0x18,%esp
  int i;

  if(!uart)
80106b15:	a1 b8 9c 11 80       	mov    0x80119cb8,%eax
80106b1a:	85 c0                	test   %eax,%eax
80106b1c:	74 53                	je     80106b71 <uartputc+0x62>
    return;
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80106b1e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80106b25:	eb 11                	jmp    80106b38 <uartputc+0x29>
    microdelay(10);
80106b27:	83 ec 0c             	sub    $0xc,%esp
80106b2a:	6a 0a                	push   $0xa
80106b2c:	e8 ea c4 ff ff       	call   8010301b <microdelay>
80106b31:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80106b34:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106b38:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
80106b3c:	7f 1a                	jg     80106b58 <uartputc+0x49>
80106b3e:	83 ec 0c             	sub    $0xc,%esp
80106b41:	68 fd 03 00 00       	push   $0x3fd
80106b46:	e8 a1 fe ff ff       	call   801069ec <inb>
80106b4b:	83 c4 10             	add    $0x10,%esp
80106b4e:	0f b6 c0             	movzbl %al,%eax
80106b51:	83 e0 20             	and    $0x20,%eax
80106b54:	85 c0                	test   %eax,%eax
80106b56:	74 cf                	je     80106b27 <uartputc+0x18>
  outb(COM1+0, c);
80106b58:	8b 45 08             	mov    0x8(%ebp),%eax
80106b5b:	0f b6 c0             	movzbl %al,%eax
80106b5e:	83 ec 08             	sub    $0x8,%esp
80106b61:	50                   	push   %eax
80106b62:	68 f8 03 00 00       	push   $0x3f8
80106b67:	e8 9d fe ff ff       	call   80106a09 <outb>
80106b6c:	83 c4 10             	add    $0x10,%esp
80106b6f:	eb 01                	jmp    80106b72 <uartputc+0x63>
    return;
80106b71:	90                   	nop
}
80106b72:	c9                   	leave
80106b73:	c3                   	ret

80106b74 <uartgetc>:

static int
uartgetc(void)
{
80106b74:	55                   	push   %ebp
80106b75:	89 e5                	mov    %esp,%ebp
  if(!uart)
80106b77:	a1 b8 9c 11 80       	mov    0x80119cb8,%eax
80106b7c:	85 c0                	test   %eax,%eax
80106b7e:	75 07                	jne    80106b87 <uartgetc+0x13>
    return -1;
80106b80:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106b85:	eb 2e                	jmp    80106bb5 <uartgetc+0x41>
  if(!(inb(COM1+5) & 0x01))
80106b87:	68 fd 03 00 00       	push   $0x3fd
80106b8c:	e8 5b fe ff ff       	call   801069ec <inb>
80106b91:	83 c4 04             	add    $0x4,%esp
80106b94:	0f b6 c0             	movzbl %al,%eax
80106b97:	83 e0 01             	and    $0x1,%eax
80106b9a:	85 c0                	test   %eax,%eax
80106b9c:	75 07                	jne    80106ba5 <uartgetc+0x31>
    return -1;
80106b9e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106ba3:	eb 10                	jmp    80106bb5 <uartgetc+0x41>
  return inb(COM1+0);
80106ba5:	68 f8 03 00 00       	push   $0x3f8
80106baa:	e8 3d fe ff ff       	call   801069ec <inb>
80106baf:	83 c4 04             	add    $0x4,%esp
80106bb2:	0f b6 c0             	movzbl %al,%eax
}
80106bb5:	c9                   	leave
80106bb6:	c3                   	ret

80106bb7 <uartintr>:

void
uartintr(void)
{
80106bb7:	55                   	push   %ebp
80106bb8:	89 e5                	mov    %esp,%ebp
80106bba:	83 ec 08             	sub    $0x8,%esp
  consoleintr(uartgetc);
80106bbd:	83 ec 0c             	sub    $0xc,%esp
80106bc0:	68 74 6b 10 80       	push   $0x80106b74
80106bc5:	e8 0c 9c ff ff       	call   801007d6 <consoleintr>
80106bca:	83 c4 10             	add    $0x10,%esp
}
80106bcd:	90                   	nop
80106bce:	c9                   	leave
80106bcf:	c3                   	ret

80106bd0 <vector0>:
# generated by vectors.pl - do not edit
# handlers
.globl alltraps
.globl vector0
vector0:
  pushl $0
80106bd0:	6a 00                	push   $0x0
  pushl $0
80106bd2:	6a 00                	push   $0x0
  jmp alltraps
80106bd4:	e9 4c f9 ff ff       	jmp    80106525 <alltraps>

80106bd9 <vector1>:
.globl vector1
vector1:
  pushl $0
80106bd9:	6a 00                	push   $0x0
  pushl $1
80106bdb:	6a 01                	push   $0x1
  jmp alltraps
80106bdd:	e9 43 f9 ff ff       	jmp    80106525 <alltraps>

80106be2 <vector2>:
.globl vector2
vector2:
  pushl $0
80106be2:	6a 00                	push   $0x0
  pushl $2
80106be4:	6a 02                	push   $0x2
  jmp alltraps
80106be6:	e9 3a f9 ff ff       	jmp    80106525 <alltraps>

80106beb <vector3>:
.globl vector3
vector3:
  pushl $0
80106beb:	6a 00                	push   $0x0
  pushl $3
80106bed:	6a 03                	push   $0x3
  jmp alltraps
80106bef:	e9 31 f9 ff ff       	jmp    80106525 <alltraps>

80106bf4 <vector4>:
.globl vector4
vector4:
  pushl $0
80106bf4:	6a 00                	push   $0x0
  pushl $4
80106bf6:	6a 04                	push   $0x4
  jmp alltraps
80106bf8:	e9 28 f9 ff ff       	jmp    80106525 <alltraps>

80106bfd <vector5>:
.globl vector5
vector5:
  pushl $0
80106bfd:	6a 00                	push   $0x0
  pushl $5
80106bff:	6a 05                	push   $0x5
  jmp alltraps
80106c01:	e9 1f f9 ff ff       	jmp    80106525 <alltraps>

80106c06 <vector6>:
.globl vector6
vector6:
  pushl $0
80106c06:	6a 00                	push   $0x0
  pushl $6
80106c08:	6a 06                	push   $0x6
  jmp alltraps
80106c0a:	e9 16 f9 ff ff       	jmp    80106525 <alltraps>

80106c0f <vector7>:
.globl vector7
vector7:
  pushl $0
80106c0f:	6a 00                	push   $0x0
  pushl $7
80106c11:	6a 07                	push   $0x7
  jmp alltraps
80106c13:	e9 0d f9 ff ff       	jmp    80106525 <alltraps>

80106c18 <vector8>:
.globl vector8
vector8:
  pushl $8
80106c18:	6a 08                	push   $0x8
  jmp alltraps
80106c1a:	e9 06 f9 ff ff       	jmp    80106525 <alltraps>

80106c1f <vector9>:
.globl vector9
vector9:
  pushl $0
80106c1f:	6a 00                	push   $0x0
  pushl $9
80106c21:	6a 09                	push   $0x9
  jmp alltraps
80106c23:	e9 fd f8 ff ff       	jmp    80106525 <alltraps>

80106c28 <vector10>:
.globl vector10
vector10:
  pushl $10
80106c28:	6a 0a                	push   $0xa
  jmp alltraps
80106c2a:	e9 f6 f8 ff ff       	jmp    80106525 <alltraps>

80106c2f <vector11>:
.globl vector11
vector11:
  pushl $11
80106c2f:	6a 0b                	push   $0xb
  jmp alltraps
80106c31:	e9 ef f8 ff ff       	jmp    80106525 <alltraps>

80106c36 <vector12>:
.globl vector12
vector12:
  pushl $12
80106c36:	6a 0c                	push   $0xc
  jmp alltraps
80106c38:	e9 e8 f8 ff ff       	jmp    80106525 <alltraps>

80106c3d <vector13>:
.globl vector13
vector13:
  pushl $13
80106c3d:	6a 0d                	push   $0xd
  jmp alltraps
80106c3f:	e9 e1 f8 ff ff       	jmp    80106525 <alltraps>

80106c44 <vector14>:
.globl vector14
vector14:
  pushl $14
80106c44:	6a 0e                	push   $0xe
  jmp alltraps
80106c46:	e9 da f8 ff ff       	jmp    80106525 <alltraps>

80106c4b <vector15>:
.globl vector15
vector15:
  pushl $0
80106c4b:	6a 00                	push   $0x0
  pushl $15
80106c4d:	6a 0f                	push   $0xf
  jmp alltraps
80106c4f:	e9 d1 f8 ff ff       	jmp    80106525 <alltraps>

80106c54 <vector16>:
.globl vector16
vector16:
  pushl $0
80106c54:	6a 00                	push   $0x0
  pushl $16
80106c56:	6a 10                	push   $0x10
  jmp alltraps
80106c58:	e9 c8 f8 ff ff       	jmp    80106525 <alltraps>

80106c5d <vector17>:
.globl vector17
vector17:
  pushl $17
80106c5d:	6a 11                	push   $0x11
  jmp alltraps
80106c5f:	e9 c1 f8 ff ff       	jmp    80106525 <alltraps>

80106c64 <vector18>:
.globl vector18
vector18:
  pushl $0
80106c64:	6a 00                	push   $0x0
  pushl $18
80106c66:	6a 12                	push   $0x12
  jmp alltraps
80106c68:	e9 b8 f8 ff ff       	jmp    80106525 <alltraps>

80106c6d <vector19>:
.globl vector19
vector19:
  pushl $0
80106c6d:	6a 00                	push   $0x0
  pushl $19
80106c6f:	6a 13                	push   $0x13
  jmp alltraps
80106c71:	e9 af f8 ff ff       	jmp    80106525 <alltraps>

80106c76 <vector20>:
.globl vector20
vector20:
  pushl $0
80106c76:	6a 00                	push   $0x0
  pushl $20
80106c78:	6a 14                	push   $0x14
  jmp alltraps
80106c7a:	e9 a6 f8 ff ff       	jmp    80106525 <alltraps>

80106c7f <vector21>:
.globl vector21
vector21:
  pushl $0
80106c7f:	6a 00                	push   $0x0
  pushl $21
80106c81:	6a 15                	push   $0x15
  jmp alltraps
80106c83:	e9 9d f8 ff ff       	jmp    80106525 <alltraps>

80106c88 <vector22>:
.globl vector22
vector22:
  pushl $0
80106c88:	6a 00                	push   $0x0
  pushl $22
80106c8a:	6a 16                	push   $0x16
  jmp alltraps
80106c8c:	e9 94 f8 ff ff       	jmp    80106525 <alltraps>

80106c91 <vector23>:
.globl vector23
vector23:
  pushl $0
80106c91:	6a 00                	push   $0x0
  pushl $23
80106c93:	6a 17                	push   $0x17
  jmp alltraps
80106c95:	e9 8b f8 ff ff       	jmp    80106525 <alltraps>

80106c9a <vector24>:
.globl vector24
vector24:
  pushl $0
80106c9a:	6a 00                	push   $0x0
  pushl $24
80106c9c:	6a 18                	push   $0x18
  jmp alltraps
80106c9e:	e9 82 f8 ff ff       	jmp    80106525 <alltraps>

80106ca3 <vector25>:
.globl vector25
vector25:
  pushl $0
80106ca3:	6a 00                	push   $0x0
  pushl $25
80106ca5:	6a 19                	push   $0x19
  jmp alltraps
80106ca7:	e9 79 f8 ff ff       	jmp    80106525 <alltraps>

80106cac <vector26>:
.globl vector26
vector26:
  pushl $0
80106cac:	6a 00                	push   $0x0
  pushl $26
80106cae:	6a 1a                	push   $0x1a
  jmp alltraps
80106cb0:	e9 70 f8 ff ff       	jmp    80106525 <alltraps>

80106cb5 <vector27>:
.globl vector27
vector27:
  pushl $0
80106cb5:	6a 00                	push   $0x0
  pushl $27
80106cb7:	6a 1b                	push   $0x1b
  jmp alltraps
80106cb9:	e9 67 f8 ff ff       	jmp    80106525 <alltraps>

80106cbe <vector28>:
.globl vector28
vector28:
  pushl $0
80106cbe:	6a 00                	push   $0x0
  pushl $28
80106cc0:	6a 1c                	push   $0x1c
  jmp alltraps
80106cc2:	e9 5e f8 ff ff       	jmp    80106525 <alltraps>

80106cc7 <vector29>:
.globl vector29
vector29:
  pushl $0
80106cc7:	6a 00                	push   $0x0
  pushl $29
80106cc9:	6a 1d                	push   $0x1d
  jmp alltraps
80106ccb:	e9 55 f8 ff ff       	jmp    80106525 <alltraps>

80106cd0 <vector30>:
.globl vector30
vector30:
  pushl $0
80106cd0:	6a 00                	push   $0x0
  pushl $30
80106cd2:	6a 1e                	push   $0x1e
  jmp alltraps
80106cd4:	e9 4c f8 ff ff       	jmp    80106525 <alltraps>

80106cd9 <vector31>:
.globl vector31
vector31:
  pushl $0
80106cd9:	6a 00                	push   $0x0
  pushl $31
80106cdb:	6a 1f                	push   $0x1f
  jmp alltraps
80106cdd:	e9 43 f8 ff ff       	jmp    80106525 <alltraps>

80106ce2 <vector32>:
.globl vector32
vector32:
  pushl $0
80106ce2:	6a 00                	push   $0x0
  pushl $32
80106ce4:	6a 20                	push   $0x20
  jmp alltraps
80106ce6:	e9 3a f8 ff ff       	jmp    80106525 <alltraps>

80106ceb <vector33>:
.globl vector33
vector33:
  pushl $0
80106ceb:	6a 00                	push   $0x0
  pushl $33
80106ced:	6a 21                	push   $0x21
  jmp alltraps
80106cef:	e9 31 f8 ff ff       	jmp    80106525 <alltraps>

80106cf4 <vector34>:
.globl vector34
vector34:
  pushl $0
80106cf4:	6a 00                	push   $0x0
  pushl $34
80106cf6:	6a 22                	push   $0x22
  jmp alltraps
80106cf8:	e9 28 f8 ff ff       	jmp    80106525 <alltraps>

80106cfd <vector35>:
.globl vector35
vector35:
  pushl $0
80106cfd:	6a 00                	push   $0x0
  pushl $35
80106cff:	6a 23                	push   $0x23
  jmp alltraps
80106d01:	e9 1f f8 ff ff       	jmp    80106525 <alltraps>

80106d06 <vector36>:
.globl vector36
vector36:
  pushl $0
80106d06:	6a 00                	push   $0x0
  pushl $36
80106d08:	6a 24                	push   $0x24
  jmp alltraps
80106d0a:	e9 16 f8 ff ff       	jmp    80106525 <alltraps>

80106d0f <vector37>:
.globl vector37
vector37:
  pushl $0
80106d0f:	6a 00                	push   $0x0
  pushl $37
80106d11:	6a 25                	push   $0x25
  jmp alltraps
80106d13:	e9 0d f8 ff ff       	jmp    80106525 <alltraps>

80106d18 <vector38>:
.globl vector38
vector38:
  pushl $0
80106d18:	6a 00                	push   $0x0
  pushl $38
80106d1a:	6a 26                	push   $0x26
  jmp alltraps
80106d1c:	e9 04 f8 ff ff       	jmp    80106525 <alltraps>

80106d21 <vector39>:
.globl vector39
vector39:
  pushl $0
80106d21:	6a 00                	push   $0x0
  pushl $39
80106d23:	6a 27                	push   $0x27
  jmp alltraps
80106d25:	e9 fb f7 ff ff       	jmp    80106525 <alltraps>

80106d2a <vector40>:
.globl vector40
vector40:
  pushl $0
80106d2a:	6a 00                	push   $0x0
  pushl $40
80106d2c:	6a 28                	push   $0x28
  jmp alltraps
80106d2e:	e9 f2 f7 ff ff       	jmp    80106525 <alltraps>

80106d33 <vector41>:
.globl vector41
vector41:
  pushl $0
80106d33:	6a 00                	push   $0x0
  pushl $41
80106d35:	6a 29                	push   $0x29
  jmp alltraps
80106d37:	e9 e9 f7 ff ff       	jmp    80106525 <alltraps>

80106d3c <vector42>:
.globl vector42
vector42:
  pushl $0
80106d3c:	6a 00                	push   $0x0
  pushl $42
80106d3e:	6a 2a                	push   $0x2a
  jmp alltraps
80106d40:	e9 e0 f7 ff ff       	jmp    80106525 <alltraps>

80106d45 <vector43>:
.globl vector43
vector43:
  pushl $0
80106d45:	6a 00                	push   $0x0
  pushl $43
80106d47:	6a 2b                	push   $0x2b
  jmp alltraps
80106d49:	e9 d7 f7 ff ff       	jmp    80106525 <alltraps>

80106d4e <vector44>:
.globl vector44
vector44:
  pushl $0
80106d4e:	6a 00                	push   $0x0
  pushl $44
80106d50:	6a 2c                	push   $0x2c
  jmp alltraps
80106d52:	e9 ce f7 ff ff       	jmp    80106525 <alltraps>

80106d57 <vector45>:
.globl vector45
vector45:
  pushl $0
80106d57:	6a 00                	push   $0x0
  pushl $45
80106d59:	6a 2d                	push   $0x2d
  jmp alltraps
80106d5b:	e9 c5 f7 ff ff       	jmp    80106525 <alltraps>

80106d60 <vector46>:
.globl vector46
vector46:
  pushl $0
80106d60:	6a 00                	push   $0x0
  pushl $46
80106d62:	6a 2e                	push   $0x2e
  jmp alltraps
80106d64:	e9 bc f7 ff ff       	jmp    80106525 <alltraps>

80106d69 <vector47>:
.globl vector47
vector47:
  pushl $0
80106d69:	6a 00                	push   $0x0
  pushl $47
80106d6b:	6a 2f                	push   $0x2f
  jmp alltraps
80106d6d:	e9 b3 f7 ff ff       	jmp    80106525 <alltraps>

80106d72 <vector48>:
.globl vector48
vector48:
  pushl $0
80106d72:	6a 00                	push   $0x0
  pushl $48
80106d74:	6a 30                	push   $0x30
  jmp alltraps
80106d76:	e9 aa f7 ff ff       	jmp    80106525 <alltraps>

80106d7b <vector49>:
.globl vector49
vector49:
  pushl $0
80106d7b:	6a 00                	push   $0x0
  pushl $49
80106d7d:	6a 31                	push   $0x31
  jmp alltraps
80106d7f:	e9 a1 f7 ff ff       	jmp    80106525 <alltraps>

80106d84 <vector50>:
.globl vector50
vector50:
  pushl $0
80106d84:	6a 00                	push   $0x0
  pushl $50
80106d86:	6a 32                	push   $0x32
  jmp alltraps
80106d88:	e9 98 f7 ff ff       	jmp    80106525 <alltraps>

80106d8d <vector51>:
.globl vector51
vector51:
  pushl $0
80106d8d:	6a 00                	push   $0x0
  pushl $51
80106d8f:	6a 33                	push   $0x33
  jmp alltraps
80106d91:	e9 8f f7 ff ff       	jmp    80106525 <alltraps>

80106d96 <vector52>:
.globl vector52
vector52:
  pushl $0
80106d96:	6a 00                	push   $0x0
  pushl $52
80106d98:	6a 34                	push   $0x34
  jmp alltraps
80106d9a:	e9 86 f7 ff ff       	jmp    80106525 <alltraps>

80106d9f <vector53>:
.globl vector53
vector53:
  pushl $0
80106d9f:	6a 00                	push   $0x0
  pushl $53
80106da1:	6a 35                	push   $0x35
  jmp alltraps
80106da3:	e9 7d f7 ff ff       	jmp    80106525 <alltraps>

80106da8 <vector54>:
.globl vector54
vector54:
  pushl $0
80106da8:	6a 00                	push   $0x0
  pushl $54
80106daa:	6a 36                	push   $0x36
  jmp alltraps
80106dac:	e9 74 f7 ff ff       	jmp    80106525 <alltraps>

80106db1 <vector55>:
.globl vector55
vector55:
  pushl $0
80106db1:	6a 00                	push   $0x0
  pushl $55
80106db3:	6a 37                	push   $0x37
  jmp alltraps
80106db5:	e9 6b f7 ff ff       	jmp    80106525 <alltraps>

80106dba <vector56>:
.globl vector56
vector56:
  pushl $0
80106dba:	6a 00                	push   $0x0
  pushl $56
80106dbc:	6a 38                	push   $0x38
  jmp alltraps
80106dbe:	e9 62 f7 ff ff       	jmp    80106525 <alltraps>

80106dc3 <vector57>:
.globl vector57
vector57:
  pushl $0
80106dc3:	6a 00                	push   $0x0
  pushl $57
80106dc5:	6a 39                	push   $0x39
  jmp alltraps
80106dc7:	e9 59 f7 ff ff       	jmp    80106525 <alltraps>

80106dcc <vector58>:
.globl vector58
vector58:
  pushl $0
80106dcc:	6a 00                	push   $0x0
  pushl $58
80106dce:	6a 3a                	push   $0x3a
  jmp alltraps
80106dd0:	e9 50 f7 ff ff       	jmp    80106525 <alltraps>

80106dd5 <vector59>:
.globl vector59
vector59:
  pushl $0
80106dd5:	6a 00                	push   $0x0
  pushl $59
80106dd7:	6a 3b                	push   $0x3b
  jmp alltraps
80106dd9:	e9 47 f7 ff ff       	jmp    80106525 <alltraps>

80106dde <vector60>:
.globl vector60
vector60:
  pushl $0
80106dde:	6a 00                	push   $0x0
  pushl $60
80106de0:	6a 3c                	push   $0x3c
  jmp alltraps
80106de2:	e9 3e f7 ff ff       	jmp    80106525 <alltraps>

80106de7 <vector61>:
.globl vector61
vector61:
  pushl $0
80106de7:	6a 00                	push   $0x0
  pushl $61
80106de9:	6a 3d                	push   $0x3d
  jmp alltraps
80106deb:	e9 35 f7 ff ff       	jmp    80106525 <alltraps>

80106df0 <vector62>:
.globl vector62
vector62:
  pushl $0
80106df0:	6a 00                	push   $0x0
  pushl $62
80106df2:	6a 3e                	push   $0x3e
  jmp alltraps
80106df4:	e9 2c f7 ff ff       	jmp    80106525 <alltraps>

80106df9 <vector63>:
.globl vector63
vector63:
  pushl $0
80106df9:	6a 00                	push   $0x0
  pushl $63
80106dfb:	6a 3f                	push   $0x3f
  jmp alltraps
80106dfd:	e9 23 f7 ff ff       	jmp    80106525 <alltraps>

80106e02 <vector64>:
.globl vector64
vector64:
  pushl $0
80106e02:	6a 00                	push   $0x0
  pushl $64
80106e04:	6a 40                	push   $0x40
  jmp alltraps
80106e06:	e9 1a f7 ff ff       	jmp    80106525 <alltraps>

80106e0b <vector65>:
.globl vector65
vector65:
  pushl $0
80106e0b:	6a 00                	push   $0x0
  pushl $65
80106e0d:	6a 41                	push   $0x41
  jmp alltraps
80106e0f:	e9 11 f7 ff ff       	jmp    80106525 <alltraps>

80106e14 <vector66>:
.globl vector66
vector66:
  pushl $0
80106e14:	6a 00                	push   $0x0
  pushl $66
80106e16:	6a 42                	push   $0x42
  jmp alltraps
80106e18:	e9 08 f7 ff ff       	jmp    80106525 <alltraps>

80106e1d <vector67>:
.globl vector67
vector67:
  pushl $0
80106e1d:	6a 00                	push   $0x0
  pushl $67
80106e1f:	6a 43                	push   $0x43
  jmp alltraps
80106e21:	e9 ff f6 ff ff       	jmp    80106525 <alltraps>

80106e26 <vector68>:
.globl vector68
vector68:
  pushl $0
80106e26:	6a 00                	push   $0x0
  pushl $68
80106e28:	6a 44                	push   $0x44
  jmp alltraps
80106e2a:	e9 f6 f6 ff ff       	jmp    80106525 <alltraps>

80106e2f <vector69>:
.globl vector69
vector69:
  pushl $0
80106e2f:	6a 00                	push   $0x0
  pushl $69
80106e31:	6a 45                	push   $0x45
  jmp alltraps
80106e33:	e9 ed f6 ff ff       	jmp    80106525 <alltraps>

80106e38 <vector70>:
.globl vector70
vector70:
  pushl $0
80106e38:	6a 00                	push   $0x0
  pushl $70
80106e3a:	6a 46                	push   $0x46
  jmp alltraps
80106e3c:	e9 e4 f6 ff ff       	jmp    80106525 <alltraps>

80106e41 <vector71>:
.globl vector71
vector71:
  pushl $0
80106e41:	6a 00                	push   $0x0
  pushl $71
80106e43:	6a 47                	push   $0x47
  jmp alltraps
80106e45:	e9 db f6 ff ff       	jmp    80106525 <alltraps>

80106e4a <vector72>:
.globl vector72
vector72:
  pushl $0
80106e4a:	6a 00                	push   $0x0
  pushl $72
80106e4c:	6a 48                	push   $0x48
  jmp alltraps
80106e4e:	e9 d2 f6 ff ff       	jmp    80106525 <alltraps>

80106e53 <vector73>:
.globl vector73
vector73:
  pushl $0
80106e53:	6a 00                	push   $0x0
  pushl $73
80106e55:	6a 49                	push   $0x49
  jmp alltraps
80106e57:	e9 c9 f6 ff ff       	jmp    80106525 <alltraps>

80106e5c <vector74>:
.globl vector74
vector74:
  pushl $0
80106e5c:	6a 00                	push   $0x0
  pushl $74
80106e5e:	6a 4a                	push   $0x4a
  jmp alltraps
80106e60:	e9 c0 f6 ff ff       	jmp    80106525 <alltraps>

80106e65 <vector75>:
.globl vector75
vector75:
  pushl $0
80106e65:	6a 00                	push   $0x0
  pushl $75
80106e67:	6a 4b                	push   $0x4b
  jmp alltraps
80106e69:	e9 b7 f6 ff ff       	jmp    80106525 <alltraps>

80106e6e <vector76>:
.globl vector76
vector76:
  pushl $0
80106e6e:	6a 00                	push   $0x0
  pushl $76
80106e70:	6a 4c                	push   $0x4c
  jmp alltraps
80106e72:	e9 ae f6 ff ff       	jmp    80106525 <alltraps>

80106e77 <vector77>:
.globl vector77
vector77:
  pushl $0
80106e77:	6a 00                	push   $0x0
  pushl $77
80106e79:	6a 4d                	push   $0x4d
  jmp alltraps
80106e7b:	e9 a5 f6 ff ff       	jmp    80106525 <alltraps>

80106e80 <vector78>:
.globl vector78
vector78:
  pushl $0
80106e80:	6a 00                	push   $0x0
  pushl $78
80106e82:	6a 4e                	push   $0x4e
  jmp alltraps
80106e84:	e9 9c f6 ff ff       	jmp    80106525 <alltraps>

80106e89 <vector79>:
.globl vector79
vector79:
  pushl $0
80106e89:	6a 00                	push   $0x0
  pushl $79
80106e8b:	6a 4f                	push   $0x4f
  jmp alltraps
80106e8d:	e9 93 f6 ff ff       	jmp    80106525 <alltraps>

80106e92 <vector80>:
.globl vector80
vector80:
  pushl $0
80106e92:	6a 00                	push   $0x0
  pushl $80
80106e94:	6a 50                	push   $0x50
  jmp alltraps
80106e96:	e9 8a f6 ff ff       	jmp    80106525 <alltraps>

80106e9b <vector81>:
.globl vector81
vector81:
  pushl $0
80106e9b:	6a 00                	push   $0x0
  pushl $81
80106e9d:	6a 51                	push   $0x51
  jmp alltraps
80106e9f:	e9 81 f6 ff ff       	jmp    80106525 <alltraps>

80106ea4 <vector82>:
.globl vector82
vector82:
  pushl $0
80106ea4:	6a 00                	push   $0x0
  pushl $82
80106ea6:	6a 52                	push   $0x52
  jmp alltraps
80106ea8:	e9 78 f6 ff ff       	jmp    80106525 <alltraps>

80106ead <vector83>:
.globl vector83
vector83:
  pushl $0
80106ead:	6a 00                	push   $0x0
  pushl $83
80106eaf:	6a 53                	push   $0x53
  jmp alltraps
80106eb1:	e9 6f f6 ff ff       	jmp    80106525 <alltraps>

80106eb6 <vector84>:
.globl vector84
vector84:
  pushl $0
80106eb6:	6a 00                	push   $0x0
  pushl $84
80106eb8:	6a 54                	push   $0x54
  jmp alltraps
80106eba:	e9 66 f6 ff ff       	jmp    80106525 <alltraps>

80106ebf <vector85>:
.globl vector85
vector85:
  pushl $0
80106ebf:	6a 00                	push   $0x0
  pushl $85
80106ec1:	6a 55                	push   $0x55
  jmp alltraps
80106ec3:	e9 5d f6 ff ff       	jmp    80106525 <alltraps>

80106ec8 <vector86>:
.globl vector86
vector86:
  pushl $0
80106ec8:	6a 00                	push   $0x0
  pushl $86
80106eca:	6a 56                	push   $0x56
  jmp alltraps
80106ecc:	e9 54 f6 ff ff       	jmp    80106525 <alltraps>

80106ed1 <vector87>:
.globl vector87
vector87:
  pushl $0
80106ed1:	6a 00                	push   $0x0
  pushl $87
80106ed3:	6a 57                	push   $0x57
  jmp alltraps
80106ed5:	e9 4b f6 ff ff       	jmp    80106525 <alltraps>

80106eda <vector88>:
.globl vector88
vector88:
  pushl $0
80106eda:	6a 00                	push   $0x0
  pushl $88
80106edc:	6a 58                	push   $0x58
  jmp alltraps
80106ede:	e9 42 f6 ff ff       	jmp    80106525 <alltraps>

80106ee3 <vector89>:
.globl vector89
vector89:
  pushl $0
80106ee3:	6a 00                	push   $0x0
  pushl $89
80106ee5:	6a 59                	push   $0x59
  jmp alltraps
80106ee7:	e9 39 f6 ff ff       	jmp    80106525 <alltraps>

80106eec <vector90>:
.globl vector90
vector90:
  pushl $0
80106eec:	6a 00                	push   $0x0
  pushl $90
80106eee:	6a 5a                	push   $0x5a
  jmp alltraps
80106ef0:	e9 30 f6 ff ff       	jmp    80106525 <alltraps>

80106ef5 <vector91>:
.globl vector91
vector91:
  pushl $0
80106ef5:	6a 00                	push   $0x0
  pushl $91
80106ef7:	6a 5b                	push   $0x5b
  jmp alltraps
80106ef9:	e9 27 f6 ff ff       	jmp    80106525 <alltraps>

80106efe <vector92>:
.globl vector92
vector92:
  pushl $0
80106efe:	6a 00                	push   $0x0
  pushl $92
80106f00:	6a 5c                	push   $0x5c
  jmp alltraps
80106f02:	e9 1e f6 ff ff       	jmp    80106525 <alltraps>

80106f07 <vector93>:
.globl vector93
vector93:
  pushl $0
80106f07:	6a 00                	push   $0x0
  pushl $93
80106f09:	6a 5d                	push   $0x5d
  jmp alltraps
80106f0b:	e9 15 f6 ff ff       	jmp    80106525 <alltraps>

80106f10 <vector94>:
.globl vector94
vector94:
  pushl $0
80106f10:	6a 00                	push   $0x0
  pushl $94
80106f12:	6a 5e                	push   $0x5e
  jmp alltraps
80106f14:	e9 0c f6 ff ff       	jmp    80106525 <alltraps>

80106f19 <vector95>:
.globl vector95
vector95:
  pushl $0
80106f19:	6a 00                	push   $0x0
  pushl $95
80106f1b:	6a 5f                	push   $0x5f
  jmp alltraps
80106f1d:	e9 03 f6 ff ff       	jmp    80106525 <alltraps>

80106f22 <vector96>:
.globl vector96
vector96:
  pushl $0
80106f22:	6a 00                	push   $0x0
  pushl $96
80106f24:	6a 60                	push   $0x60
  jmp alltraps
80106f26:	e9 fa f5 ff ff       	jmp    80106525 <alltraps>

80106f2b <vector97>:
.globl vector97
vector97:
  pushl $0
80106f2b:	6a 00                	push   $0x0
  pushl $97
80106f2d:	6a 61                	push   $0x61
  jmp alltraps
80106f2f:	e9 f1 f5 ff ff       	jmp    80106525 <alltraps>

80106f34 <vector98>:
.globl vector98
vector98:
  pushl $0
80106f34:	6a 00                	push   $0x0
  pushl $98
80106f36:	6a 62                	push   $0x62
  jmp alltraps
80106f38:	e9 e8 f5 ff ff       	jmp    80106525 <alltraps>

80106f3d <vector99>:
.globl vector99
vector99:
  pushl $0
80106f3d:	6a 00                	push   $0x0
  pushl $99
80106f3f:	6a 63                	push   $0x63
  jmp alltraps
80106f41:	e9 df f5 ff ff       	jmp    80106525 <alltraps>

80106f46 <vector100>:
.globl vector100
vector100:
  pushl $0
80106f46:	6a 00                	push   $0x0
  pushl $100
80106f48:	6a 64                	push   $0x64
  jmp alltraps
80106f4a:	e9 d6 f5 ff ff       	jmp    80106525 <alltraps>

80106f4f <vector101>:
.globl vector101
vector101:
  pushl $0
80106f4f:	6a 00                	push   $0x0
  pushl $101
80106f51:	6a 65                	push   $0x65
  jmp alltraps
80106f53:	e9 cd f5 ff ff       	jmp    80106525 <alltraps>

80106f58 <vector102>:
.globl vector102
vector102:
  pushl $0
80106f58:	6a 00                	push   $0x0
  pushl $102
80106f5a:	6a 66                	push   $0x66
  jmp alltraps
80106f5c:	e9 c4 f5 ff ff       	jmp    80106525 <alltraps>

80106f61 <vector103>:
.globl vector103
vector103:
  pushl $0
80106f61:	6a 00                	push   $0x0
  pushl $103
80106f63:	6a 67                	push   $0x67
  jmp alltraps
80106f65:	e9 bb f5 ff ff       	jmp    80106525 <alltraps>

80106f6a <vector104>:
.globl vector104
vector104:
  pushl $0
80106f6a:	6a 00                	push   $0x0
  pushl $104
80106f6c:	6a 68                	push   $0x68
  jmp alltraps
80106f6e:	e9 b2 f5 ff ff       	jmp    80106525 <alltraps>

80106f73 <vector105>:
.globl vector105
vector105:
  pushl $0
80106f73:	6a 00                	push   $0x0
  pushl $105
80106f75:	6a 69                	push   $0x69
  jmp alltraps
80106f77:	e9 a9 f5 ff ff       	jmp    80106525 <alltraps>

80106f7c <vector106>:
.globl vector106
vector106:
  pushl $0
80106f7c:	6a 00                	push   $0x0
  pushl $106
80106f7e:	6a 6a                	push   $0x6a
  jmp alltraps
80106f80:	e9 a0 f5 ff ff       	jmp    80106525 <alltraps>

80106f85 <vector107>:
.globl vector107
vector107:
  pushl $0
80106f85:	6a 00                	push   $0x0
  pushl $107
80106f87:	6a 6b                	push   $0x6b
  jmp alltraps
80106f89:	e9 97 f5 ff ff       	jmp    80106525 <alltraps>

80106f8e <vector108>:
.globl vector108
vector108:
  pushl $0
80106f8e:	6a 00                	push   $0x0
  pushl $108
80106f90:	6a 6c                	push   $0x6c
  jmp alltraps
80106f92:	e9 8e f5 ff ff       	jmp    80106525 <alltraps>

80106f97 <vector109>:
.globl vector109
vector109:
  pushl $0
80106f97:	6a 00                	push   $0x0
  pushl $109
80106f99:	6a 6d                	push   $0x6d
  jmp alltraps
80106f9b:	e9 85 f5 ff ff       	jmp    80106525 <alltraps>

80106fa0 <vector110>:
.globl vector110
vector110:
  pushl $0
80106fa0:	6a 00                	push   $0x0
  pushl $110
80106fa2:	6a 6e                	push   $0x6e
  jmp alltraps
80106fa4:	e9 7c f5 ff ff       	jmp    80106525 <alltraps>

80106fa9 <vector111>:
.globl vector111
vector111:
  pushl $0
80106fa9:	6a 00                	push   $0x0
  pushl $111
80106fab:	6a 6f                	push   $0x6f
  jmp alltraps
80106fad:	e9 73 f5 ff ff       	jmp    80106525 <alltraps>

80106fb2 <vector112>:
.globl vector112
vector112:
  pushl $0
80106fb2:	6a 00                	push   $0x0
  pushl $112
80106fb4:	6a 70                	push   $0x70
  jmp alltraps
80106fb6:	e9 6a f5 ff ff       	jmp    80106525 <alltraps>

80106fbb <vector113>:
.globl vector113
vector113:
  pushl $0
80106fbb:	6a 00                	push   $0x0
  pushl $113
80106fbd:	6a 71                	push   $0x71
  jmp alltraps
80106fbf:	e9 61 f5 ff ff       	jmp    80106525 <alltraps>

80106fc4 <vector114>:
.globl vector114
vector114:
  pushl $0
80106fc4:	6a 00                	push   $0x0
  pushl $114
80106fc6:	6a 72                	push   $0x72
  jmp alltraps
80106fc8:	e9 58 f5 ff ff       	jmp    80106525 <alltraps>

80106fcd <vector115>:
.globl vector115
vector115:
  pushl $0
80106fcd:	6a 00                	push   $0x0
  pushl $115
80106fcf:	6a 73                	push   $0x73
  jmp alltraps
80106fd1:	e9 4f f5 ff ff       	jmp    80106525 <alltraps>

80106fd6 <vector116>:
.globl vector116
vector116:
  pushl $0
80106fd6:	6a 00                	push   $0x0
  pushl $116
80106fd8:	6a 74                	push   $0x74
  jmp alltraps
80106fda:	e9 46 f5 ff ff       	jmp    80106525 <alltraps>

80106fdf <vector117>:
.globl vector117
vector117:
  pushl $0
80106fdf:	6a 00                	push   $0x0
  pushl $117
80106fe1:	6a 75                	push   $0x75
  jmp alltraps
80106fe3:	e9 3d f5 ff ff       	jmp    80106525 <alltraps>

80106fe8 <vector118>:
.globl vector118
vector118:
  pushl $0
80106fe8:	6a 00                	push   $0x0
  pushl $118
80106fea:	6a 76                	push   $0x76
  jmp alltraps
80106fec:	e9 34 f5 ff ff       	jmp    80106525 <alltraps>

80106ff1 <vector119>:
.globl vector119
vector119:
  pushl $0
80106ff1:	6a 00                	push   $0x0
  pushl $119
80106ff3:	6a 77                	push   $0x77
  jmp alltraps
80106ff5:	e9 2b f5 ff ff       	jmp    80106525 <alltraps>

80106ffa <vector120>:
.globl vector120
vector120:
  pushl $0
80106ffa:	6a 00                	push   $0x0
  pushl $120
80106ffc:	6a 78                	push   $0x78
  jmp alltraps
80106ffe:	e9 22 f5 ff ff       	jmp    80106525 <alltraps>

80107003 <vector121>:
.globl vector121
vector121:
  pushl $0
80107003:	6a 00                	push   $0x0
  pushl $121
80107005:	6a 79                	push   $0x79
  jmp alltraps
80107007:	e9 19 f5 ff ff       	jmp    80106525 <alltraps>

8010700c <vector122>:
.globl vector122
vector122:
  pushl $0
8010700c:	6a 00                	push   $0x0
  pushl $122
8010700e:	6a 7a                	push   $0x7a
  jmp alltraps
80107010:	e9 10 f5 ff ff       	jmp    80106525 <alltraps>

80107015 <vector123>:
.globl vector123
vector123:
  pushl $0
80107015:	6a 00                	push   $0x0
  pushl $123
80107017:	6a 7b                	push   $0x7b
  jmp alltraps
80107019:	e9 07 f5 ff ff       	jmp    80106525 <alltraps>

8010701e <vector124>:
.globl vector124
vector124:
  pushl $0
8010701e:	6a 00                	push   $0x0
  pushl $124
80107020:	6a 7c                	push   $0x7c
  jmp alltraps
80107022:	e9 fe f4 ff ff       	jmp    80106525 <alltraps>

80107027 <vector125>:
.globl vector125
vector125:
  pushl $0
80107027:	6a 00                	push   $0x0
  pushl $125
80107029:	6a 7d                	push   $0x7d
  jmp alltraps
8010702b:	e9 f5 f4 ff ff       	jmp    80106525 <alltraps>

80107030 <vector126>:
.globl vector126
vector126:
  pushl $0
80107030:	6a 00                	push   $0x0
  pushl $126
80107032:	6a 7e                	push   $0x7e
  jmp alltraps
80107034:	e9 ec f4 ff ff       	jmp    80106525 <alltraps>

80107039 <vector127>:
.globl vector127
vector127:
  pushl $0
80107039:	6a 00                	push   $0x0
  pushl $127
8010703b:	6a 7f                	push   $0x7f
  jmp alltraps
8010703d:	e9 e3 f4 ff ff       	jmp    80106525 <alltraps>

80107042 <vector128>:
.globl vector128
vector128:
  pushl $0
80107042:	6a 00                	push   $0x0
  pushl $128
80107044:	68 80 00 00 00       	push   $0x80
  jmp alltraps
80107049:	e9 d7 f4 ff ff       	jmp    80106525 <alltraps>

8010704e <vector129>:
.globl vector129
vector129:
  pushl $0
8010704e:	6a 00                	push   $0x0
  pushl $129
80107050:	68 81 00 00 00       	push   $0x81
  jmp alltraps
80107055:	e9 cb f4 ff ff       	jmp    80106525 <alltraps>

8010705a <vector130>:
.globl vector130
vector130:
  pushl $0
8010705a:	6a 00                	push   $0x0
  pushl $130
8010705c:	68 82 00 00 00       	push   $0x82
  jmp alltraps
80107061:	e9 bf f4 ff ff       	jmp    80106525 <alltraps>

80107066 <vector131>:
.globl vector131
vector131:
  pushl $0
80107066:	6a 00                	push   $0x0
  pushl $131
80107068:	68 83 00 00 00       	push   $0x83
  jmp alltraps
8010706d:	e9 b3 f4 ff ff       	jmp    80106525 <alltraps>

80107072 <vector132>:
.globl vector132
vector132:
  pushl $0
80107072:	6a 00                	push   $0x0
  pushl $132
80107074:	68 84 00 00 00       	push   $0x84
  jmp alltraps
80107079:	e9 a7 f4 ff ff       	jmp    80106525 <alltraps>

8010707e <vector133>:
.globl vector133
vector133:
  pushl $0
8010707e:	6a 00                	push   $0x0
  pushl $133
80107080:	68 85 00 00 00       	push   $0x85
  jmp alltraps
80107085:	e9 9b f4 ff ff       	jmp    80106525 <alltraps>

8010708a <vector134>:
.globl vector134
vector134:
  pushl $0
8010708a:	6a 00                	push   $0x0
  pushl $134
8010708c:	68 86 00 00 00       	push   $0x86
  jmp alltraps
80107091:	e9 8f f4 ff ff       	jmp    80106525 <alltraps>

80107096 <vector135>:
.globl vector135
vector135:
  pushl $0
80107096:	6a 00                	push   $0x0
  pushl $135
80107098:	68 87 00 00 00       	push   $0x87
  jmp alltraps
8010709d:	e9 83 f4 ff ff       	jmp    80106525 <alltraps>

801070a2 <vector136>:
.globl vector136
vector136:
  pushl $0
801070a2:	6a 00                	push   $0x0
  pushl $136
801070a4:	68 88 00 00 00       	push   $0x88
  jmp alltraps
801070a9:	e9 77 f4 ff ff       	jmp    80106525 <alltraps>

801070ae <vector137>:
.globl vector137
vector137:
  pushl $0
801070ae:	6a 00                	push   $0x0
  pushl $137
801070b0:	68 89 00 00 00       	push   $0x89
  jmp alltraps
801070b5:	e9 6b f4 ff ff       	jmp    80106525 <alltraps>

801070ba <vector138>:
.globl vector138
vector138:
  pushl $0
801070ba:	6a 00                	push   $0x0
  pushl $138
801070bc:	68 8a 00 00 00       	push   $0x8a
  jmp alltraps
801070c1:	e9 5f f4 ff ff       	jmp    80106525 <alltraps>

801070c6 <vector139>:
.globl vector139
vector139:
  pushl $0
801070c6:	6a 00                	push   $0x0
  pushl $139
801070c8:	68 8b 00 00 00       	push   $0x8b
  jmp alltraps
801070cd:	e9 53 f4 ff ff       	jmp    80106525 <alltraps>

801070d2 <vector140>:
.globl vector140
vector140:
  pushl $0
801070d2:	6a 00                	push   $0x0
  pushl $140
801070d4:	68 8c 00 00 00       	push   $0x8c
  jmp alltraps
801070d9:	e9 47 f4 ff ff       	jmp    80106525 <alltraps>

801070de <vector141>:
.globl vector141
vector141:
  pushl $0
801070de:	6a 00                	push   $0x0
  pushl $141
801070e0:	68 8d 00 00 00       	push   $0x8d
  jmp alltraps
801070e5:	e9 3b f4 ff ff       	jmp    80106525 <alltraps>

801070ea <vector142>:
.globl vector142
vector142:
  pushl $0
801070ea:	6a 00                	push   $0x0
  pushl $142
801070ec:	68 8e 00 00 00       	push   $0x8e
  jmp alltraps
801070f1:	e9 2f f4 ff ff       	jmp    80106525 <alltraps>

801070f6 <vector143>:
.globl vector143
vector143:
  pushl $0
801070f6:	6a 00                	push   $0x0
  pushl $143
801070f8:	68 8f 00 00 00       	push   $0x8f
  jmp alltraps
801070fd:	e9 23 f4 ff ff       	jmp    80106525 <alltraps>

80107102 <vector144>:
.globl vector144
vector144:
  pushl $0
80107102:	6a 00                	push   $0x0
  pushl $144
80107104:	68 90 00 00 00       	push   $0x90
  jmp alltraps
80107109:	e9 17 f4 ff ff       	jmp    80106525 <alltraps>

8010710e <vector145>:
.globl vector145
vector145:
  pushl $0
8010710e:	6a 00                	push   $0x0
  pushl $145
80107110:	68 91 00 00 00       	push   $0x91
  jmp alltraps
80107115:	e9 0b f4 ff ff       	jmp    80106525 <alltraps>

8010711a <vector146>:
.globl vector146
vector146:
  pushl $0
8010711a:	6a 00                	push   $0x0
  pushl $146
8010711c:	68 92 00 00 00       	push   $0x92
  jmp alltraps
80107121:	e9 ff f3 ff ff       	jmp    80106525 <alltraps>

80107126 <vector147>:
.globl vector147
vector147:
  pushl $0
80107126:	6a 00                	push   $0x0
  pushl $147
80107128:	68 93 00 00 00       	push   $0x93
  jmp alltraps
8010712d:	e9 f3 f3 ff ff       	jmp    80106525 <alltraps>

80107132 <vector148>:
.globl vector148
vector148:
  pushl $0
80107132:	6a 00                	push   $0x0
  pushl $148
80107134:	68 94 00 00 00       	push   $0x94
  jmp alltraps
80107139:	e9 e7 f3 ff ff       	jmp    80106525 <alltraps>

8010713e <vector149>:
.globl vector149
vector149:
  pushl $0
8010713e:	6a 00                	push   $0x0
  pushl $149
80107140:	68 95 00 00 00       	push   $0x95
  jmp alltraps
80107145:	e9 db f3 ff ff       	jmp    80106525 <alltraps>

8010714a <vector150>:
.globl vector150
vector150:
  pushl $0
8010714a:	6a 00                	push   $0x0
  pushl $150
8010714c:	68 96 00 00 00       	push   $0x96
  jmp alltraps
80107151:	e9 cf f3 ff ff       	jmp    80106525 <alltraps>

80107156 <vector151>:
.globl vector151
vector151:
  pushl $0
80107156:	6a 00                	push   $0x0
  pushl $151
80107158:	68 97 00 00 00       	push   $0x97
  jmp alltraps
8010715d:	e9 c3 f3 ff ff       	jmp    80106525 <alltraps>

80107162 <vector152>:
.globl vector152
vector152:
  pushl $0
80107162:	6a 00                	push   $0x0
  pushl $152
80107164:	68 98 00 00 00       	push   $0x98
  jmp alltraps
80107169:	e9 b7 f3 ff ff       	jmp    80106525 <alltraps>

8010716e <vector153>:
.globl vector153
vector153:
  pushl $0
8010716e:	6a 00                	push   $0x0
  pushl $153
80107170:	68 99 00 00 00       	push   $0x99
  jmp alltraps
80107175:	e9 ab f3 ff ff       	jmp    80106525 <alltraps>

8010717a <vector154>:
.globl vector154
vector154:
  pushl $0
8010717a:	6a 00                	push   $0x0
  pushl $154
8010717c:	68 9a 00 00 00       	push   $0x9a
  jmp alltraps
80107181:	e9 9f f3 ff ff       	jmp    80106525 <alltraps>

80107186 <vector155>:
.globl vector155
vector155:
  pushl $0
80107186:	6a 00                	push   $0x0
  pushl $155
80107188:	68 9b 00 00 00       	push   $0x9b
  jmp alltraps
8010718d:	e9 93 f3 ff ff       	jmp    80106525 <alltraps>

80107192 <vector156>:
.globl vector156
vector156:
  pushl $0
80107192:	6a 00                	push   $0x0
  pushl $156
80107194:	68 9c 00 00 00       	push   $0x9c
  jmp alltraps
80107199:	e9 87 f3 ff ff       	jmp    80106525 <alltraps>

8010719e <vector157>:
.globl vector157
vector157:
  pushl $0
8010719e:	6a 00                	push   $0x0
  pushl $157
801071a0:	68 9d 00 00 00       	push   $0x9d
  jmp alltraps
801071a5:	e9 7b f3 ff ff       	jmp    80106525 <alltraps>

801071aa <vector158>:
.globl vector158
vector158:
  pushl $0
801071aa:	6a 00                	push   $0x0
  pushl $158
801071ac:	68 9e 00 00 00       	push   $0x9e
  jmp alltraps
801071b1:	e9 6f f3 ff ff       	jmp    80106525 <alltraps>

801071b6 <vector159>:
.globl vector159
vector159:
  pushl $0
801071b6:	6a 00                	push   $0x0
  pushl $159
801071b8:	68 9f 00 00 00       	push   $0x9f
  jmp alltraps
801071bd:	e9 63 f3 ff ff       	jmp    80106525 <alltraps>

801071c2 <vector160>:
.globl vector160
vector160:
  pushl $0
801071c2:	6a 00                	push   $0x0
  pushl $160
801071c4:	68 a0 00 00 00       	push   $0xa0
  jmp alltraps
801071c9:	e9 57 f3 ff ff       	jmp    80106525 <alltraps>

801071ce <vector161>:
.globl vector161
vector161:
  pushl $0
801071ce:	6a 00                	push   $0x0
  pushl $161
801071d0:	68 a1 00 00 00       	push   $0xa1
  jmp alltraps
801071d5:	e9 4b f3 ff ff       	jmp    80106525 <alltraps>

801071da <vector162>:
.globl vector162
vector162:
  pushl $0
801071da:	6a 00                	push   $0x0
  pushl $162
801071dc:	68 a2 00 00 00       	push   $0xa2
  jmp alltraps
801071e1:	e9 3f f3 ff ff       	jmp    80106525 <alltraps>

801071e6 <vector163>:
.globl vector163
vector163:
  pushl $0
801071e6:	6a 00                	push   $0x0
  pushl $163
801071e8:	68 a3 00 00 00       	push   $0xa3
  jmp alltraps
801071ed:	e9 33 f3 ff ff       	jmp    80106525 <alltraps>

801071f2 <vector164>:
.globl vector164
vector164:
  pushl $0
801071f2:	6a 00                	push   $0x0
  pushl $164
801071f4:	68 a4 00 00 00       	push   $0xa4
  jmp alltraps
801071f9:	e9 27 f3 ff ff       	jmp    80106525 <alltraps>

801071fe <vector165>:
.globl vector165
vector165:
  pushl $0
801071fe:	6a 00                	push   $0x0
  pushl $165
80107200:	68 a5 00 00 00       	push   $0xa5
  jmp alltraps
80107205:	e9 1b f3 ff ff       	jmp    80106525 <alltraps>

8010720a <vector166>:
.globl vector166
vector166:
  pushl $0
8010720a:	6a 00                	push   $0x0
  pushl $166
8010720c:	68 a6 00 00 00       	push   $0xa6
  jmp alltraps
80107211:	e9 0f f3 ff ff       	jmp    80106525 <alltraps>

80107216 <vector167>:
.globl vector167
vector167:
  pushl $0
80107216:	6a 00                	push   $0x0
  pushl $167
80107218:	68 a7 00 00 00       	push   $0xa7
  jmp alltraps
8010721d:	e9 03 f3 ff ff       	jmp    80106525 <alltraps>

80107222 <vector168>:
.globl vector168
vector168:
  pushl $0
80107222:	6a 00                	push   $0x0
  pushl $168
80107224:	68 a8 00 00 00       	push   $0xa8
  jmp alltraps
80107229:	e9 f7 f2 ff ff       	jmp    80106525 <alltraps>

8010722e <vector169>:
.globl vector169
vector169:
  pushl $0
8010722e:	6a 00                	push   $0x0
  pushl $169
80107230:	68 a9 00 00 00       	push   $0xa9
  jmp alltraps
80107235:	e9 eb f2 ff ff       	jmp    80106525 <alltraps>

8010723a <vector170>:
.globl vector170
vector170:
  pushl $0
8010723a:	6a 00                	push   $0x0
  pushl $170
8010723c:	68 aa 00 00 00       	push   $0xaa
  jmp alltraps
80107241:	e9 df f2 ff ff       	jmp    80106525 <alltraps>

80107246 <vector171>:
.globl vector171
vector171:
  pushl $0
80107246:	6a 00                	push   $0x0
  pushl $171
80107248:	68 ab 00 00 00       	push   $0xab
  jmp alltraps
8010724d:	e9 d3 f2 ff ff       	jmp    80106525 <alltraps>

80107252 <vector172>:
.globl vector172
vector172:
  pushl $0
80107252:	6a 00                	push   $0x0
  pushl $172
80107254:	68 ac 00 00 00       	push   $0xac
  jmp alltraps
80107259:	e9 c7 f2 ff ff       	jmp    80106525 <alltraps>

8010725e <vector173>:
.globl vector173
vector173:
  pushl $0
8010725e:	6a 00                	push   $0x0
  pushl $173
80107260:	68 ad 00 00 00       	push   $0xad
  jmp alltraps
80107265:	e9 bb f2 ff ff       	jmp    80106525 <alltraps>

8010726a <vector174>:
.globl vector174
vector174:
  pushl $0
8010726a:	6a 00                	push   $0x0
  pushl $174
8010726c:	68 ae 00 00 00       	push   $0xae
  jmp alltraps
80107271:	e9 af f2 ff ff       	jmp    80106525 <alltraps>

80107276 <vector175>:
.globl vector175
vector175:
  pushl $0
80107276:	6a 00                	push   $0x0
  pushl $175
80107278:	68 af 00 00 00       	push   $0xaf
  jmp alltraps
8010727d:	e9 a3 f2 ff ff       	jmp    80106525 <alltraps>

80107282 <vector176>:
.globl vector176
vector176:
  pushl $0
80107282:	6a 00                	push   $0x0
  pushl $176
80107284:	68 b0 00 00 00       	push   $0xb0
  jmp alltraps
80107289:	e9 97 f2 ff ff       	jmp    80106525 <alltraps>

8010728e <vector177>:
.globl vector177
vector177:
  pushl $0
8010728e:	6a 00                	push   $0x0
  pushl $177
80107290:	68 b1 00 00 00       	push   $0xb1
  jmp alltraps
80107295:	e9 8b f2 ff ff       	jmp    80106525 <alltraps>

8010729a <vector178>:
.globl vector178
vector178:
  pushl $0
8010729a:	6a 00                	push   $0x0
  pushl $178
8010729c:	68 b2 00 00 00       	push   $0xb2
  jmp alltraps
801072a1:	e9 7f f2 ff ff       	jmp    80106525 <alltraps>

801072a6 <vector179>:
.globl vector179
vector179:
  pushl $0
801072a6:	6a 00                	push   $0x0
  pushl $179
801072a8:	68 b3 00 00 00       	push   $0xb3
  jmp alltraps
801072ad:	e9 73 f2 ff ff       	jmp    80106525 <alltraps>

801072b2 <vector180>:
.globl vector180
vector180:
  pushl $0
801072b2:	6a 00                	push   $0x0
  pushl $180
801072b4:	68 b4 00 00 00       	push   $0xb4
  jmp alltraps
801072b9:	e9 67 f2 ff ff       	jmp    80106525 <alltraps>

801072be <vector181>:
.globl vector181
vector181:
  pushl $0
801072be:	6a 00                	push   $0x0
  pushl $181
801072c0:	68 b5 00 00 00       	push   $0xb5
  jmp alltraps
801072c5:	e9 5b f2 ff ff       	jmp    80106525 <alltraps>

801072ca <vector182>:
.globl vector182
vector182:
  pushl $0
801072ca:	6a 00                	push   $0x0
  pushl $182
801072cc:	68 b6 00 00 00       	push   $0xb6
  jmp alltraps
801072d1:	e9 4f f2 ff ff       	jmp    80106525 <alltraps>

801072d6 <vector183>:
.globl vector183
vector183:
  pushl $0
801072d6:	6a 00                	push   $0x0
  pushl $183
801072d8:	68 b7 00 00 00       	push   $0xb7
  jmp alltraps
801072dd:	e9 43 f2 ff ff       	jmp    80106525 <alltraps>

801072e2 <vector184>:
.globl vector184
vector184:
  pushl $0
801072e2:	6a 00                	push   $0x0
  pushl $184
801072e4:	68 b8 00 00 00       	push   $0xb8
  jmp alltraps
801072e9:	e9 37 f2 ff ff       	jmp    80106525 <alltraps>

801072ee <vector185>:
.globl vector185
vector185:
  pushl $0
801072ee:	6a 00                	push   $0x0
  pushl $185
801072f0:	68 b9 00 00 00       	push   $0xb9
  jmp alltraps
801072f5:	e9 2b f2 ff ff       	jmp    80106525 <alltraps>

801072fa <vector186>:
.globl vector186
vector186:
  pushl $0
801072fa:	6a 00                	push   $0x0
  pushl $186
801072fc:	68 ba 00 00 00       	push   $0xba
  jmp alltraps
80107301:	e9 1f f2 ff ff       	jmp    80106525 <alltraps>

80107306 <vector187>:
.globl vector187
vector187:
  pushl $0
80107306:	6a 00                	push   $0x0
  pushl $187
80107308:	68 bb 00 00 00       	push   $0xbb
  jmp alltraps
8010730d:	e9 13 f2 ff ff       	jmp    80106525 <alltraps>

80107312 <vector188>:
.globl vector188
vector188:
  pushl $0
80107312:	6a 00                	push   $0x0
  pushl $188
80107314:	68 bc 00 00 00       	push   $0xbc
  jmp alltraps
80107319:	e9 07 f2 ff ff       	jmp    80106525 <alltraps>

8010731e <vector189>:
.globl vector189
vector189:
  pushl $0
8010731e:	6a 00                	push   $0x0
  pushl $189
80107320:	68 bd 00 00 00       	push   $0xbd
  jmp alltraps
80107325:	e9 fb f1 ff ff       	jmp    80106525 <alltraps>

8010732a <vector190>:
.globl vector190
vector190:
  pushl $0
8010732a:	6a 00                	push   $0x0
  pushl $190
8010732c:	68 be 00 00 00       	push   $0xbe
  jmp alltraps
80107331:	e9 ef f1 ff ff       	jmp    80106525 <alltraps>

80107336 <vector191>:
.globl vector191
vector191:
  pushl $0
80107336:	6a 00                	push   $0x0
  pushl $191
80107338:	68 bf 00 00 00       	push   $0xbf
  jmp alltraps
8010733d:	e9 e3 f1 ff ff       	jmp    80106525 <alltraps>

80107342 <vector192>:
.globl vector192
vector192:
  pushl $0
80107342:	6a 00                	push   $0x0
  pushl $192
80107344:	68 c0 00 00 00       	push   $0xc0
  jmp alltraps
80107349:	e9 d7 f1 ff ff       	jmp    80106525 <alltraps>

8010734e <vector193>:
.globl vector193
vector193:
  pushl $0
8010734e:	6a 00                	push   $0x0
  pushl $193
80107350:	68 c1 00 00 00       	push   $0xc1
  jmp alltraps
80107355:	e9 cb f1 ff ff       	jmp    80106525 <alltraps>

8010735a <vector194>:
.globl vector194
vector194:
  pushl $0
8010735a:	6a 00                	push   $0x0
  pushl $194
8010735c:	68 c2 00 00 00       	push   $0xc2
  jmp alltraps
80107361:	e9 bf f1 ff ff       	jmp    80106525 <alltraps>

80107366 <vector195>:
.globl vector195
vector195:
  pushl $0
80107366:	6a 00                	push   $0x0
  pushl $195
80107368:	68 c3 00 00 00       	push   $0xc3
  jmp alltraps
8010736d:	e9 b3 f1 ff ff       	jmp    80106525 <alltraps>

80107372 <vector196>:
.globl vector196
vector196:
  pushl $0
80107372:	6a 00                	push   $0x0
  pushl $196
80107374:	68 c4 00 00 00       	push   $0xc4
  jmp alltraps
80107379:	e9 a7 f1 ff ff       	jmp    80106525 <alltraps>

8010737e <vector197>:
.globl vector197
vector197:
  pushl $0
8010737e:	6a 00                	push   $0x0
  pushl $197
80107380:	68 c5 00 00 00       	push   $0xc5
  jmp alltraps
80107385:	e9 9b f1 ff ff       	jmp    80106525 <alltraps>

8010738a <vector198>:
.globl vector198
vector198:
  pushl $0
8010738a:	6a 00                	push   $0x0
  pushl $198
8010738c:	68 c6 00 00 00       	push   $0xc6
  jmp alltraps
80107391:	e9 8f f1 ff ff       	jmp    80106525 <alltraps>

80107396 <vector199>:
.globl vector199
vector199:
  pushl $0
80107396:	6a 00                	push   $0x0
  pushl $199
80107398:	68 c7 00 00 00       	push   $0xc7
  jmp alltraps
8010739d:	e9 83 f1 ff ff       	jmp    80106525 <alltraps>

801073a2 <vector200>:
.globl vector200
vector200:
  pushl $0
801073a2:	6a 00                	push   $0x0
  pushl $200
801073a4:	68 c8 00 00 00       	push   $0xc8
  jmp alltraps
801073a9:	e9 77 f1 ff ff       	jmp    80106525 <alltraps>

801073ae <vector201>:
.globl vector201
vector201:
  pushl $0
801073ae:	6a 00                	push   $0x0
  pushl $201
801073b0:	68 c9 00 00 00       	push   $0xc9
  jmp alltraps
801073b5:	e9 6b f1 ff ff       	jmp    80106525 <alltraps>

801073ba <vector202>:
.globl vector202
vector202:
  pushl $0
801073ba:	6a 00                	push   $0x0
  pushl $202
801073bc:	68 ca 00 00 00       	push   $0xca
  jmp alltraps
801073c1:	e9 5f f1 ff ff       	jmp    80106525 <alltraps>

801073c6 <vector203>:
.globl vector203
vector203:
  pushl $0
801073c6:	6a 00                	push   $0x0
  pushl $203
801073c8:	68 cb 00 00 00       	push   $0xcb
  jmp alltraps
801073cd:	e9 53 f1 ff ff       	jmp    80106525 <alltraps>

801073d2 <vector204>:
.globl vector204
vector204:
  pushl $0
801073d2:	6a 00                	push   $0x0
  pushl $204
801073d4:	68 cc 00 00 00       	push   $0xcc
  jmp alltraps
801073d9:	e9 47 f1 ff ff       	jmp    80106525 <alltraps>

801073de <vector205>:
.globl vector205
vector205:
  pushl $0
801073de:	6a 00                	push   $0x0
  pushl $205
801073e0:	68 cd 00 00 00       	push   $0xcd
  jmp alltraps
801073e5:	e9 3b f1 ff ff       	jmp    80106525 <alltraps>

801073ea <vector206>:
.globl vector206
vector206:
  pushl $0
801073ea:	6a 00                	push   $0x0
  pushl $206
801073ec:	68 ce 00 00 00       	push   $0xce
  jmp alltraps
801073f1:	e9 2f f1 ff ff       	jmp    80106525 <alltraps>

801073f6 <vector207>:
.globl vector207
vector207:
  pushl $0
801073f6:	6a 00                	push   $0x0
  pushl $207
801073f8:	68 cf 00 00 00       	push   $0xcf
  jmp alltraps
801073fd:	e9 23 f1 ff ff       	jmp    80106525 <alltraps>

80107402 <vector208>:
.globl vector208
vector208:
  pushl $0
80107402:	6a 00                	push   $0x0
  pushl $208
80107404:	68 d0 00 00 00       	push   $0xd0
  jmp alltraps
80107409:	e9 17 f1 ff ff       	jmp    80106525 <alltraps>

8010740e <vector209>:
.globl vector209
vector209:
  pushl $0
8010740e:	6a 00                	push   $0x0
  pushl $209
80107410:	68 d1 00 00 00       	push   $0xd1
  jmp alltraps
80107415:	e9 0b f1 ff ff       	jmp    80106525 <alltraps>

8010741a <vector210>:
.globl vector210
vector210:
  pushl $0
8010741a:	6a 00                	push   $0x0
  pushl $210
8010741c:	68 d2 00 00 00       	push   $0xd2
  jmp alltraps
80107421:	e9 ff f0 ff ff       	jmp    80106525 <alltraps>

80107426 <vector211>:
.globl vector211
vector211:
  pushl $0
80107426:	6a 00                	push   $0x0
  pushl $211
80107428:	68 d3 00 00 00       	push   $0xd3
  jmp alltraps
8010742d:	e9 f3 f0 ff ff       	jmp    80106525 <alltraps>

80107432 <vector212>:
.globl vector212
vector212:
  pushl $0
80107432:	6a 00                	push   $0x0
  pushl $212
80107434:	68 d4 00 00 00       	push   $0xd4
  jmp alltraps
80107439:	e9 e7 f0 ff ff       	jmp    80106525 <alltraps>

8010743e <vector213>:
.globl vector213
vector213:
  pushl $0
8010743e:	6a 00                	push   $0x0
  pushl $213
80107440:	68 d5 00 00 00       	push   $0xd5
  jmp alltraps
80107445:	e9 db f0 ff ff       	jmp    80106525 <alltraps>

8010744a <vector214>:
.globl vector214
vector214:
  pushl $0
8010744a:	6a 00                	push   $0x0
  pushl $214
8010744c:	68 d6 00 00 00       	push   $0xd6
  jmp alltraps
80107451:	e9 cf f0 ff ff       	jmp    80106525 <alltraps>

80107456 <vector215>:
.globl vector215
vector215:
  pushl $0
80107456:	6a 00                	push   $0x0
  pushl $215
80107458:	68 d7 00 00 00       	push   $0xd7
  jmp alltraps
8010745d:	e9 c3 f0 ff ff       	jmp    80106525 <alltraps>

80107462 <vector216>:
.globl vector216
vector216:
  pushl $0
80107462:	6a 00                	push   $0x0
  pushl $216
80107464:	68 d8 00 00 00       	push   $0xd8
  jmp alltraps
80107469:	e9 b7 f0 ff ff       	jmp    80106525 <alltraps>

8010746e <vector217>:
.globl vector217
vector217:
  pushl $0
8010746e:	6a 00                	push   $0x0
  pushl $217
80107470:	68 d9 00 00 00       	push   $0xd9
  jmp alltraps
80107475:	e9 ab f0 ff ff       	jmp    80106525 <alltraps>

8010747a <vector218>:
.globl vector218
vector218:
  pushl $0
8010747a:	6a 00                	push   $0x0
  pushl $218
8010747c:	68 da 00 00 00       	push   $0xda
  jmp alltraps
80107481:	e9 9f f0 ff ff       	jmp    80106525 <alltraps>

80107486 <vector219>:
.globl vector219
vector219:
  pushl $0
80107486:	6a 00                	push   $0x0
  pushl $219
80107488:	68 db 00 00 00       	push   $0xdb
  jmp alltraps
8010748d:	e9 93 f0 ff ff       	jmp    80106525 <alltraps>

80107492 <vector220>:
.globl vector220
vector220:
  pushl $0
80107492:	6a 00                	push   $0x0
  pushl $220
80107494:	68 dc 00 00 00       	push   $0xdc
  jmp alltraps
80107499:	e9 87 f0 ff ff       	jmp    80106525 <alltraps>

8010749e <vector221>:
.globl vector221
vector221:
  pushl $0
8010749e:	6a 00                	push   $0x0
  pushl $221
801074a0:	68 dd 00 00 00       	push   $0xdd
  jmp alltraps
801074a5:	e9 7b f0 ff ff       	jmp    80106525 <alltraps>

801074aa <vector222>:
.globl vector222
vector222:
  pushl $0
801074aa:	6a 00                	push   $0x0
  pushl $222
801074ac:	68 de 00 00 00       	push   $0xde
  jmp alltraps
801074b1:	e9 6f f0 ff ff       	jmp    80106525 <alltraps>

801074b6 <vector223>:
.globl vector223
vector223:
  pushl $0
801074b6:	6a 00                	push   $0x0
  pushl $223
801074b8:	68 df 00 00 00       	push   $0xdf
  jmp alltraps
801074bd:	e9 63 f0 ff ff       	jmp    80106525 <alltraps>

801074c2 <vector224>:
.globl vector224
vector224:
  pushl $0
801074c2:	6a 00                	push   $0x0
  pushl $224
801074c4:	68 e0 00 00 00       	push   $0xe0
  jmp alltraps
801074c9:	e9 57 f0 ff ff       	jmp    80106525 <alltraps>

801074ce <vector225>:
.globl vector225
vector225:
  pushl $0
801074ce:	6a 00                	push   $0x0
  pushl $225
801074d0:	68 e1 00 00 00       	push   $0xe1
  jmp alltraps
801074d5:	e9 4b f0 ff ff       	jmp    80106525 <alltraps>

801074da <vector226>:
.globl vector226
vector226:
  pushl $0
801074da:	6a 00                	push   $0x0
  pushl $226
801074dc:	68 e2 00 00 00       	push   $0xe2
  jmp alltraps
801074e1:	e9 3f f0 ff ff       	jmp    80106525 <alltraps>

801074e6 <vector227>:
.globl vector227
vector227:
  pushl $0
801074e6:	6a 00                	push   $0x0
  pushl $227
801074e8:	68 e3 00 00 00       	push   $0xe3
  jmp alltraps
801074ed:	e9 33 f0 ff ff       	jmp    80106525 <alltraps>

801074f2 <vector228>:
.globl vector228
vector228:
  pushl $0
801074f2:	6a 00                	push   $0x0
  pushl $228
801074f4:	68 e4 00 00 00       	push   $0xe4
  jmp alltraps
801074f9:	e9 27 f0 ff ff       	jmp    80106525 <alltraps>

801074fe <vector229>:
.globl vector229
vector229:
  pushl $0
801074fe:	6a 00                	push   $0x0
  pushl $229
80107500:	68 e5 00 00 00       	push   $0xe5
  jmp alltraps
80107505:	e9 1b f0 ff ff       	jmp    80106525 <alltraps>

8010750a <vector230>:
.globl vector230
vector230:
  pushl $0
8010750a:	6a 00                	push   $0x0
  pushl $230
8010750c:	68 e6 00 00 00       	push   $0xe6
  jmp alltraps
80107511:	e9 0f f0 ff ff       	jmp    80106525 <alltraps>

80107516 <vector231>:
.globl vector231
vector231:
  pushl $0
80107516:	6a 00                	push   $0x0
  pushl $231
80107518:	68 e7 00 00 00       	push   $0xe7
  jmp alltraps
8010751d:	e9 03 f0 ff ff       	jmp    80106525 <alltraps>

80107522 <vector232>:
.globl vector232
vector232:
  pushl $0
80107522:	6a 00                	push   $0x0
  pushl $232
80107524:	68 e8 00 00 00       	push   $0xe8
  jmp alltraps
80107529:	e9 f7 ef ff ff       	jmp    80106525 <alltraps>

8010752e <vector233>:
.globl vector233
vector233:
  pushl $0
8010752e:	6a 00                	push   $0x0
  pushl $233
80107530:	68 e9 00 00 00       	push   $0xe9
  jmp alltraps
80107535:	e9 eb ef ff ff       	jmp    80106525 <alltraps>

8010753a <vector234>:
.globl vector234
vector234:
  pushl $0
8010753a:	6a 00                	push   $0x0
  pushl $234
8010753c:	68 ea 00 00 00       	push   $0xea
  jmp alltraps
80107541:	e9 df ef ff ff       	jmp    80106525 <alltraps>

80107546 <vector235>:
.globl vector235
vector235:
  pushl $0
80107546:	6a 00                	push   $0x0
  pushl $235
80107548:	68 eb 00 00 00       	push   $0xeb
  jmp alltraps
8010754d:	e9 d3 ef ff ff       	jmp    80106525 <alltraps>

80107552 <vector236>:
.globl vector236
vector236:
  pushl $0
80107552:	6a 00                	push   $0x0
  pushl $236
80107554:	68 ec 00 00 00       	push   $0xec
  jmp alltraps
80107559:	e9 c7 ef ff ff       	jmp    80106525 <alltraps>

8010755e <vector237>:
.globl vector237
vector237:
  pushl $0
8010755e:	6a 00                	push   $0x0
  pushl $237
80107560:	68 ed 00 00 00       	push   $0xed
  jmp alltraps
80107565:	e9 bb ef ff ff       	jmp    80106525 <alltraps>

8010756a <vector238>:
.globl vector238
vector238:
  pushl $0
8010756a:	6a 00                	push   $0x0
  pushl $238
8010756c:	68 ee 00 00 00       	push   $0xee
  jmp alltraps
80107571:	e9 af ef ff ff       	jmp    80106525 <alltraps>

80107576 <vector239>:
.globl vector239
vector239:
  pushl $0
80107576:	6a 00                	push   $0x0
  pushl $239
80107578:	68 ef 00 00 00       	push   $0xef
  jmp alltraps
8010757d:	e9 a3 ef ff ff       	jmp    80106525 <alltraps>

80107582 <vector240>:
.globl vector240
vector240:
  pushl $0
80107582:	6a 00                	push   $0x0
  pushl $240
80107584:	68 f0 00 00 00       	push   $0xf0
  jmp alltraps
80107589:	e9 97 ef ff ff       	jmp    80106525 <alltraps>

8010758e <vector241>:
.globl vector241
vector241:
  pushl $0
8010758e:	6a 00                	push   $0x0
  pushl $241
80107590:	68 f1 00 00 00       	push   $0xf1
  jmp alltraps
80107595:	e9 8b ef ff ff       	jmp    80106525 <alltraps>

8010759a <vector242>:
.globl vector242
vector242:
  pushl $0
8010759a:	6a 00                	push   $0x0
  pushl $242
8010759c:	68 f2 00 00 00       	push   $0xf2
  jmp alltraps
801075a1:	e9 7f ef ff ff       	jmp    80106525 <alltraps>

801075a6 <vector243>:
.globl vector243
vector243:
  pushl $0
801075a6:	6a 00                	push   $0x0
  pushl $243
801075a8:	68 f3 00 00 00       	push   $0xf3
  jmp alltraps
801075ad:	e9 73 ef ff ff       	jmp    80106525 <alltraps>

801075b2 <vector244>:
.globl vector244
vector244:
  pushl $0
801075b2:	6a 00                	push   $0x0
  pushl $244
801075b4:	68 f4 00 00 00       	push   $0xf4
  jmp alltraps
801075b9:	e9 67 ef ff ff       	jmp    80106525 <alltraps>

801075be <vector245>:
.globl vector245
vector245:
  pushl $0
801075be:	6a 00                	push   $0x0
  pushl $245
801075c0:	68 f5 00 00 00       	push   $0xf5
  jmp alltraps
801075c5:	e9 5b ef ff ff       	jmp    80106525 <alltraps>

801075ca <vector246>:
.globl vector246
vector246:
  pushl $0
801075ca:	6a 00                	push   $0x0
  pushl $246
801075cc:	68 f6 00 00 00       	push   $0xf6
  jmp alltraps
801075d1:	e9 4f ef ff ff       	jmp    80106525 <alltraps>

801075d6 <vector247>:
.globl vector247
vector247:
  pushl $0
801075d6:	6a 00                	push   $0x0
  pushl $247
801075d8:	68 f7 00 00 00       	push   $0xf7
  jmp alltraps
801075dd:	e9 43 ef ff ff       	jmp    80106525 <alltraps>

801075e2 <vector248>:
.globl vector248
vector248:
  pushl $0
801075e2:	6a 00                	push   $0x0
  pushl $248
801075e4:	68 f8 00 00 00       	push   $0xf8
  jmp alltraps
801075e9:	e9 37 ef ff ff       	jmp    80106525 <alltraps>

801075ee <vector249>:
.globl vector249
vector249:
  pushl $0
801075ee:	6a 00                	push   $0x0
  pushl $249
801075f0:	68 f9 00 00 00       	push   $0xf9
  jmp alltraps
801075f5:	e9 2b ef ff ff       	jmp    80106525 <alltraps>

801075fa <vector250>:
.globl vector250
vector250:
  pushl $0
801075fa:	6a 00                	push   $0x0
  pushl $250
801075fc:	68 fa 00 00 00       	push   $0xfa
  jmp alltraps
80107601:	e9 1f ef ff ff       	jmp    80106525 <alltraps>

80107606 <vector251>:
.globl vector251
vector251:
  pushl $0
80107606:	6a 00                	push   $0x0
  pushl $251
80107608:	68 fb 00 00 00       	push   $0xfb
  jmp alltraps
8010760d:	e9 13 ef ff ff       	jmp    80106525 <alltraps>

80107612 <vector252>:
.globl vector252
vector252:
  pushl $0
80107612:	6a 00                	push   $0x0
  pushl $252
80107614:	68 fc 00 00 00       	push   $0xfc
  jmp alltraps
80107619:	e9 07 ef ff ff       	jmp    80106525 <alltraps>

8010761e <vector253>:
.globl vector253
vector253:
  pushl $0
8010761e:	6a 00                	push   $0x0
  pushl $253
80107620:	68 fd 00 00 00       	push   $0xfd
  jmp alltraps
80107625:	e9 fb ee ff ff       	jmp    80106525 <alltraps>

8010762a <vector254>:
.globl vector254
vector254:
  pushl $0
8010762a:	6a 00                	push   $0x0
  pushl $254
8010762c:	68 fe 00 00 00       	push   $0xfe
  jmp alltraps
80107631:	e9 ef ee ff ff       	jmp    80106525 <alltraps>

80107636 <vector255>:
.globl vector255
vector255:
  pushl $0
80107636:	6a 00                	push   $0x0
  pushl $255
80107638:	68 ff 00 00 00       	push   $0xff
  jmp alltraps
8010763d:	e9 e3 ee ff ff       	jmp    80106525 <alltraps>

80107642 <lgdt>:
{
80107642:	55                   	push   %ebp
80107643:	89 e5                	mov    %esp,%ebp
80107645:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80107648:	8b 45 0c             	mov    0xc(%ebp),%eax
8010764b:	83 e8 01             	sub    $0x1,%eax
8010764e:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80107652:	8b 45 08             	mov    0x8(%ebp),%eax
80107655:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80107659:	8b 45 08             	mov    0x8(%ebp),%eax
8010765c:	c1 e8 10             	shr    $0x10,%eax
8010765f:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lgdt (%0)" : : "r" (pd));
80107663:	8d 45 fa             	lea    -0x6(%ebp),%eax
80107666:	0f 01 10             	lgdtl  (%eax)
}
80107669:	90                   	nop
8010766a:	c9                   	leave
8010766b:	c3                   	ret

8010766c <ltr>:
{
8010766c:	55                   	push   %ebp
8010766d:	89 e5                	mov    %esp,%ebp
8010766f:	83 ec 04             	sub    $0x4,%esp
80107672:	8b 45 08             	mov    0x8(%ebp),%eax
80107675:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("ltr %0" : : "r" (sel));
80107679:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
8010767d:	0f 00 d8             	ltr    %eax
}
80107680:	90                   	nop
80107681:	c9                   	leave
80107682:	c3                   	ret

80107683 <lcr3>:

static inline void
lcr3(uint val)
{
80107683:	55                   	push   %ebp
80107684:	89 e5                	mov    %esp,%ebp
  asm volatile("movl %0,%%cr3" : : "r" (val));
80107686:	8b 45 08             	mov    0x8(%ebp),%eax
80107689:	0f 22 d8             	mov    %eax,%cr3
}
8010768c:	90                   	nop
8010768d:	5d                   	pop    %ebp
8010768e:	c3                   	ret

8010768f <seginit>:
extern struct gpu gpu;
// Set up CPU's kernel segment descriptors.
// Run once on entry on each CPU.
void
seginit(void)
{
8010768f:	55                   	push   %ebp
80107690:	89 e5                	mov    %esp,%ebp
80107692:	83 ec 18             	sub    $0x18,%esp

  // Map "logical" addresses to virtual addresses using identity map.
  // Cannot share a CODE descriptor for both kernel and user
  // because it would have to have DPL_USR, but the CPU forbids
  // an interrupt from CPL=0 to DPL=3.
  c = &cpus[cpuid()];
80107695:	e8 e5 c7 ff ff       	call   80103e7f <cpuid>
8010769a:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
801076a0:	05 c0 9c 11 80       	add    $0x80119cc0,%eax
801076a5:	89 45 f4             	mov    %eax,-0xc(%ebp)

  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
801076a8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076ab:	66 c7 40 78 ff ff    	movw   $0xffff,0x78(%eax)
801076b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076b4:	66 c7 40 7a 00 00    	movw   $0x0,0x7a(%eax)
801076ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076bd:	c6 40 7c 00          	movb   $0x0,0x7c(%eax)
801076c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076c4:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
801076c8:	83 e2 f0             	and    $0xfffffff0,%edx
801076cb:	83 ca 0a             	or     $0xa,%edx
801076ce:	88 50 7d             	mov    %dl,0x7d(%eax)
801076d1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076d4:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
801076d8:	83 ca 10             	or     $0x10,%edx
801076db:	88 50 7d             	mov    %dl,0x7d(%eax)
801076de:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076e1:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
801076e5:	83 e2 9f             	and    $0xffffff9f,%edx
801076e8:	88 50 7d             	mov    %dl,0x7d(%eax)
801076eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076ee:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
801076f2:	83 ca 80             	or     $0xffffff80,%edx
801076f5:	88 50 7d             	mov    %dl,0x7d(%eax)
801076f8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076fb:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801076ff:	83 ca 0f             	or     $0xf,%edx
80107702:	88 50 7e             	mov    %dl,0x7e(%eax)
80107705:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107708:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
8010770c:	83 e2 ef             	and    $0xffffffef,%edx
8010770f:	88 50 7e             	mov    %dl,0x7e(%eax)
80107712:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107715:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107719:	83 e2 df             	and    $0xffffffdf,%edx
8010771c:	88 50 7e             	mov    %dl,0x7e(%eax)
8010771f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107722:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107726:	83 ca 40             	or     $0x40,%edx
80107729:	88 50 7e             	mov    %dl,0x7e(%eax)
8010772c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010772f:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107733:	83 ca 80             	or     $0xffffff80,%edx
80107736:	88 50 7e             	mov    %dl,0x7e(%eax)
80107739:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010773c:	c6 40 7f 00          	movb   $0x0,0x7f(%eax)
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
80107740:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107743:	66 c7 80 80 00 00 00 	movw   $0xffff,0x80(%eax)
8010774a:	ff ff 
8010774c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010774f:	66 c7 80 82 00 00 00 	movw   $0x0,0x82(%eax)
80107756:	00 00 
80107758:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010775b:	c6 80 84 00 00 00 00 	movb   $0x0,0x84(%eax)
80107762:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107765:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
8010776c:	83 e2 f0             	and    $0xfffffff0,%edx
8010776f:	83 ca 02             	or     $0x2,%edx
80107772:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107778:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010777b:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107782:	83 ca 10             	or     $0x10,%edx
80107785:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
8010778b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010778e:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107795:	83 e2 9f             	and    $0xffffff9f,%edx
80107798:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
8010779e:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077a1:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
801077a8:	83 ca 80             	or     $0xffffff80,%edx
801077ab:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
801077b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077b4:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
801077bb:	83 ca 0f             	or     $0xf,%edx
801077be:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
801077c4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077c7:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
801077ce:	83 e2 ef             	and    $0xffffffef,%edx
801077d1:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
801077d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077da:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
801077e1:	83 e2 df             	and    $0xffffffdf,%edx
801077e4:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
801077ea:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077ed:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
801077f4:	83 ca 40             	or     $0x40,%edx
801077f7:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
801077fd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107800:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107807:	83 ca 80             	or     $0xffffff80,%edx
8010780a:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107810:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107813:	c6 80 87 00 00 00 00 	movb   $0x0,0x87(%eax)
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
8010781a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010781d:	66 c7 80 88 00 00 00 	movw   $0xffff,0x88(%eax)
80107824:	ff ff 
80107826:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107829:	66 c7 80 8a 00 00 00 	movw   $0x0,0x8a(%eax)
80107830:	00 00 
80107832:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107835:	c6 80 8c 00 00 00 00 	movb   $0x0,0x8c(%eax)
8010783c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010783f:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107846:	83 e2 f0             	and    $0xfffffff0,%edx
80107849:	83 ca 0a             	or     $0xa,%edx
8010784c:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107852:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107855:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
8010785c:	83 ca 10             	or     $0x10,%edx
8010785f:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107865:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107868:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
8010786f:	83 ca 60             	or     $0x60,%edx
80107872:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107878:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010787b:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107882:	83 ca 80             	or     $0xffffff80,%edx
80107885:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
8010788b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010788e:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107895:	83 ca 0f             	or     $0xf,%edx
80107898:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
8010789e:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078a1:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
801078a8:	83 e2 ef             	and    $0xffffffef,%edx
801078ab:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
801078b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078b4:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
801078bb:	83 e2 df             	and    $0xffffffdf,%edx
801078be:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
801078c4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078c7:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
801078ce:	83 ca 40             	or     $0x40,%edx
801078d1:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
801078d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078da:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
801078e1:	83 ca 80             	or     $0xffffff80,%edx
801078e4:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
801078ea:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078ed:	c6 80 8f 00 00 00 00 	movb   $0x0,0x8f(%eax)
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
801078f4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801078f7:	66 c7 80 90 00 00 00 	movw   $0xffff,0x90(%eax)
801078fe:	ff ff 
80107900:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107903:	66 c7 80 92 00 00 00 	movw   $0x0,0x92(%eax)
8010790a:	00 00 
8010790c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010790f:	c6 80 94 00 00 00 00 	movb   $0x0,0x94(%eax)
80107916:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107919:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107920:	83 e2 f0             	and    $0xfffffff0,%edx
80107923:	83 ca 02             	or     $0x2,%edx
80107926:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
8010792c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010792f:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107936:	83 ca 10             	or     $0x10,%edx
80107939:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
8010793f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107942:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107949:	83 ca 60             	or     $0x60,%edx
8010794c:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107952:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107955:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
8010795c:	83 ca 80             	or     $0xffffff80,%edx
8010795f:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107965:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107968:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
8010796f:	83 ca 0f             	or     $0xf,%edx
80107972:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107978:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010797b:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107982:	83 e2 ef             	and    $0xffffffef,%edx
80107985:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
8010798b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010798e:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107995:	83 e2 df             	and    $0xffffffdf,%edx
80107998:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
8010799e:	8b 45 f4             	mov    -0xc(%ebp),%eax
801079a1:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
801079a8:	83 ca 40             	or     $0x40,%edx
801079ab:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
801079b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801079b4:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
801079bb:	83 ca 80             	or     $0xffffff80,%edx
801079be:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
801079c4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801079c7:	c6 80 97 00 00 00 00 	movb   $0x0,0x97(%eax)
  lgdt(c->gdt, sizeof(c->gdt));
801079ce:	8b 45 f4             	mov    -0xc(%ebp),%eax
801079d1:	83 c0 70             	add    $0x70,%eax
801079d4:	83 ec 08             	sub    $0x8,%esp
801079d7:	6a 30                	push   $0x30
801079d9:	50                   	push   %eax
801079da:	e8 63 fc ff ff       	call   80107642 <lgdt>
801079df:	83 c4 10             	add    $0x10,%esp
}
801079e2:	90                   	nop
801079e3:	c9                   	leave
801079e4:	c3                   	ret

801079e5 <walkpgdir>:
// Return the address of the PTE in page table pgdir
// that corresponds to virtual address va.  If alloc!=0,
// create any required page table pages.
static pte_t *
walkpgdir(pde_t *pgdir, const void *va, int alloc)
{
801079e5:	55                   	push   %ebp
801079e6:	89 e5                	mov    %esp,%ebp
801079e8:	83 ec 18             	sub    $0x18,%esp
  pde_t *pde;
  pte_t *pgtab;

  pde = &pgdir[PDX(va)];
801079eb:	8b 45 0c             	mov    0xc(%ebp),%eax
801079ee:	c1 e8 16             	shr    $0x16,%eax
801079f1:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801079f8:	8b 45 08             	mov    0x8(%ebp),%eax
801079fb:	01 d0                	add    %edx,%eax
801079fd:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(*pde & PTE_P){
80107a00:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107a03:	8b 00                	mov    (%eax),%eax
80107a05:	83 e0 01             	and    $0x1,%eax
80107a08:	85 c0                	test   %eax,%eax
80107a0a:	74 14                	je     80107a20 <walkpgdir+0x3b>
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
80107a0c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107a0f:	8b 00                	mov    (%eax),%eax
80107a11:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107a16:	05 00 00 00 80       	add    $0x80000000,%eax
80107a1b:	89 45 f4             	mov    %eax,-0xc(%ebp)
80107a1e:	eb 42                	jmp    80107a62 <walkpgdir+0x7d>
  } else {
    if(!alloc || (pgtab = (pte_t*)kalloc()) == 0)
80107a20:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80107a24:	74 0e                	je     80107a34 <walkpgdir+0x4f>
80107a26:	e8 5f b2 ff ff       	call   80102c8a <kalloc>
80107a2b:	89 45 f4             	mov    %eax,-0xc(%ebp)
80107a2e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80107a32:	75 07                	jne    80107a3b <walkpgdir+0x56>
      return 0;
80107a34:	b8 00 00 00 00       	mov    $0x0,%eax
80107a39:	eb 3e                	jmp    80107a79 <walkpgdir+0x94>
    // Make sure all those PTE_P bits are zero.
    memset(pgtab, 0, PGSIZE);
80107a3b:	83 ec 04             	sub    $0x4,%esp
80107a3e:	68 00 10 00 00       	push   $0x1000
80107a43:	6a 00                	push   $0x0
80107a45:	ff 75 f4             	push   -0xc(%ebp)
80107a48:	e8 92 d6 ff ff       	call   801050df <memset>
80107a4d:	83 c4 10             	add    $0x10,%esp
    // The permissions here are overly generous, but they can
    // be further restricted by the permissions in the page table
    // entries, if necessary.
    *pde = V2P(pgtab) | PTE_P | PTE_W | PTE_U;
80107a50:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107a53:	05 00 00 00 80       	add    $0x80000000,%eax
80107a58:	83 c8 07             	or     $0x7,%eax
80107a5b:	89 c2                	mov    %eax,%edx
80107a5d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107a60:	89 10                	mov    %edx,(%eax)
  }
  return &pgtab[PTX(va)];
80107a62:	8b 45 0c             	mov    0xc(%ebp),%eax
80107a65:	c1 e8 0c             	shr    $0xc,%eax
80107a68:	25 ff 03 00 00       	and    $0x3ff,%eax
80107a6d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107a74:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107a77:	01 d0                	add    %edx,%eax
}
80107a79:	c9                   	leave
80107a7a:	c3                   	ret

80107a7b <mappages>:
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa. va and size might not
// be page-aligned.
static int
mappages(pde_t *pgdir, void *va, uint size, uint pa, int perm)
{
80107a7b:	55                   	push   %ebp
80107a7c:	89 e5                	mov    %esp,%ebp
80107a7e:	83 ec 18             	sub    $0x18,%esp
  char *a, *last;
  pte_t *pte;

  a = (char*)PGROUNDDOWN((uint)va);
80107a81:	8b 45 0c             	mov    0xc(%ebp),%eax
80107a84:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107a89:	89 45 f4             	mov    %eax,-0xc(%ebp)
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
80107a8c:	8b 55 0c             	mov    0xc(%ebp),%edx
80107a8f:	8b 45 10             	mov    0x10(%ebp),%eax
80107a92:	01 d0                	add    %edx,%eax
80107a94:	83 e8 01             	sub    $0x1,%eax
80107a97:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107a9c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(;;){
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
80107a9f:	83 ec 04             	sub    $0x4,%esp
80107aa2:	6a 01                	push   $0x1
80107aa4:	ff 75 f4             	push   -0xc(%ebp)
80107aa7:	ff 75 08             	push   0x8(%ebp)
80107aaa:	e8 36 ff ff ff       	call   801079e5 <walkpgdir>
80107aaf:	83 c4 10             	add    $0x10,%esp
80107ab2:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107ab5:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107ab9:	75 07                	jne    80107ac2 <mappages+0x47>
      return -1;
80107abb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107ac0:	eb 47                	jmp    80107b09 <mappages+0x8e>
    if(*pte & PTE_P)
80107ac2:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107ac5:	8b 00                	mov    (%eax),%eax
80107ac7:	83 e0 01             	and    $0x1,%eax
80107aca:	85 c0                	test   %eax,%eax
80107acc:	74 0d                	je     80107adb <mappages+0x60>
      panic("remap");
80107ace:	83 ec 0c             	sub    $0xc,%esp
80107ad1:	68 0c ad 10 80       	push   $0x8010ad0c
80107ad6:	e8 ce 8a ff ff       	call   801005a9 <panic>
    *pte = pa | perm | PTE_P;
80107adb:	8b 45 18             	mov    0x18(%ebp),%eax
80107ade:	0b 45 14             	or     0x14(%ebp),%eax
80107ae1:	83 c8 01             	or     $0x1,%eax
80107ae4:	89 c2                	mov    %eax,%edx
80107ae6:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107ae9:	89 10                	mov    %edx,(%eax)
    if(a == last)
80107aeb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107aee:	3b 45 f0             	cmp    -0x10(%ebp),%eax
80107af1:	74 10                	je     80107b03 <mappages+0x88>
      break;
    a += PGSIZE;
80107af3:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
    pa += PGSIZE;
80107afa:	81 45 14 00 10 00 00 	addl   $0x1000,0x14(%ebp)
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
80107b01:	eb 9c                	jmp    80107a9f <mappages+0x24>
      break;
80107b03:	90                   	nop
  }
  return 0;
80107b04:	b8 00 00 00 00       	mov    $0x0,%eax
}
80107b09:	c9                   	leave
80107b0a:	c3                   	ret

80107b0b <setupkvm>:
};

// Set up kernel part of a page table.
pde_t*
setupkvm(void)
{
80107b0b:	55                   	push   %ebp
80107b0c:	89 e5                	mov    %esp,%ebp
80107b0e:	53                   	push   %ebx
80107b0f:	83 ec 24             	sub    $0x24,%esp
  pde_t *pgdir;
  struct kmap *k;
  k = kmap;
80107b12:	c7 45 f4 a0 f4 10 80 	movl   $0x8010f4a0,-0xc(%ebp)
  struct kmap vram = { (void*)(DEVSPACE - gpu.vram_size),gpu.pvram_addr,gpu.pvram_addr+gpu.vram_size, PTE_W};
80107b19:	a1 90 9f 11 80       	mov    0x80119f90,%eax
80107b1e:	ba 00 00 00 fe       	mov    $0xfe000000,%edx
80107b23:	29 c2                	sub    %eax,%edx
80107b25:	89 d0                	mov    %edx,%eax
80107b27:	89 45 e0             	mov    %eax,-0x20(%ebp)
80107b2a:	a1 88 9f 11 80       	mov    0x80119f88,%eax
80107b2f:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80107b32:	8b 15 88 9f 11 80    	mov    0x80119f88,%edx
80107b38:	a1 90 9f 11 80       	mov    0x80119f90,%eax
80107b3d:	01 d0                	add    %edx,%eax
80107b3f:	89 45 e8             	mov    %eax,-0x18(%ebp)
80107b42:	c7 45 ec 02 00 00 00 	movl   $0x2,-0x14(%ebp)
  k[3] = vram;
80107b49:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b4c:	83 c0 30             	add    $0x30,%eax
80107b4f:	8b 55 e0             	mov    -0x20(%ebp),%edx
80107b52:	89 10                	mov    %edx,(%eax)
80107b54:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80107b57:	89 50 04             	mov    %edx,0x4(%eax)
80107b5a:	8b 55 e8             	mov    -0x18(%ebp),%edx
80107b5d:	89 50 08             	mov    %edx,0x8(%eax)
80107b60:	8b 55 ec             	mov    -0x14(%ebp),%edx
80107b63:	89 50 0c             	mov    %edx,0xc(%eax)
  if((pgdir = (pde_t*)kalloc()) == 0){
80107b66:	e8 1f b1 ff ff       	call   80102c8a <kalloc>
80107b6b:	89 45 f0             	mov    %eax,-0x10(%ebp)
80107b6e:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107b72:	75 07                	jne    80107b7b <setupkvm+0x70>
    return 0;
80107b74:	b8 00 00 00 00       	mov    $0x0,%eax
80107b79:	eb 78                	jmp    80107bf3 <setupkvm+0xe8>
  }
  memset(pgdir, 0, PGSIZE);
80107b7b:	83 ec 04             	sub    $0x4,%esp
80107b7e:	68 00 10 00 00       	push   $0x1000
80107b83:	6a 00                	push   $0x0
80107b85:	ff 75 f0             	push   -0x10(%ebp)
80107b88:	e8 52 d5 ff ff       	call   801050df <memset>
80107b8d:	83 c4 10             	add    $0x10,%esp
  if (P2V(PHYSTOP) > (void*)DEVSPACE)
    panic("PHYSTOP too high");
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80107b90:	c7 45 f4 a0 f4 10 80 	movl   $0x8010f4a0,-0xc(%ebp)
80107b97:	eb 4e                	jmp    80107be7 <setupkvm+0xdc>
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80107b99:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b9c:	8b 48 0c             	mov    0xc(%eax),%ecx
                (uint)k->phys_start, k->perm) < 0) {
80107b9f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ba2:	8b 50 04             	mov    0x4(%eax),%edx
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80107ba5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ba8:	8b 58 08             	mov    0x8(%eax),%ebx
80107bab:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bae:	8b 40 04             	mov    0x4(%eax),%eax
80107bb1:	29 c3                	sub    %eax,%ebx
80107bb3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bb6:	8b 00                	mov    (%eax),%eax
80107bb8:	83 ec 0c             	sub    $0xc,%esp
80107bbb:	51                   	push   %ecx
80107bbc:	52                   	push   %edx
80107bbd:	53                   	push   %ebx
80107bbe:	50                   	push   %eax
80107bbf:	ff 75 f0             	push   -0x10(%ebp)
80107bc2:	e8 b4 fe ff ff       	call   80107a7b <mappages>
80107bc7:	83 c4 20             	add    $0x20,%esp
80107bca:	85 c0                	test   %eax,%eax
80107bcc:	79 15                	jns    80107be3 <setupkvm+0xd8>
      freevm(pgdir);
80107bce:	83 ec 0c             	sub    $0xc,%esp
80107bd1:	ff 75 f0             	push   -0x10(%ebp)
80107bd4:	e8 f5 04 00 00       	call   801080ce <freevm>
80107bd9:	83 c4 10             	add    $0x10,%esp
      return 0;
80107bdc:	b8 00 00 00 00       	mov    $0x0,%eax
80107be1:	eb 10                	jmp    80107bf3 <setupkvm+0xe8>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80107be3:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80107be7:	81 7d f4 00 f5 10 80 	cmpl   $0x8010f500,-0xc(%ebp)
80107bee:	72 a9                	jb     80107b99 <setupkvm+0x8e>
    }
  return pgdir;
80107bf0:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80107bf3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80107bf6:	c9                   	leave
80107bf7:	c3                   	ret

80107bf8 <kvmalloc>:

// Allocate one page table for the machine for the kernel address
// space for scheduler processes.
void
kvmalloc(void)
{
80107bf8:	55                   	push   %ebp
80107bf9:	89 e5                	mov    %esp,%ebp
80107bfb:	83 ec 08             	sub    $0x8,%esp
  kpgdir = setupkvm();
80107bfe:	e8 08 ff ff ff       	call   80107b0b <setupkvm>
80107c03:	a3 bc 9c 11 80       	mov    %eax,0x80119cbc
  switchkvm();
80107c08:	e8 03 00 00 00       	call   80107c10 <switchkvm>
}
80107c0d:	90                   	nop
80107c0e:	c9                   	leave
80107c0f:	c3                   	ret

80107c10 <switchkvm>:

// Switch h/w page table register to the kernel-only page table,
// for when no process is running.
void
switchkvm(void)
{
80107c10:	55                   	push   %ebp
80107c11:	89 e5                	mov    %esp,%ebp
  lcr3(V2P(kpgdir));   // switch to the kernel page table
80107c13:	a1 bc 9c 11 80       	mov    0x80119cbc,%eax
80107c18:	05 00 00 00 80       	add    $0x80000000,%eax
80107c1d:	50                   	push   %eax
80107c1e:	e8 60 fa ff ff       	call   80107683 <lcr3>
80107c23:	83 c4 04             	add    $0x4,%esp
}
80107c26:	90                   	nop
80107c27:	c9                   	leave
80107c28:	c3                   	ret

80107c29 <switchuvm>:

// Switch TSS and h/w page table to correspond to process p.
void
switchuvm(struct proc *p)
{
80107c29:	55                   	push   %ebp
80107c2a:	89 e5                	mov    %esp,%ebp
80107c2c:	56                   	push   %esi
80107c2d:	53                   	push   %ebx
80107c2e:	83 ec 10             	sub    $0x10,%esp
  if(p == 0)
80107c31:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80107c35:	75 0d                	jne    80107c44 <switchuvm+0x1b>
    panic("switchuvm: no process");
80107c37:	83 ec 0c             	sub    $0xc,%esp
80107c3a:	68 12 ad 10 80       	push   $0x8010ad12
80107c3f:	e8 65 89 ff ff       	call   801005a9 <panic>
  if(p->kstack == 0)
80107c44:	8b 45 08             	mov    0x8(%ebp),%eax
80107c47:	8b 40 08             	mov    0x8(%eax),%eax
80107c4a:	85 c0                	test   %eax,%eax
80107c4c:	75 0d                	jne    80107c5b <switchuvm+0x32>
    panic("switchuvm: no kstack");
80107c4e:	83 ec 0c             	sub    $0xc,%esp
80107c51:	68 28 ad 10 80       	push   $0x8010ad28
80107c56:	e8 4e 89 ff ff       	call   801005a9 <panic>
  if(p->pgdir == 0)
80107c5b:	8b 45 08             	mov    0x8(%ebp),%eax
80107c5e:	8b 40 04             	mov    0x4(%eax),%eax
80107c61:	85 c0                	test   %eax,%eax
80107c63:	75 0d                	jne    80107c72 <switchuvm+0x49>
    panic("switchuvm: no pgdir");
80107c65:	83 ec 0c             	sub    $0xc,%esp
80107c68:	68 3d ad 10 80       	push   $0x8010ad3d
80107c6d:	e8 37 89 ff ff       	call   801005a9 <panic>

  pushcli();
80107c72:	e8 5d d3 ff ff       	call   80104fd4 <pushcli>
  mycpu()->gdt[SEG_TSS] = SEG16(STS_T32A, &mycpu()->ts,
80107c77:	e8 1e c2 ff ff       	call   80103e9a <mycpu>
80107c7c:	89 c3                	mov    %eax,%ebx
80107c7e:	e8 17 c2 ff ff       	call   80103e9a <mycpu>
80107c83:	83 c0 08             	add    $0x8,%eax
80107c86:	89 c6                	mov    %eax,%esi
80107c88:	e8 0d c2 ff ff       	call   80103e9a <mycpu>
80107c8d:	83 c0 08             	add    $0x8,%eax
80107c90:	c1 e8 10             	shr    $0x10,%eax
80107c93:	88 45 f7             	mov    %al,-0x9(%ebp)
80107c96:	e8 ff c1 ff ff       	call   80103e9a <mycpu>
80107c9b:	83 c0 08             	add    $0x8,%eax
80107c9e:	c1 e8 18             	shr    $0x18,%eax
80107ca1:	89 c2                	mov    %eax,%edx
80107ca3:	66 c7 83 98 00 00 00 	movw   $0x67,0x98(%ebx)
80107caa:	67 00 
80107cac:	66 89 b3 9a 00 00 00 	mov    %si,0x9a(%ebx)
80107cb3:	0f b6 45 f7          	movzbl -0x9(%ebp),%eax
80107cb7:	88 83 9c 00 00 00    	mov    %al,0x9c(%ebx)
80107cbd:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107cc4:	83 e0 f0             	and    $0xfffffff0,%eax
80107cc7:	83 c8 09             	or     $0x9,%eax
80107cca:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107cd0:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107cd7:	83 c8 10             	or     $0x10,%eax
80107cda:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107ce0:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107ce7:	83 e0 9f             	and    $0xffffff9f,%eax
80107cea:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107cf0:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107cf7:	83 c8 80             	or     $0xffffff80,%eax
80107cfa:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
80107d00:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107d07:	83 e0 f0             	and    $0xfffffff0,%eax
80107d0a:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107d10:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107d17:	83 e0 ef             	and    $0xffffffef,%eax
80107d1a:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107d20:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107d27:	83 e0 df             	and    $0xffffffdf,%eax
80107d2a:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107d30:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107d37:	83 c8 40             	or     $0x40,%eax
80107d3a:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107d40:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
80107d47:	83 e0 7f             	and    $0x7f,%eax
80107d4a:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
80107d50:	88 93 9f 00 00 00    	mov    %dl,0x9f(%ebx)
                                sizeof(mycpu()->ts)-1, 0);
  mycpu()->gdt[SEG_TSS].s = 0;
80107d56:	e8 3f c1 ff ff       	call   80103e9a <mycpu>
80107d5b:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107d62:	83 e2 ef             	and    $0xffffffef,%edx
80107d65:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
  mycpu()->ts.ss0 = SEG_KDATA << 3;
80107d6b:	e8 2a c1 ff ff       	call   80103e9a <mycpu>
80107d70:	66 c7 40 10 10 00    	movw   $0x10,0x10(%eax)
  mycpu()->ts.esp0 = (uint)p->kstack + KSTACKSIZE;
80107d76:	8b 45 08             	mov    0x8(%ebp),%eax
80107d79:	8b 40 08             	mov    0x8(%eax),%eax
80107d7c:	89 c3                	mov    %eax,%ebx
80107d7e:	e8 17 c1 ff ff       	call   80103e9a <mycpu>
80107d83:	8d 93 00 10 00 00    	lea    0x1000(%ebx),%edx
80107d89:	89 50 0c             	mov    %edx,0xc(%eax)
  // setting IOPL=0 in eflags *and* iomb beyond the tss segment limit
  // forbids I/O instructions (e.g., inb and outb) from user space
  mycpu()->ts.iomb = (ushort) 0xFFFF;
80107d8c:	e8 09 c1 ff ff       	call   80103e9a <mycpu>
80107d91:	66 c7 40 6e ff ff    	movw   $0xffff,0x6e(%eax)
  ltr(SEG_TSS << 3);
80107d97:	83 ec 0c             	sub    $0xc,%esp
80107d9a:	6a 28                	push   $0x28
80107d9c:	e8 cb f8 ff ff       	call   8010766c <ltr>
80107da1:	83 c4 10             	add    $0x10,%esp
  lcr3(V2P(p->pgdir));  // switch to process's address space
80107da4:	8b 45 08             	mov    0x8(%ebp),%eax
80107da7:	8b 40 04             	mov    0x4(%eax),%eax
80107daa:	05 00 00 00 80       	add    $0x80000000,%eax
80107daf:	83 ec 0c             	sub    $0xc,%esp
80107db2:	50                   	push   %eax
80107db3:	e8 cb f8 ff ff       	call   80107683 <lcr3>
80107db8:	83 c4 10             	add    $0x10,%esp
  popcli();
80107dbb:	e8 61 d2 ff ff       	call   80105021 <popcli>
}
80107dc0:	90                   	nop
80107dc1:	8d 65 f8             	lea    -0x8(%ebp),%esp
80107dc4:	5b                   	pop    %ebx
80107dc5:	5e                   	pop    %esi
80107dc6:	5d                   	pop    %ebp
80107dc7:	c3                   	ret

80107dc8 <inituvm>:

// Load the initcode into address 0 of pgdir.
// sz must be less than a page.
void
inituvm(pde_t *pgdir, char *init, uint sz)
{
80107dc8:	55                   	push   %ebp
80107dc9:	89 e5                	mov    %esp,%ebp
80107dcb:	83 ec 18             	sub    $0x18,%esp
  char *mem;

  if(sz >= PGSIZE)
80107dce:	81 7d 10 ff 0f 00 00 	cmpl   $0xfff,0x10(%ebp)
80107dd5:	76 0d                	jbe    80107de4 <inituvm+0x1c>
    panic("inituvm: more than a page");
80107dd7:	83 ec 0c             	sub    $0xc,%esp
80107dda:	68 51 ad 10 80       	push   $0x8010ad51
80107ddf:	e8 c5 87 ff ff       	call   801005a9 <panic>
  mem = kalloc();
80107de4:	e8 a1 ae ff ff       	call   80102c8a <kalloc>
80107de9:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(mem, 0, PGSIZE);
80107dec:	83 ec 04             	sub    $0x4,%esp
80107def:	68 00 10 00 00       	push   $0x1000
80107df4:	6a 00                	push   $0x0
80107df6:	ff 75 f4             	push   -0xc(%ebp)
80107df9:	e8 e1 d2 ff ff       	call   801050df <memset>
80107dfe:	83 c4 10             	add    $0x10,%esp
  mappages(pgdir, 0, PGSIZE, V2P(mem), PTE_W|PTE_U);
80107e01:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e04:	05 00 00 00 80       	add    $0x80000000,%eax
80107e09:	83 ec 0c             	sub    $0xc,%esp
80107e0c:	6a 06                	push   $0x6
80107e0e:	50                   	push   %eax
80107e0f:	68 00 10 00 00       	push   $0x1000
80107e14:	6a 00                	push   $0x0
80107e16:	ff 75 08             	push   0x8(%ebp)
80107e19:	e8 5d fc ff ff       	call   80107a7b <mappages>
80107e1e:	83 c4 20             	add    $0x20,%esp
  memmove(mem, init, sz);
80107e21:	83 ec 04             	sub    $0x4,%esp
80107e24:	ff 75 10             	push   0x10(%ebp)
80107e27:	ff 75 0c             	push   0xc(%ebp)
80107e2a:	ff 75 f4             	push   -0xc(%ebp)
80107e2d:	e8 6c d3 ff ff       	call   8010519e <memmove>
80107e32:	83 c4 10             	add    $0x10,%esp
}
80107e35:	90                   	nop
80107e36:	c9                   	leave
80107e37:	c3                   	ret

80107e38 <loaduvm>:

// Load a program segment into pgdir.  addr must be page-aligned
// and the pages from addr to addr+sz must already be mapped.
int
loaduvm(pde_t *pgdir, char *addr, struct inode *ip, uint offset, uint sz)
{
80107e38:	55                   	push   %ebp
80107e39:	89 e5                	mov    %esp,%ebp
80107e3b:	83 ec 18             	sub    $0x18,%esp
  uint i, pa, n;
  pte_t *pte;

  if((uint) addr % PGSIZE != 0)
80107e3e:	8b 45 0c             	mov    0xc(%ebp),%eax
80107e41:	25 ff 0f 00 00       	and    $0xfff,%eax
80107e46:	85 c0                	test   %eax,%eax
80107e48:	74 0d                	je     80107e57 <loaduvm+0x1f>
    panic("loaduvm: addr must be page aligned");
80107e4a:	83 ec 0c             	sub    $0xc,%esp
80107e4d:	68 6c ad 10 80       	push   $0x8010ad6c
80107e52:	e8 52 87 ff ff       	call   801005a9 <panic>
  for(i = 0; i < sz; i += PGSIZE){
80107e57:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80107e5e:	e9 8f 00 00 00       	jmp    80107ef2 <loaduvm+0xba>
    if((pte = walkpgdir(pgdir, addr+i, 0)) == 0)
80107e63:	8b 55 0c             	mov    0xc(%ebp),%edx
80107e66:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e69:	01 d0                	add    %edx,%eax
80107e6b:	83 ec 04             	sub    $0x4,%esp
80107e6e:	6a 00                	push   $0x0
80107e70:	50                   	push   %eax
80107e71:	ff 75 08             	push   0x8(%ebp)
80107e74:	e8 6c fb ff ff       	call   801079e5 <walkpgdir>
80107e79:	83 c4 10             	add    $0x10,%esp
80107e7c:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107e7f:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107e83:	75 0d                	jne    80107e92 <loaduvm+0x5a>
      panic("loaduvm: address should exist");
80107e85:	83 ec 0c             	sub    $0xc,%esp
80107e88:	68 8f ad 10 80       	push   $0x8010ad8f
80107e8d:	e8 17 87 ff ff       	call   801005a9 <panic>
    pa = PTE_ADDR(*pte);
80107e92:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107e95:	8b 00                	mov    (%eax),%eax
80107e97:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107e9c:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(sz - i < PGSIZE)
80107e9f:	8b 45 18             	mov    0x18(%ebp),%eax
80107ea2:	2b 45 f4             	sub    -0xc(%ebp),%eax
80107ea5:	3d ff 0f 00 00       	cmp    $0xfff,%eax
80107eaa:	77 0b                	ja     80107eb7 <loaduvm+0x7f>
      n = sz - i;
80107eac:	8b 45 18             	mov    0x18(%ebp),%eax
80107eaf:	2b 45 f4             	sub    -0xc(%ebp),%eax
80107eb2:	89 45 f0             	mov    %eax,-0x10(%ebp)
80107eb5:	eb 07                	jmp    80107ebe <loaduvm+0x86>
    else
      n = PGSIZE;
80107eb7:	c7 45 f0 00 10 00 00 	movl   $0x1000,-0x10(%ebp)
    if(readi(ip, P2V(pa), offset+i, n) != n)
80107ebe:	8b 55 14             	mov    0x14(%ebp),%edx
80107ec1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ec4:	01 d0                	add    %edx,%eax
80107ec6:	8b 55 e8             	mov    -0x18(%ebp),%edx
80107ec9:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80107ecf:	ff 75 f0             	push   -0x10(%ebp)
80107ed2:	50                   	push   %eax
80107ed3:	52                   	push   %edx
80107ed4:	ff 75 10             	push   0x10(%ebp)
80107ed7:	e8 02 a0 ff ff       	call   80101ede <readi>
80107edc:	83 c4 10             	add    $0x10,%esp
80107edf:	39 45 f0             	cmp    %eax,-0x10(%ebp)
80107ee2:	74 07                	je     80107eeb <loaduvm+0xb3>
      return -1;
80107ee4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107ee9:	eb 18                	jmp    80107f03 <loaduvm+0xcb>
  for(i = 0; i < sz; i += PGSIZE){
80107eeb:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107ef2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ef5:	3b 45 18             	cmp    0x18(%ebp),%eax
80107ef8:	0f 82 65 ff ff ff    	jb     80107e63 <loaduvm+0x2b>
  }
  return 0;
80107efe:	b8 00 00 00 00       	mov    $0x0,%eax
}
80107f03:	c9                   	leave
80107f04:	c3                   	ret

80107f05 <allocuvm>:

// Allocate page tables and physical memory to grow process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
int
allocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
80107f05:	55                   	push   %ebp
80107f06:	89 e5                	mov    %esp,%ebp
80107f08:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  uint a;

  if(newsz >= KERNBASE)
80107f0b:	8b 45 10             	mov    0x10(%ebp),%eax
80107f0e:	85 c0                	test   %eax,%eax
80107f10:	79 0a                	jns    80107f1c <allocuvm+0x17>
    return 0;
80107f12:	b8 00 00 00 00       	mov    $0x0,%eax
80107f17:	e9 ec 00 00 00       	jmp    80108008 <allocuvm+0x103>
  if(newsz < oldsz)
80107f1c:	8b 45 10             	mov    0x10(%ebp),%eax
80107f1f:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107f22:	73 08                	jae    80107f2c <allocuvm+0x27>
    return oldsz;
80107f24:	8b 45 0c             	mov    0xc(%ebp),%eax
80107f27:	e9 dc 00 00 00       	jmp    80108008 <allocuvm+0x103>

  a = PGROUNDUP(oldsz);
80107f2c:	8b 45 0c             	mov    0xc(%ebp),%eax
80107f2f:	05 ff 0f 00 00       	add    $0xfff,%eax
80107f34:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107f39:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a < newsz; a += PGSIZE){
80107f3c:	e9 b8 00 00 00       	jmp    80107ff9 <allocuvm+0xf4>
    mem = kalloc();
80107f41:	e8 44 ad ff ff       	call   80102c8a <kalloc>
80107f46:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(mem == 0){
80107f49:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107f4d:	75 2e                	jne    80107f7d <allocuvm+0x78>
      cprintf("allocuvm out of memory\n");
80107f4f:	83 ec 0c             	sub    $0xc,%esp
80107f52:	68 ad ad 10 80       	push   $0x8010adad
80107f57:	e8 98 84 ff ff       	call   801003f4 <cprintf>
80107f5c:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80107f5f:	83 ec 04             	sub    $0x4,%esp
80107f62:	ff 75 0c             	push   0xc(%ebp)
80107f65:	ff 75 10             	push   0x10(%ebp)
80107f68:	ff 75 08             	push   0x8(%ebp)
80107f6b:	e8 9a 00 00 00       	call   8010800a <deallocuvm>
80107f70:	83 c4 10             	add    $0x10,%esp
      return 0;
80107f73:	b8 00 00 00 00       	mov    $0x0,%eax
80107f78:	e9 8b 00 00 00       	jmp    80108008 <allocuvm+0x103>
    }
    memset(mem, 0, PGSIZE);
80107f7d:	83 ec 04             	sub    $0x4,%esp
80107f80:	68 00 10 00 00       	push   $0x1000
80107f85:	6a 00                	push   $0x0
80107f87:	ff 75 f0             	push   -0x10(%ebp)
80107f8a:	e8 50 d1 ff ff       	call   801050df <memset>
80107f8f:	83 c4 10             	add    $0x10,%esp
    if(mappages(pgdir, (char*)a, PGSIZE, V2P(mem), PTE_W|PTE_U) < 0){
80107f92:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107f95:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80107f9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f9e:	83 ec 0c             	sub    $0xc,%esp
80107fa1:	6a 06                	push   $0x6
80107fa3:	52                   	push   %edx
80107fa4:	68 00 10 00 00       	push   $0x1000
80107fa9:	50                   	push   %eax
80107faa:	ff 75 08             	push   0x8(%ebp)
80107fad:	e8 c9 fa ff ff       	call   80107a7b <mappages>
80107fb2:	83 c4 20             	add    $0x20,%esp
80107fb5:	85 c0                	test   %eax,%eax
80107fb7:	79 39                	jns    80107ff2 <allocuvm+0xed>
      cprintf("allocuvm out of memory (2)\n");
80107fb9:	83 ec 0c             	sub    $0xc,%esp
80107fbc:	68 c5 ad 10 80       	push   $0x8010adc5
80107fc1:	e8 2e 84 ff ff       	call   801003f4 <cprintf>
80107fc6:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80107fc9:	83 ec 04             	sub    $0x4,%esp
80107fcc:	ff 75 0c             	push   0xc(%ebp)
80107fcf:	ff 75 10             	push   0x10(%ebp)
80107fd2:	ff 75 08             	push   0x8(%ebp)
80107fd5:	e8 30 00 00 00       	call   8010800a <deallocuvm>
80107fda:	83 c4 10             	add    $0x10,%esp
      kfree(mem);
80107fdd:	83 ec 0c             	sub    $0xc,%esp
80107fe0:	ff 75 f0             	push   -0x10(%ebp)
80107fe3:	e8 08 ac ff ff       	call   80102bf0 <kfree>
80107fe8:	83 c4 10             	add    $0x10,%esp
      return 0;
80107feb:	b8 00 00 00 00       	mov    $0x0,%eax
80107ff0:	eb 16                	jmp    80108008 <allocuvm+0x103>
  for(; a < newsz; a += PGSIZE){
80107ff2:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107ff9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ffc:	3b 45 10             	cmp    0x10(%ebp),%eax
80107fff:	0f 82 3c ff ff ff    	jb     80107f41 <allocuvm+0x3c>
    }
  }
  return newsz;
80108005:	8b 45 10             	mov    0x10(%ebp),%eax
}
80108008:	c9                   	leave
80108009:	c3                   	ret

8010800a <deallocuvm>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
int
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
8010800a:	55                   	push   %ebp
8010800b:	89 e5                	mov    %esp,%ebp
8010800d:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;
  uint a, pa;

  if(newsz >= oldsz)
80108010:	8b 45 10             	mov    0x10(%ebp),%eax
80108013:	3b 45 0c             	cmp    0xc(%ebp),%eax
80108016:	72 08                	jb     80108020 <deallocuvm+0x16>
    return oldsz;
80108018:	8b 45 0c             	mov    0xc(%ebp),%eax
8010801b:	e9 ac 00 00 00       	jmp    801080cc <deallocuvm+0xc2>

  a = PGROUNDUP(newsz);
80108020:	8b 45 10             	mov    0x10(%ebp),%eax
80108023:	05 ff 0f 00 00       	add    $0xfff,%eax
80108028:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010802d:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a  < oldsz; a += PGSIZE){
80108030:	e9 88 00 00 00       	jmp    801080bd <deallocuvm+0xb3>
    pte = walkpgdir(pgdir, (char*)a, 0);
80108035:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108038:	83 ec 04             	sub    $0x4,%esp
8010803b:	6a 00                	push   $0x0
8010803d:	50                   	push   %eax
8010803e:	ff 75 08             	push   0x8(%ebp)
80108041:	e8 9f f9 ff ff       	call   801079e5 <walkpgdir>
80108046:	83 c4 10             	add    $0x10,%esp
80108049:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(!pte)
8010804c:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108050:	75 16                	jne    80108068 <deallocuvm+0x5e>
      a = PGADDR(PDX(a) + 1, 0, 0) - PGSIZE;
80108052:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108055:	c1 e8 16             	shr    $0x16,%eax
80108058:	83 c0 01             	add    $0x1,%eax
8010805b:	c1 e0 16             	shl    $0x16,%eax
8010805e:	2d 00 10 00 00       	sub    $0x1000,%eax
80108063:	89 45 f4             	mov    %eax,-0xc(%ebp)
80108066:	eb 4e                	jmp    801080b6 <deallocuvm+0xac>
    else if((*pte & PTE_P) != 0){
80108068:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010806b:	8b 00                	mov    (%eax),%eax
8010806d:	83 e0 01             	and    $0x1,%eax
80108070:	85 c0                	test   %eax,%eax
80108072:	74 42                	je     801080b6 <deallocuvm+0xac>
      pa = PTE_ADDR(*pte);
80108074:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108077:	8b 00                	mov    (%eax),%eax
80108079:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010807e:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(pa == 0)
80108081:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80108085:	75 0d                	jne    80108094 <deallocuvm+0x8a>
        panic("kfree");
80108087:	83 ec 0c             	sub    $0xc,%esp
8010808a:	68 e1 ad 10 80       	push   $0x8010ade1
8010808f:	e8 15 85 ff ff       	call   801005a9 <panic>
      char *v = P2V(pa);
80108094:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108097:	05 00 00 00 80       	add    $0x80000000,%eax
8010809c:	89 45 e8             	mov    %eax,-0x18(%ebp)
      kfree(v);
8010809f:	83 ec 0c             	sub    $0xc,%esp
801080a2:	ff 75 e8             	push   -0x18(%ebp)
801080a5:	e8 46 ab ff ff       	call   80102bf0 <kfree>
801080aa:	83 c4 10             	add    $0x10,%esp
      *pte = 0;
801080ad:	8b 45 f0             	mov    -0x10(%ebp),%eax
801080b0:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; a  < oldsz; a += PGSIZE){
801080b6:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
801080bd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080c0:	3b 45 0c             	cmp    0xc(%ebp),%eax
801080c3:	0f 82 6c ff ff ff    	jb     80108035 <deallocuvm+0x2b>
    }
  }
  return newsz;
801080c9:	8b 45 10             	mov    0x10(%ebp),%eax
}
801080cc:	c9                   	leave
801080cd:	c3                   	ret

801080ce <freevm>:

// Free a page table and all the physical memory pages
// in the user part.
void
freevm(pde_t *pgdir)
{
801080ce:	55                   	push   %ebp
801080cf:	89 e5                	mov    %esp,%ebp
801080d1:	83 ec 18             	sub    $0x18,%esp
  uint i;

  if(pgdir == 0)
801080d4:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801080d8:	75 0d                	jne    801080e7 <freevm+0x19>
    panic("freevm: no pgdir");
801080da:	83 ec 0c             	sub    $0xc,%esp
801080dd:	68 e7 ad 10 80       	push   $0x8010ade7
801080e2:	e8 c2 84 ff ff       	call   801005a9 <panic>
  deallocuvm(pgdir, KERNBASE, 0);
801080e7:	83 ec 04             	sub    $0x4,%esp
801080ea:	6a 00                	push   $0x0
801080ec:	68 00 00 00 80       	push   $0x80000000
801080f1:	ff 75 08             	push   0x8(%ebp)
801080f4:	e8 11 ff ff ff       	call   8010800a <deallocuvm>
801080f9:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
801080fc:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108103:	eb 48                	jmp    8010814d <freevm+0x7f>
    if(pgdir[i] & PTE_P){
80108105:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108108:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
8010810f:	8b 45 08             	mov    0x8(%ebp),%eax
80108112:	01 d0                	add    %edx,%eax
80108114:	8b 00                	mov    (%eax),%eax
80108116:	83 e0 01             	and    $0x1,%eax
80108119:	85 c0                	test   %eax,%eax
8010811b:	74 2c                	je     80108149 <freevm+0x7b>
      char * v = P2V(PTE_ADDR(pgdir[i]));
8010811d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108120:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80108127:	8b 45 08             	mov    0x8(%ebp),%eax
8010812a:	01 d0                	add    %edx,%eax
8010812c:	8b 00                	mov    (%eax),%eax
8010812e:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108133:	05 00 00 00 80       	add    $0x80000000,%eax
80108138:	89 45 f0             	mov    %eax,-0x10(%ebp)
      kfree(v);
8010813b:	83 ec 0c             	sub    $0xc,%esp
8010813e:	ff 75 f0             	push   -0x10(%ebp)
80108141:	e8 aa aa ff ff       	call   80102bf0 <kfree>
80108146:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
80108149:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010814d:	81 7d f4 ff 03 00 00 	cmpl   $0x3ff,-0xc(%ebp)
80108154:	76 af                	jbe    80108105 <freevm+0x37>
    }
  }
  kfree((char*)pgdir);
80108156:	83 ec 0c             	sub    $0xc,%esp
80108159:	ff 75 08             	push   0x8(%ebp)
8010815c:	e8 8f aa ff ff       	call   80102bf0 <kfree>
80108161:	83 c4 10             	add    $0x10,%esp
}
80108164:	90                   	nop
80108165:	c9                   	leave
80108166:	c3                   	ret

80108167 <clearpteu>:

// Clear PTE_U on a page. Used to create an inaccessible
// page beneath the user stack.
void
clearpteu(pde_t *pgdir, char *uva)
{
80108167:	55                   	push   %ebp
80108168:	89 e5                	mov    %esp,%ebp
8010816a:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
8010816d:	83 ec 04             	sub    $0x4,%esp
80108170:	6a 00                	push   $0x0
80108172:	ff 75 0c             	push   0xc(%ebp)
80108175:	ff 75 08             	push   0x8(%ebp)
80108178:	e8 68 f8 ff ff       	call   801079e5 <walkpgdir>
8010817d:	83 c4 10             	add    $0x10,%esp
80108180:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(pte == 0)
80108183:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80108187:	75 0d                	jne    80108196 <clearpteu+0x2f>
    panic("clearpteu");
80108189:	83 ec 0c             	sub    $0xc,%esp
8010818c:	68 f8 ad 10 80       	push   $0x8010adf8
80108191:	e8 13 84 ff ff       	call   801005a9 <panic>
  *pte &= ~PTE_U;
80108196:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108199:	8b 00                	mov    (%eax),%eax
8010819b:	83 e0 fb             	and    $0xfffffffb,%eax
8010819e:	89 c2                	mov    %eax,%edx
801081a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801081a3:	89 10                	mov    %edx,(%eax)
}
801081a5:	90                   	nop
801081a6:	c9                   	leave
801081a7:	c3                   	ret

801081a8 <copyuvm>:

// Given a parent process's page table, create a copy
// of it for a child.
pde_t*
copyuvm(pde_t *pgdir, uint sz)
{
801081a8:	55                   	push   %ebp
801081a9:	89 e5                	mov    %esp,%ebp
801081ab:	83 ec 28             	sub    $0x28,%esp
  pde_t *d;
  pte_t *pte;
  uint pa, i, flags;
  char *mem;

  if((d = setupkvm()) == 0)
801081ae:	e8 58 f9 ff ff       	call   80107b0b <setupkvm>
801081b3:	89 45 f0             	mov    %eax,-0x10(%ebp)
801081b6:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801081ba:	75 0a                	jne    801081c6 <copyuvm+0x1e>
    return 0;
801081bc:	b8 00 00 00 00       	mov    $0x0,%eax
801081c1:	e9 eb 00 00 00       	jmp    801082b1 <copyuvm+0x109>
  for(i = 0; i < sz; i += PGSIZE){
801081c6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801081cd:	e9 b7 00 00 00       	jmp    80108289 <copyuvm+0xe1>
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
801081d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801081d5:	83 ec 04             	sub    $0x4,%esp
801081d8:	6a 00                	push   $0x0
801081da:	50                   	push   %eax
801081db:	ff 75 08             	push   0x8(%ebp)
801081de:	e8 02 f8 ff ff       	call   801079e5 <walkpgdir>
801081e3:	83 c4 10             	add    $0x10,%esp
801081e6:	89 45 ec             	mov    %eax,-0x14(%ebp)
801081e9:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
801081ed:	75 0d                	jne    801081fc <copyuvm+0x54>
      panic("copyuvm: pte should exist");
801081ef:	83 ec 0c             	sub    $0xc,%esp
801081f2:	68 02 ae 10 80       	push   $0x8010ae02
801081f7:	e8 ad 83 ff ff       	call   801005a9 <panic>
    if(!(*pte & PTE_P))
801081fc:	8b 45 ec             	mov    -0x14(%ebp),%eax
801081ff:	8b 00                	mov    (%eax),%eax
80108201:	83 e0 01             	and    $0x1,%eax
80108204:	85 c0                	test   %eax,%eax
80108206:	75 0d                	jne    80108215 <copyuvm+0x6d>
      panic("copyuvm: page not present");
80108208:	83 ec 0c             	sub    $0xc,%esp
8010820b:	68 1c ae 10 80       	push   $0x8010ae1c
80108210:	e8 94 83 ff ff       	call   801005a9 <panic>
    pa = PTE_ADDR(*pte);
80108215:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108218:	8b 00                	mov    (%eax),%eax
8010821a:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010821f:	89 45 e8             	mov    %eax,-0x18(%ebp)
    flags = PTE_FLAGS(*pte);
80108222:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108225:	8b 00                	mov    (%eax),%eax
80108227:	25 ff 0f 00 00       	and    $0xfff,%eax
8010822c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if((mem = kalloc()) == 0)
8010822f:	e8 56 aa ff ff       	call   80102c8a <kalloc>
80108234:	89 45 e0             	mov    %eax,-0x20(%ebp)
80108237:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
8010823b:	74 5d                	je     8010829a <copyuvm+0xf2>
      goto bad;
    memmove(mem, (char*)P2V(pa), PGSIZE);
8010823d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108240:	05 00 00 00 80       	add    $0x80000000,%eax
80108245:	83 ec 04             	sub    $0x4,%esp
80108248:	68 00 10 00 00       	push   $0x1000
8010824d:	50                   	push   %eax
8010824e:	ff 75 e0             	push   -0x20(%ebp)
80108251:	e8 48 cf ff ff       	call   8010519e <memmove>
80108256:	83 c4 10             	add    $0x10,%esp
    if(mappages(d, (void*)i, PGSIZE, V2P(mem), flags) < 0)
80108259:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010825c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010825f:	8d 88 00 00 00 80    	lea    -0x80000000(%eax),%ecx
80108265:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108268:	83 ec 0c             	sub    $0xc,%esp
8010826b:	52                   	push   %edx
8010826c:	51                   	push   %ecx
8010826d:	68 00 10 00 00       	push   $0x1000
80108272:	50                   	push   %eax
80108273:	ff 75 f0             	push   -0x10(%ebp)
80108276:	e8 00 f8 ff ff       	call   80107a7b <mappages>
8010827b:	83 c4 20             	add    $0x20,%esp
8010827e:	85 c0                	test   %eax,%eax
80108280:	78 1b                	js     8010829d <copyuvm+0xf5>
  for(i = 0; i < sz; i += PGSIZE){
80108282:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80108289:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010828c:	3b 45 0c             	cmp    0xc(%ebp),%eax
8010828f:	0f 82 3d ff ff ff    	jb     801081d2 <copyuvm+0x2a>
      goto bad;
  }
  return d;
80108295:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108298:	eb 17                	jmp    801082b1 <copyuvm+0x109>
      goto bad;
8010829a:	90                   	nop
8010829b:	eb 01                	jmp    8010829e <copyuvm+0xf6>
      goto bad;
8010829d:	90                   	nop

bad:
  freevm(d);
8010829e:	83 ec 0c             	sub    $0xc,%esp
801082a1:	ff 75 f0             	push   -0x10(%ebp)
801082a4:	e8 25 fe ff ff       	call   801080ce <freevm>
801082a9:	83 c4 10             	add    $0x10,%esp
  return 0;
801082ac:	b8 00 00 00 00       	mov    $0x0,%eax
}
801082b1:	c9                   	leave
801082b2:	c3                   	ret

801082b3 <uva2ka>:

//PAGEBREAK!
// Map user virtual address to kernel address.
char*
uva2ka(pde_t *pgdir, char *uva)
{
801082b3:	55                   	push   %ebp
801082b4:	89 e5                	mov    %esp,%ebp
801082b6:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
801082b9:	83 ec 04             	sub    $0x4,%esp
801082bc:	6a 00                	push   $0x0
801082be:	ff 75 0c             	push   0xc(%ebp)
801082c1:	ff 75 08             	push   0x8(%ebp)
801082c4:	e8 1c f7 ff ff       	call   801079e5 <walkpgdir>
801082c9:	83 c4 10             	add    $0x10,%esp
801082cc:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((*pte & PTE_P) == 0)
801082cf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801082d2:	8b 00                	mov    (%eax),%eax
801082d4:	83 e0 01             	and    $0x1,%eax
801082d7:	85 c0                	test   %eax,%eax
801082d9:	75 07                	jne    801082e2 <uva2ka+0x2f>
    return 0;
801082db:	b8 00 00 00 00       	mov    $0x0,%eax
801082e0:	eb 22                	jmp    80108304 <uva2ka+0x51>
  if((*pte & PTE_U) == 0)
801082e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801082e5:	8b 00                	mov    (%eax),%eax
801082e7:	83 e0 04             	and    $0x4,%eax
801082ea:	85 c0                	test   %eax,%eax
801082ec:	75 07                	jne    801082f5 <uva2ka+0x42>
    return 0;
801082ee:	b8 00 00 00 00       	mov    $0x0,%eax
801082f3:	eb 0f                	jmp    80108304 <uva2ka+0x51>
  return (char*)P2V(PTE_ADDR(*pte));
801082f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801082f8:	8b 00                	mov    (%eax),%eax
801082fa:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801082ff:	05 00 00 00 80       	add    $0x80000000,%eax
}
80108304:	c9                   	leave
80108305:	c3                   	ret

80108306 <copyout>:
// Copy len bytes from p to user address va in page table pgdir.
// Most useful when pgdir is not the current page table.
// uva2ka ensures this only works for PTE_U pages.
int
copyout(pde_t *pgdir, uint va, void *p, uint len)
{
80108306:	55                   	push   %ebp
80108307:	89 e5                	mov    %esp,%ebp
80108309:	83 ec 18             	sub    $0x18,%esp
  char *buf, *pa0;
  uint n, va0;

  buf = (char*)p;
8010830c:	8b 45 10             	mov    0x10(%ebp),%eax
8010830f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(len > 0){
80108312:	eb 7f                	jmp    80108393 <copyout+0x8d>
    va0 = (uint)PGROUNDDOWN(va);
80108314:	8b 45 0c             	mov    0xc(%ebp),%eax
80108317:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010831c:	89 45 ec             	mov    %eax,-0x14(%ebp)
    pa0 = uva2ka(pgdir, (char*)va0);
8010831f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108322:	83 ec 08             	sub    $0x8,%esp
80108325:	50                   	push   %eax
80108326:	ff 75 08             	push   0x8(%ebp)
80108329:	e8 85 ff ff ff       	call   801082b3 <uva2ka>
8010832e:	83 c4 10             	add    $0x10,%esp
80108331:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(pa0 == 0)
80108334:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80108338:	75 07                	jne    80108341 <copyout+0x3b>
      return -1;
8010833a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010833f:	eb 61                	jmp    801083a2 <copyout+0x9c>
    n = PGSIZE - (va - va0);
80108341:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108344:	2b 45 0c             	sub    0xc(%ebp),%eax
80108347:	05 00 10 00 00       	add    $0x1000,%eax
8010834c:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(n > len)
8010834f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108352:	39 45 14             	cmp    %eax,0x14(%ebp)
80108355:	73 06                	jae    8010835d <copyout+0x57>
      n = len;
80108357:	8b 45 14             	mov    0x14(%ebp),%eax
8010835a:	89 45 f0             	mov    %eax,-0x10(%ebp)
    memmove(pa0 + (va - va0), buf, n);
8010835d:	8b 45 0c             	mov    0xc(%ebp),%eax
80108360:	2b 45 ec             	sub    -0x14(%ebp),%eax
80108363:	89 c2                	mov    %eax,%edx
80108365:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108368:	01 d0                	add    %edx,%eax
8010836a:	83 ec 04             	sub    $0x4,%esp
8010836d:	ff 75 f0             	push   -0x10(%ebp)
80108370:	ff 75 f4             	push   -0xc(%ebp)
80108373:	50                   	push   %eax
80108374:	e8 25 ce ff ff       	call   8010519e <memmove>
80108379:	83 c4 10             	add    $0x10,%esp
    len -= n;
8010837c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010837f:	29 45 14             	sub    %eax,0x14(%ebp)
    buf += n;
80108382:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108385:	01 45 f4             	add    %eax,-0xc(%ebp)
    va = va0 + PGSIZE;
80108388:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010838b:	05 00 10 00 00       	add    $0x1000,%eax
80108390:	89 45 0c             	mov    %eax,0xc(%ebp)
  while(len > 0){
80108393:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
80108397:	0f 85 77 ff ff ff    	jne    80108314 <copyout+0xe>
  }
  return 0;
8010839d:	b8 00 00 00 00       	mov    $0x0,%eax
}
801083a2:	c9                   	leave
801083a3:	c3                   	ret

801083a4 <mpinit_uefi>:

struct cpu cpus[NCPU];
int ncpu;
uchar ioapicid;
void mpinit_uefi(void)
{
801083a4:	55                   	push   %ebp
801083a5:	89 e5                	mov    %esp,%ebp
801083a7:	83 ec 20             	sub    $0x20,%esp
  struct boot_param *boot_param = (struct boot_param *)P2V_WO(BOOTPARAM);
801083aa:	c7 45 f8 00 00 05 80 	movl   $0x80050000,-0x8(%ebp)
  struct uefi_madt *madt = (struct uefi_madt*)(P2V_WO(boot_param->madt_addr));
801083b1:	8b 45 f8             	mov    -0x8(%ebp),%eax
801083b4:	8b 40 08             	mov    0x8(%eax),%eax
801083b7:	05 00 00 00 80       	add    $0x80000000,%eax
801083bc:	89 45 f4             	mov    %eax,-0xc(%ebp)

  uint i=sizeof(struct uefi_madt);
801083bf:	c7 45 fc 2c 00 00 00 	movl   $0x2c,-0x4(%ebp)
  struct uefi_lapic *lapic_entry;
  struct uefi_ioapic *ioapic;
  struct uefi_iso *iso;
  struct uefi_non_maskable_intr *non_mask_intr; 
  
  lapic = (uint *)(madt->lapic_addr);
801083c6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801083c9:	8b 40 24             	mov    0x24(%eax),%eax
801083cc:	a3 40 71 11 80       	mov    %eax,0x80117140
  ncpu = 0;
801083d1:	c7 05 80 9f 11 80 00 	movl   $0x0,0x80119f80
801083d8:	00 00 00 

  while(i<madt->len){
801083db:	e9 bd 00 00 00       	jmp    8010849d <mpinit_uefi+0xf9>
    uchar *entry_type = ((uchar *)madt)+i;
801083e0:	8b 55 f4             	mov    -0xc(%ebp),%edx
801083e3:	8b 45 fc             	mov    -0x4(%ebp),%eax
801083e6:	01 d0                	add    %edx,%eax
801083e8:	89 45 f0             	mov    %eax,-0x10(%ebp)
    switch(*entry_type){
801083eb:	8b 45 f0             	mov    -0x10(%ebp),%eax
801083ee:	0f b6 00             	movzbl (%eax),%eax
801083f1:	0f b6 c0             	movzbl %al,%eax
801083f4:	83 f8 05             	cmp    $0x5,%eax
801083f7:	0f 87 a0 00 00 00    	ja     8010849d <mpinit_uefi+0xf9>
801083fd:	8b 04 85 38 ae 10 80 	mov    -0x7fef51c8(,%eax,4),%eax
80108404:	ff e0                	jmp    *%eax
      case 0:
        lapic_entry = (struct uefi_lapic *)entry_type;
80108406:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108409:	89 45 e0             	mov    %eax,-0x20(%ebp)
        if(ncpu < NCPU) {
8010840c:	a1 80 9f 11 80       	mov    0x80119f80,%eax
80108411:	83 f8 03             	cmp    $0x3,%eax
80108414:	7f 28                	jg     8010843e <mpinit_uefi+0x9a>
          cpus[ncpu].apicid = lapic_entry->lapic_id;
80108416:	8b 15 80 9f 11 80    	mov    0x80119f80,%edx
8010841c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010841f:	0f b6 40 03          	movzbl 0x3(%eax),%eax
80108423:	69 d2 b0 00 00 00    	imul   $0xb0,%edx,%edx
80108429:	81 c2 c0 9c 11 80    	add    $0x80119cc0,%edx
8010842f:	88 02                	mov    %al,(%edx)
          ncpu++;
80108431:	a1 80 9f 11 80       	mov    0x80119f80,%eax
80108436:	83 c0 01             	add    $0x1,%eax
80108439:	a3 80 9f 11 80       	mov    %eax,0x80119f80
        }
        i += lapic_entry->record_len;
8010843e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108441:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108445:	0f b6 c0             	movzbl %al,%eax
80108448:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
8010844b:	eb 50                	jmp    8010849d <mpinit_uefi+0xf9>

      case 1:
        ioapic = (struct uefi_ioapic *)entry_type;
8010844d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108450:	89 45 e4             	mov    %eax,-0x1c(%ebp)
        ioapicid = ioapic->ioapic_id;
80108453:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108456:	0f b6 40 02          	movzbl 0x2(%eax),%eax
8010845a:	a2 84 9f 11 80       	mov    %al,0x80119f84
        i += ioapic->record_len;
8010845f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108462:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108466:	0f b6 c0             	movzbl %al,%eax
80108469:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
8010846c:	eb 2f                	jmp    8010849d <mpinit_uefi+0xf9>

      case 2:
        iso = (struct uefi_iso *)entry_type;
8010846e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108471:	89 45 e8             	mov    %eax,-0x18(%ebp)
        i += iso->record_len;
80108474:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108477:	0f b6 40 01          	movzbl 0x1(%eax),%eax
8010847b:	0f b6 c0             	movzbl %al,%eax
8010847e:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
80108481:	eb 1a                	jmp    8010849d <mpinit_uefi+0xf9>

      case 4:
        non_mask_intr = (struct uefi_non_maskable_intr *)entry_type;
80108483:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108486:	89 45 ec             	mov    %eax,-0x14(%ebp)
        i += non_mask_intr->record_len;
80108489:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010848c:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108490:	0f b6 c0             	movzbl %al,%eax
80108493:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
80108496:	eb 05                	jmp    8010849d <mpinit_uefi+0xf9>

      case 5:
        i = i + 0xC;
80108498:	83 45 fc 0c          	addl   $0xc,-0x4(%ebp)
        break;
8010849c:	90                   	nop
  while(i<madt->len){
8010849d:	8b 45 f4             	mov    -0xc(%ebp),%eax
801084a0:	8b 40 04             	mov    0x4(%eax),%eax
801084a3:	39 45 fc             	cmp    %eax,-0x4(%ebp)
801084a6:	0f 82 34 ff ff ff    	jb     801083e0 <mpinit_uefi+0x3c>
    }
  }

}
801084ac:	90                   	nop
801084ad:	90                   	nop
801084ae:	c9                   	leave
801084af:	c3                   	ret

801084b0 <inb>:
{
801084b0:	55                   	push   %ebp
801084b1:	89 e5                	mov    %esp,%ebp
801084b3:	83 ec 14             	sub    $0x14,%esp
801084b6:	8b 45 08             	mov    0x8(%ebp),%eax
801084b9:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801084bd:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
801084c1:	89 c2                	mov    %eax,%edx
801084c3:	ec                   	in     (%dx),%al
801084c4:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
801084c7:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
801084cb:	c9                   	leave
801084cc:	c3                   	ret

801084cd <outb>:
{
801084cd:	55                   	push   %ebp
801084ce:	89 e5                	mov    %esp,%ebp
801084d0:	83 ec 08             	sub    $0x8,%esp
801084d3:	8b 55 08             	mov    0x8(%ebp),%edx
801084d6:	8b 45 0c             	mov    0xc(%ebp),%eax
801084d9:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
801084dd:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801084e0:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801084e4:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801084e8:	ee                   	out    %al,(%dx)
}
801084e9:	90                   	nop
801084ea:	c9                   	leave
801084eb:	c3                   	ret

801084ec <uart_debug>:
#include "proc.h"
#include "x86.h"

#define COM1    0x3f8

void uart_debug(char p){
801084ec:	55                   	push   %ebp
801084ed:	89 e5                	mov    %esp,%ebp
801084ef:	83 ec 28             	sub    $0x28,%esp
801084f2:	8b 45 08             	mov    0x8(%ebp),%eax
801084f5:	88 45 e4             	mov    %al,-0x1c(%ebp)
    // Turn off the FIFO
  outb(COM1+2, 0);
801084f8:	6a 00                	push   $0x0
801084fa:	68 fa 03 00 00       	push   $0x3fa
801084ff:	e8 c9 ff ff ff       	call   801084cd <outb>
80108504:	83 c4 08             	add    $0x8,%esp

  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
80108507:	68 80 00 00 00       	push   $0x80
8010850c:	68 fb 03 00 00       	push   $0x3fb
80108511:	e8 b7 ff ff ff       	call   801084cd <outb>
80108516:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
80108519:	6a 0c                	push   $0xc
8010851b:	68 f8 03 00 00       	push   $0x3f8
80108520:	e8 a8 ff ff ff       	call   801084cd <outb>
80108525:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
80108528:	6a 00                	push   $0x0
8010852a:	68 f9 03 00 00       	push   $0x3f9
8010852f:	e8 99 ff ff ff       	call   801084cd <outb>
80108534:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
80108537:	6a 03                	push   $0x3
80108539:	68 fb 03 00 00       	push   $0x3fb
8010853e:	e8 8a ff ff ff       	call   801084cd <outb>
80108543:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
80108546:	6a 00                	push   $0x0
80108548:	68 fc 03 00 00       	push   $0x3fc
8010854d:	e8 7b ff ff ff       	call   801084cd <outb>
80108552:	83 c4 08             	add    $0x8,%esp

  for(int i=0;i<128 && !(inb(COM1+5) & 0x20); i++) microdelay(10);
80108555:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010855c:	eb 11                	jmp    8010856f <uart_debug+0x83>
8010855e:	83 ec 0c             	sub    $0xc,%esp
80108561:	6a 0a                	push   $0xa
80108563:	e8 b3 aa ff ff       	call   8010301b <microdelay>
80108568:	83 c4 10             	add    $0x10,%esp
8010856b:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010856f:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
80108573:	7f 1a                	jg     8010858f <uart_debug+0xa3>
80108575:	83 ec 0c             	sub    $0xc,%esp
80108578:	68 fd 03 00 00       	push   $0x3fd
8010857d:	e8 2e ff ff ff       	call   801084b0 <inb>
80108582:	83 c4 10             	add    $0x10,%esp
80108585:	0f b6 c0             	movzbl %al,%eax
80108588:	83 e0 20             	and    $0x20,%eax
8010858b:	85 c0                	test   %eax,%eax
8010858d:	74 cf                	je     8010855e <uart_debug+0x72>
  outb(COM1+0, p);
8010858f:	0f b6 45 e4          	movzbl -0x1c(%ebp),%eax
80108593:	0f b6 c0             	movzbl %al,%eax
80108596:	83 ec 08             	sub    $0x8,%esp
80108599:	50                   	push   %eax
8010859a:	68 f8 03 00 00       	push   $0x3f8
8010859f:	e8 29 ff ff ff       	call   801084cd <outb>
801085a4:	83 c4 10             	add    $0x10,%esp
}
801085a7:	90                   	nop
801085a8:	c9                   	leave
801085a9:	c3                   	ret

801085aa <uart_debugs>:

void uart_debugs(char *p){
801085aa:	55                   	push   %ebp
801085ab:	89 e5                	mov    %esp,%ebp
801085ad:	83 ec 08             	sub    $0x8,%esp
  while(*p){
801085b0:	eb 1b                	jmp    801085cd <uart_debugs+0x23>
    uart_debug(*p++);
801085b2:	8b 45 08             	mov    0x8(%ebp),%eax
801085b5:	8d 50 01             	lea    0x1(%eax),%edx
801085b8:	89 55 08             	mov    %edx,0x8(%ebp)
801085bb:	0f b6 00             	movzbl (%eax),%eax
801085be:	0f be c0             	movsbl %al,%eax
801085c1:	83 ec 0c             	sub    $0xc,%esp
801085c4:	50                   	push   %eax
801085c5:	e8 22 ff ff ff       	call   801084ec <uart_debug>
801085ca:	83 c4 10             	add    $0x10,%esp
  while(*p){
801085cd:	8b 45 08             	mov    0x8(%ebp),%eax
801085d0:	0f b6 00             	movzbl (%eax),%eax
801085d3:	84 c0                	test   %al,%al
801085d5:	75 db                	jne    801085b2 <uart_debugs+0x8>
  }
}
801085d7:	90                   	nop
801085d8:	90                   	nop
801085d9:	c9                   	leave
801085da:	c3                   	ret

801085db <graphic_init>:
 * i%4 = 2 : red
 * i%4 = 3 : black
 */

struct gpu gpu;
void graphic_init(){
801085db:	55                   	push   %ebp
801085dc:	89 e5                	mov    %esp,%ebp
801085de:	83 ec 10             	sub    $0x10,%esp
  struct boot_param *boot_param = (struct boot_param *)P2V_WO(BOOTPARAM);
801085e1:	c7 45 fc 00 00 05 80 	movl   $0x80050000,-0x4(%ebp)
  gpu.pvram_addr = boot_param->graphic_config.frame_base;
801085e8:	8b 45 fc             	mov    -0x4(%ebp),%eax
801085eb:	8b 50 14             	mov    0x14(%eax),%edx
801085ee:	8b 40 10             	mov    0x10(%eax),%eax
801085f1:	a3 88 9f 11 80       	mov    %eax,0x80119f88
  gpu.vram_size = boot_param->graphic_config.frame_size;
801085f6:	8b 45 fc             	mov    -0x4(%ebp),%eax
801085f9:	8b 50 1c             	mov    0x1c(%eax),%edx
801085fc:	8b 40 18             	mov    0x18(%eax),%eax
801085ff:	a3 90 9f 11 80       	mov    %eax,0x80119f90
  gpu.vvram_addr = DEVSPACE - gpu.vram_size;
80108604:	a1 90 9f 11 80       	mov    0x80119f90,%eax
80108609:	ba 00 00 00 fe       	mov    $0xfe000000,%edx
8010860e:	29 c2                	sub    %eax,%edx
80108610:	89 15 8c 9f 11 80    	mov    %edx,0x80119f8c
  gpu.horizontal_resolution = (uint)(boot_param->graphic_config.horizontal_resolution & 0xFFFFFFFF);
80108616:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108619:	8b 50 24             	mov    0x24(%eax),%edx
8010861c:	8b 40 20             	mov    0x20(%eax),%eax
8010861f:	a3 94 9f 11 80       	mov    %eax,0x80119f94
  gpu.vertical_resolution = (uint)(boot_param->graphic_config.vertical_resolution & 0xFFFFFFFF);
80108624:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108627:	8b 50 2c             	mov    0x2c(%eax),%edx
8010862a:	8b 40 28             	mov    0x28(%eax),%eax
8010862d:	a3 98 9f 11 80       	mov    %eax,0x80119f98
  gpu.pixels_per_line = (uint)(boot_param->graphic_config.pixels_per_line & 0xFFFFFFFF);
80108632:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108635:	8b 50 34             	mov    0x34(%eax),%edx
80108638:	8b 40 30             	mov    0x30(%eax),%eax
8010863b:	a3 9c 9f 11 80       	mov    %eax,0x80119f9c
}
80108640:	90                   	nop
80108641:	c9                   	leave
80108642:	c3                   	ret

80108643 <graphic_draw_pixel>:

void graphic_draw_pixel(int x,int y,struct graphic_pixel * buffer){
80108643:	55                   	push   %ebp
80108644:	89 e5                	mov    %esp,%ebp
80108646:	83 ec 10             	sub    $0x10,%esp
  int pixel_addr = (sizeof(struct graphic_pixel))*(y*gpu.pixels_per_line + x);
80108649:	8b 15 9c 9f 11 80    	mov    0x80119f9c,%edx
8010864f:	8b 45 0c             	mov    0xc(%ebp),%eax
80108652:	0f af d0             	imul   %eax,%edx
80108655:	8b 45 08             	mov    0x8(%ebp),%eax
80108658:	01 d0                	add    %edx,%eax
8010865a:	c1 e0 02             	shl    $0x2,%eax
8010865d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  struct graphic_pixel *pixel = (struct graphic_pixel *)(gpu.vvram_addr + pixel_addr);
80108660:	8b 15 8c 9f 11 80    	mov    0x80119f8c,%edx
80108666:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108669:	01 d0                	add    %edx,%eax
8010866b:	89 45 f8             	mov    %eax,-0x8(%ebp)
  pixel->blue = buffer->blue;
8010866e:	8b 45 10             	mov    0x10(%ebp),%eax
80108671:	0f b6 10             	movzbl (%eax),%edx
80108674:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108677:	88 10                	mov    %dl,(%eax)
  pixel->green = buffer->green;
80108679:	8b 45 10             	mov    0x10(%ebp),%eax
8010867c:	0f b6 50 01          	movzbl 0x1(%eax),%edx
80108680:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108683:	88 50 01             	mov    %dl,0x1(%eax)
  pixel->red = buffer->red;
80108686:	8b 45 10             	mov    0x10(%ebp),%eax
80108689:	0f b6 50 02          	movzbl 0x2(%eax),%edx
8010868d:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108690:	88 50 02             	mov    %dl,0x2(%eax)
}
80108693:	90                   	nop
80108694:	c9                   	leave
80108695:	c3                   	ret

80108696 <graphic_scroll_up>:

void graphic_scroll_up(int height){
80108696:	55                   	push   %ebp
80108697:	89 e5                	mov    %esp,%ebp
80108699:	83 ec 18             	sub    $0x18,%esp
  int addr_diff = (sizeof(struct graphic_pixel))*gpu.pixels_per_line*height;
8010869c:	8b 15 9c 9f 11 80    	mov    0x80119f9c,%edx
801086a2:	8b 45 08             	mov    0x8(%ebp),%eax
801086a5:	0f af c2             	imul   %edx,%eax
801086a8:	c1 e0 02             	shl    $0x2,%eax
801086ab:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memmove((unsigned int *)gpu.vvram_addr,(unsigned int *)(gpu.vvram_addr + addr_diff),gpu.vram_size - addr_diff);
801086ae:	8b 15 90 9f 11 80    	mov    0x80119f90,%edx
801086b4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801086b7:	29 c2                	sub    %eax,%edx
801086b9:	8b 0d 8c 9f 11 80    	mov    0x80119f8c,%ecx
801086bf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801086c2:	01 c8                	add    %ecx,%eax
801086c4:	89 c1                	mov    %eax,%ecx
801086c6:	a1 8c 9f 11 80       	mov    0x80119f8c,%eax
801086cb:	83 ec 04             	sub    $0x4,%esp
801086ce:	52                   	push   %edx
801086cf:	51                   	push   %ecx
801086d0:	50                   	push   %eax
801086d1:	e8 c8 ca ff ff       	call   8010519e <memmove>
801086d6:	83 c4 10             	add    $0x10,%esp
  memset((unsigned int *)(gpu.vvram_addr + gpu.vram_size - addr_diff),0,addr_diff);
801086d9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801086dc:	8b 0d 8c 9f 11 80    	mov    0x80119f8c,%ecx
801086e2:	8b 15 90 9f 11 80    	mov    0x80119f90,%edx
801086e8:	01 d1                	add    %edx,%ecx
801086ea:	8b 55 f4             	mov    -0xc(%ebp),%edx
801086ed:	29 d1                	sub    %edx,%ecx
801086ef:	89 ca                	mov    %ecx,%edx
801086f1:	83 ec 04             	sub    $0x4,%esp
801086f4:	50                   	push   %eax
801086f5:	6a 00                	push   $0x0
801086f7:	52                   	push   %edx
801086f8:	e8 e2 c9 ff ff       	call   801050df <memset>
801086fd:	83 c4 10             	add    $0x10,%esp
}
80108700:	90                   	nop
80108701:	c9                   	leave
80108702:	c3                   	ret

80108703 <font_render>:
#include "font.h"


struct graphic_pixel black_pixel = {0x0,0x0,0x0,0x0};
struct graphic_pixel white_pixel = {0xFF,0xFF,0xFF,0x0};
void font_render(int x,int y,int index){
80108703:	55                   	push   %ebp
80108704:	89 e5                	mov    %esp,%ebp
80108706:	53                   	push   %ebx
80108707:	83 ec 14             	sub    $0x14,%esp
  int bin;
  for(int i=0;i<30;i++){
8010870a:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108711:	e9 b1 00 00 00       	jmp    801087c7 <font_render+0xc4>
    for(int j=14;j>-1;j--){
80108716:	c7 45 f0 0e 00 00 00 	movl   $0xe,-0x10(%ebp)
8010871d:	e9 97 00 00 00       	jmp    801087b9 <font_render+0xb6>
      bin = (font_bin[index-0x20][i])&(1 << j);
80108722:	8b 45 10             	mov    0x10(%ebp),%eax
80108725:	83 e8 20             	sub    $0x20,%eax
80108728:	6b d0 1e             	imul   $0x1e,%eax,%edx
8010872b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010872e:	01 d0                	add    %edx,%eax
80108730:	0f b7 84 00 60 ae 10 	movzwl -0x7fef51a0(%eax,%eax,1),%eax
80108737:	80 
80108738:	0f b7 d0             	movzwl %ax,%edx
8010873b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010873e:	bb 01 00 00 00       	mov    $0x1,%ebx
80108743:	89 c1                	mov    %eax,%ecx
80108745:	d3 e3                	shl    %cl,%ebx
80108747:	89 d8                	mov    %ebx,%eax
80108749:	21 d0                	and    %edx,%eax
8010874b:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(bin == (1 << j)){
8010874e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108751:	ba 01 00 00 00       	mov    $0x1,%edx
80108756:	89 c1                	mov    %eax,%ecx
80108758:	d3 e2                	shl    %cl,%edx
8010875a:	89 d0                	mov    %edx,%eax
8010875c:	39 45 ec             	cmp    %eax,-0x14(%ebp)
8010875f:	75 2b                	jne    8010878c <font_render+0x89>
        graphic_draw_pixel(x+(14-j),y+i,&white_pixel);
80108761:	8b 55 0c             	mov    0xc(%ebp),%edx
80108764:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108767:	01 c2                	add    %eax,%edx
80108769:	b8 0e 00 00 00       	mov    $0xe,%eax
8010876e:	2b 45 f0             	sub    -0x10(%ebp),%eax
80108771:	89 c1                	mov    %eax,%ecx
80108773:	8b 45 08             	mov    0x8(%ebp),%eax
80108776:	01 c8                	add    %ecx,%eax
80108778:	83 ec 04             	sub    $0x4,%esp
8010877b:	68 00 f5 10 80       	push   $0x8010f500
80108780:	52                   	push   %edx
80108781:	50                   	push   %eax
80108782:	e8 bc fe ff ff       	call   80108643 <graphic_draw_pixel>
80108787:	83 c4 10             	add    $0x10,%esp
8010878a:	eb 29                	jmp    801087b5 <font_render+0xb2>
      } else {
        graphic_draw_pixel(x+(14-j),y+i,&black_pixel);
8010878c:	8b 55 0c             	mov    0xc(%ebp),%edx
8010878f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108792:	01 c2                	add    %eax,%edx
80108794:	b8 0e 00 00 00       	mov    $0xe,%eax
80108799:	2b 45 f0             	sub    -0x10(%ebp),%eax
8010879c:	89 c1                	mov    %eax,%ecx
8010879e:	8b 45 08             	mov    0x8(%ebp),%eax
801087a1:	01 c8                	add    %ecx,%eax
801087a3:	83 ec 04             	sub    $0x4,%esp
801087a6:	68 a0 9f 11 80       	push   $0x80119fa0
801087ab:	52                   	push   %edx
801087ac:	50                   	push   %eax
801087ad:	e8 91 fe ff ff       	call   80108643 <graphic_draw_pixel>
801087b2:	83 c4 10             	add    $0x10,%esp
    for(int j=14;j>-1;j--){
801087b5:	83 6d f0 01          	subl   $0x1,-0x10(%ebp)
801087b9:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801087bd:	0f 89 5f ff ff ff    	jns    80108722 <font_render+0x1f>
  for(int i=0;i<30;i++){
801087c3:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801087c7:	83 7d f4 1d          	cmpl   $0x1d,-0xc(%ebp)
801087cb:	0f 8e 45 ff ff ff    	jle    80108716 <font_render+0x13>
      }
    }
  }
}
801087d1:	90                   	nop
801087d2:	90                   	nop
801087d3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801087d6:	c9                   	leave
801087d7:	c3                   	ret

801087d8 <font_render_string>:

void font_render_string(char *string,int row){
801087d8:	55                   	push   %ebp
801087d9:	89 e5                	mov    %esp,%ebp
801087db:	53                   	push   %ebx
801087dc:	83 ec 14             	sub    $0x14,%esp
  int i = 0;
801087df:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  while(string[i] && i < 52){
801087e6:	eb 33                	jmp    8010881b <font_render_string+0x43>
    font_render(i*15+2,row*30,string[i]);
801087e8:	8b 55 f4             	mov    -0xc(%ebp),%edx
801087eb:	8b 45 08             	mov    0x8(%ebp),%eax
801087ee:	01 d0                	add    %edx,%eax
801087f0:	0f b6 00             	movzbl (%eax),%eax
801087f3:	0f be d8             	movsbl %al,%ebx
801087f6:	8b 45 0c             	mov    0xc(%ebp),%eax
801087f9:	6b c8 1e             	imul   $0x1e,%eax,%ecx
801087fc:	8b 55 f4             	mov    -0xc(%ebp),%edx
801087ff:	89 d0                	mov    %edx,%eax
80108801:	c1 e0 04             	shl    $0x4,%eax
80108804:	29 d0                	sub    %edx,%eax
80108806:	83 c0 02             	add    $0x2,%eax
80108809:	83 ec 04             	sub    $0x4,%esp
8010880c:	53                   	push   %ebx
8010880d:	51                   	push   %ecx
8010880e:	50                   	push   %eax
8010880f:	e8 ef fe ff ff       	call   80108703 <font_render>
80108814:	83 c4 10             	add    $0x10,%esp
    i++;
80108817:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
  while(string[i] && i < 52){
8010881b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010881e:	8b 45 08             	mov    0x8(%ebp),%eax
80108821:	01 d0                	add    %edx,%eax
80108823:	0f b6 00             	movzbl (%eax),%eax
80108826:	84 c0                	test   %al,%al
80108828:	74 06                	je     80108830 <font_render_string+0x58>
8010882a:	83 7d f4 33          	cmpl   $0x33,-0xc(%ebp)
8010882e:	7e b8                	jle    801087e8 <font_render_string+0x10>
  }
}
80108830:	90                   	nop
80108831:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108834:	c9                   	leave
80108835:	c3                   	ret

80108836 <pci_init>:
#include "pci.h"
#include "defs.h"
#include "types.h"
#include "i8254.h"

void pci_init(){
80108836:	55                   	push   %ebp
80108837:	89 e5                	mov    %esp,%ebp
80108839:	53                   	push   %ebx
8010883a:	83 ec 14             	sub    $0x14,%esp
  uint data;
  for(int i=0;i<256;i++){
8010883d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108844:	eb 6b                	jmp    801088b1 <pci_init+0x7b>
    for(int j=0;j<32;j++){
80108846:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
8010884d:	eb 58                	jmp    801088a7 <pci_init+0x71>
      for(int k=0;k<8;k++){
8010884f:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
80108856:	eb 45                	jmp    8010889d <pci_init+0x67>
      pci_access_config(i,j,k,0,&data);
80108858:	8b 4d ec             	mov    -0x14(%ebp),%ecx
8010885b:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010885e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108861:	83 ec 0c             	sub    $0xc,%esp
80108864:	8d 5d e8             	lea    -0x18(%ebp),%ebx
80108867:	53                   	push   %ebx
80108868:	6a 00                	push   $0x0
8010886a:	51                   	push   %ecx
8010886b:	52                   	push   %edx
8010886c:	50                   	push   %eax
8010886d:	e8 b0 00 00 00       	call   80108922 <pci_access_config>
80108872:	83 c4 20             	add    $0x20,%esp
      if((data&0xFFFF) != 0xFFFF){
80108875:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108878:	0f b7 c0             	movzwl %ax,%eax
8010887b:	3d ff ff 00 00       	cmp    $0xffff,%eax
80108880:	74 17                	je     80108899 <pci_init+0x63>
        pci_init_device(i,j,k);
80108882:	8b 4d ec             	mov    -0x14(%ebp),%ecx
80108885:	8b 55 f0             	mov    -0x10(%ebp),%edx
80108888:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010888b:	83 ec 04             	sub    $0x4,%esp
8010888e:	51                   	push   %ecx
8010888f:	52                   	push   %edx
80108890:	50                   	push   %eax
80108891:	e8 37 01 00 00       	call   801089cd <pci_init_device>
80108896:	83 c4 10             	add    $0x10,%esp
      for(int k=0;k<8;k++){
80108899:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
8010889d:	83 7d ec 07          	cmpl   $0x7,-0x14(%ebp)
801088a1:	7e b5                	jle    80108858 <pci_init+0x22>
    for(int j=0;j<32;j++){
801088a3:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
801088a7:	83 7d f0 1f          	cmpl   $0x1f,-0x10(%ebp)
801088ab:	7e a2                	jle    8010884f <pci_init+0x19>
  for(int i=0;i<256;i++){
801088ad:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801088b1:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
801088b8:	7e 8c                	jle    80108846 <pci_init+0x10>
      }
      }
    }
  }
}
801088ba:	90                   	nop
801088bb:	90                   	nop
801088bc:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801088bf:	c9                   	leave
801088c0:	c3                   	ret

801088c1 <pci_write_config>:

void pci_write_config(uint config){
801088c1:	55                   	push   %ebp
801088c2:	89 e5                	mov    %esp,%ebp
  asm("mov $0xCF8,%%edx\n\t"
801088c4:	8b 45 08             	mov    0x8(%ebp),%eax
801088c7:	ba f8 0c 00 00       	mov    $0xcf8,%edx
801088cc:	89 c0                	mov    %eax,%eax
801088ce:	ef                   	out    %eax,(%dx)
      "mov %0,%%eax\n\t"
      "out %%eax,%%dx\n\t"
      : :"r"(config));
}
801088cf:	90                   	nop
801088d0:	5d                   	pop    %ebp
801088d1:	c3                   	ret

801088d2 <pci_write_data>:

void pci_write_data(uint config){
801088d2:	55                   	push   %ebp
801088d3:	89 e5                	mov    %esp,%ebp
  asm("mov $0xCFC,%%edx\n\t"
801088d5:	8b 45 08             	mov    0x8(%ebp),%eax
801088d8:	ba fc 0c 00 00       	mov    $0xcfc,%edx
801088dd:	89 c0                	mov    %eax,%eax
801088df:	ef                   	out    %eax,(%dx)
      "mov %0,%%eax\n\t"
      "out %%eax,%%dx\n\t"
      : :"r"(config));
}
801088e0:	90                   	nop
801088e1:	5d                   	pop    %ebp
801088e2:	c3                   	ret

801088e3 <pci_read_config>:
uint pci_read_config(){
801088e3:	55                   	push   %ebp
801088e4:	89 e5                	mov    %esp,%ebp
801088e6:	83 ec 18             	sub    $0x18,%esp
  uint data;
  asm("mov $0xCFC,%%edx\n\t"
801088e9:	ba fc 0c 00 00       	mov    $0xcfc,%edx
801088ee:	ed                   	in     (%dx),%eax
801088ef:	89 45 f4             	mov    %eax,-0xc(%ebp)
      "in %%dx,%%eax\n\t"
      "mov %%eax,%0"
      :"=m"(data):);
  microdelay(200);
801088f2:	83 ec 0c             	sub    $0xc,%esp
801088f5:	68 c8 00 00 00       	push   $0xc8
801088fa:	e8 1c a7 ff ff       	call   8010301b <microdelay>
801088ff:	83 c4 10             	add    $0x10,%esp
  return data;
80108902:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80108905:	c9                   	leave
80108906:	c3                   	ret

80108907 <pci_test>:


void pci_test(){
80108907:	55                   	push   %ebp
80108908:	89 e5                	mov    %esp,%ebp
8010890a:	83 ec 10             	sub    $0x10,%esp
  uint data = 0x80001804;
8010890d:	c7 45 fc 04 18 00 80 	movl   $0x80001804,-0x4(%ebp)
  pci_write_config(data);
80108914:	ff 75 fc             	push   -0x4(%ebp)
80108917:	e8 a5 ff ff ff       	call   801088c1 <pci_write_config>
8010891c:	83 c4 04             	add    $0x4,%esp
}
8010891f:	90                   	nop
80108920:	c9                   	leave
80108921:	c3                   	ret

80108922 <pci_access_config>:

void pci_access_config(uint bus_num,uint device_num,uint function_num,uint reg_addr,uint *data){
80108922:	55                   	push   %ebp
80108923:	89 e5                	mov    %esp,%ebp
80108925:	83 ec 18             	sub    $0x18,%esp
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
80108928:	8b 45 08             	mov    0x8(%ebp),%eax
8010892b:	c1 e0 10             	shl    $0x10,%eax
8010892e:	25 00 00 ff 00       	and    $0xff0000,%eax
80108933:	89 c2                	mov    %eax,%edx
80108935:	8b 45 0c             	mov    0xc(%ebp),%eax
80108938:	c1 e0 0b             	shl    $0xb,%eax
8010893b:	0f b7 c0             	movzwl %ax,%eax
8010893e:	09 c2                	or     %eax,%edx
80108940:	8b 45 10             	mov    0x10(%ebp),%eax
80108943:	c1 e0 08             	shl    $0x8,%eax
80108946:	25 00 07 00 00       	and    $0x700,%eax
8010894b:	09 c2                	or     %eax,%edx
    (reg_addr & 0xFC) | 0x80000000;
8010894d:	8b 45 14             	mov    0x14(%ebp),%eax
80108950:	25 fc 00 00 00       	and    $0xfc,%eax
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
80108955:	09 d0                	or     %edx,%eax
80108957:	0d 00 00 00 80       	or     $0x80000000,%eax
8010895c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  pci_write_config(config_addr);
8010895f:	ff 75 f4             	push   -0xc(%ebp)
80108962:	e8 5a ff ff ff       	call   801088c1 <pci_write_config>
80108967:	83 c4 04             	add    $0x4,%esp
  *data = pci_read_config();
8010896a:	e8 74 ff ff ff       	call   801088e3 <pci_read_config>
8010896f:	8b 55 18             	mov    0x18(%ebp),%edx
80108972:	89 02                	mov    %eax,(%edx)
}
80108974:	90                   	nop
80108975:	c9                   	leave
80108976:	c3                   	ret

80108977 <pci_write_config_register>:

void pci_write_config_register(uint bus_num,uint device_num,uint function_num,uint reg_addr,uint data){
80108977:	55                   	push   %ebp
80108978:	89 e5                	mov    %esp,%ebp
8010897a:	83 ec 10             	sub    $0x10,%esp
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
8010897d:	8b 45 08             	mov    0x8(%ebp),%eax
80108980:	c1 e0 10             	shl    $0x10,%eax
80108983:	25 00 00 ff 00       	and    $0xff0000,%eax
80108988:	89 c2                	mov    %eax,%edx
8010898a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010898d:	c1 e0 0b             	shl    $0xb,%eax
80108990:	0f b7 c0             	movzwl %ax,%eax
80108993:	09 c2                	or     %eax,%edx
80108995:	8b 45 10             	mov    0x10(%ebp),%eax
80108998:	c1 e0 08             	shl    $0x8,%eax
8010899b:	25 00 07 00 00       	and    $0x700,%eax
801089a0:	09 c2                	or     %eax,%edx
    (reg_addr & 0xFC) | 0x80000000;
801089a2:	8b 45 14             	mov    0x14(%ebp),%eax
801089a5:	25 fc 00 00 00       	and    $0xfc,%eax
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
801089aa:	09 d0                	or     %edx,%eax
801089ac:	0d 00 00 00 80       	or     $0x80000000,%eax
801089b1:	89 45 fc             	mov    %eax,-0x4(%ebp)
  pci_write_config(config_addr);
801089b4:	ff 75 fc             	push   -0x4(%ebp)
801089b7:	e8 05 ff ff ff       	call   801088c1 <pci_write_config>
801089bc:	83 c4 04             	add    $0x4,%esp
  pci_write_data(data);
801089bf:	ff 75 18             	push   0x18(%ebp)
801089c2:	e8 0b ff ff ff       	call   801088d2 <pci_write_data>
801089c7:	83 c4 04             	add    $0x4,%esp
}
801089ca:	90                   	nop
801089cb:	c9                   	leave
801089cc:	c3                   	ret

801089cd <pci_init_device>:

struct pci_dev dev;
void pci_init_device(uint bus_num,uint device_num,uint function_num){
801089cd:	55                   	push   %ebp
801089ce:	89 e5                	mov    %esp,%ebp
801089d0:	53                   	push   %ebx
801089d1:	83 ec 14             	sub    $0x14,%esp
  uint data;
  dev.bus_num = bus_num;
801089d4:	8b 45 08             	mov    0x8(%ebp),%eax
801089d7:	a2 a4 9f 11 80       	mov    %al,0x80119fa4
  dev.device_num = device_num;
801089dc:	8b 45 0c             	mov    0xc(%ebp),%eax
801089df:	a2 a5 9f 11 80       	mov    %al,0x80119fa5
  dev.function_num = function_num;
801089e4:	8b 45 10             	mov    0x10(%ebp),%eax
801089e7:	a2 a6 9f 11 80       	mov    %al,0x80119fa6
  cprintf("PCI Device Found Bus:0x%x Device:0x%x Function:%x\n",bus_num,device_num,function_num);
801089ec:	ff 75 10             	push   0x10(%ebp)
801089ef:	ff 75 0c             	push   0xc(%ebp)
801089f2:	ff 75 08             	push   0x8(%ebp)
801089f5:	68 a4 c4 10 80       	push   $0x8010c4a4
801089fa:	e8 f5 79 ff ff       	call   801003f4 <cprintf>
801089ff:	83 c4 10             	add    $0x10,%esp
  
  pci_access_config(bus_num,device_num,function_num,0,&data);
80108a02:	83 ec 0c             	sub    $0xc,%esp
80108a05:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108a08:	50                   	push   %eax
80108a09:	6a 00                	push   $0x0
80108a0b:	ff 75 10             	push   0x10(%ebp)
80108a0e:	ff 75 0c             	push   0xc(%ebp)
80108a11:	ff 75 08             	push   0x8(%ebp)
80108a14:	e8 09 ff ff ff       	call   80108922 <pci_access_config>
80108a19:	83 c4 20             	add    $0x20,%esp
  uint device_id = data>>16;
80108a1c:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a1f:	c1 e8 10             	shr    $0x10,%eax
80108a22:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint vendor_id = data&0xFFFF;
80108a25:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a28:	25 ff ff 00 00       	and    $0xffff,%eax
80108a2d:	89 45 f0             	mov    %eax,-0x10(%ebp)
  dev.device_id = device_id;
80108a30:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108a33:	a3 a8 9f 11 80       	mov    %eax,0x80119fa8
  dev.vendor_id = vendor_id;
80108a38:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108a3b:	a3 ac 9f 11 80       	mov    %eax,0x80119fac
  cprintf("  Device ID:0x%x  Vendor ID:0x%x\n",device_id,vendor_id);
80108a40:	83 ec 04             	sub    $0x4,%esp
80108a43:	ff 75 f0             	push   -0x10(%ebp)
80108a46:	ff 75 f4             	push   -0xc(%ebp)
80108a49:	68 d8 c4 10 80       	push   $0x8010c4d8
80108a4e:	e8 a1 79 ff ff       	call   801003f4 <cprintf>
80108a53:	83 c4 10             	add    $0x10,%esp
  
  pci_access_config(bus_num,device_num,function_num,0x8,&data);
80108a56:	83 ec 0c             	sub    $0xc,%esp
80108a59:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108a5c:	50                   	push   %eax
80108a5d:	6a 08                	push   $0x8
80108a5f:	ff 75 10             	push   0x10(%ebp)
80108a62:	ff 75 0c             	push   0xc(%ebp)
80108a65:	ff 75 08             	push   0x8(%ebp)
80108a68:	e8 b5 fe ff ff       	call   80108922 <pci_access_config>
80108a6d:	83 c4 20             	add    $0x20,%esp
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108a70:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a73:	0f b6 c8             	movzbl %al,%ecx
      data>>24,(data>>16)&0xFF,(data>>8)&0xFF,data&0xFF);
80108a76:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a79:	c1 e8 08             	shr    $0x8,%eax
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108a7c:	0f b6 d0             	movzbl %al,%edx
      data>>24,(data>>16)&0xFF,(data>>8)&0xFF,data&0xFF);
80108a7f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a82:	c1 e8 10             	shr    $0x10,%eax
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108a85:	0f b6 c0             	movzbl %al,%eax
80108a88:	8b 5d ec             	mov    -0x14(%ebp),%ebx
80108a8b:	c1 eb 18             	shr    $0x18,%ebx
80108a8e:	83 ec 0c             	sub    $0xc,%esp
80108a91:	51                   	push   %ecx
80108a92:	52                   	push   %edx
80108a93:	50                   	push   %eax
80108a94:	53                   	push   %ebx
80108a95:	68 fc c4 10 80       	push   $0x8010c4fc
80108a9a:	e8 55 79 ff ff       	call   801003f4 <cprintf>
80108a9f:	83 c4 20             	add    $0x20,%esp
  dev.base_class = data>>24;
80108aa2:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108aa5:	c1 e8 18             	shr    $0x18,%eax
80108aa8:	a2 b0 9f 11 80       	mov    %al,0x80119fb0
  dev.sub_class = (data>>16)&0xFF;
80108aad:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108ab0:	c1 e8 10             	shr    $0x10,%eax
80108ab3:	a2 b1 9f 11 80       	mov    %al,0x80119fb1
  dev.interface = (data>>8)&0xFF;
80108ab8:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108abb:	c1 e8 08             	shr    $0x8,%eax
80108abe:	a2 b2 9f 11 80       	mov    %al,0x80119fb2
  dev.revision_id = data&0xFF;
80108ac3:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108ac6:	a2 b3 9f 11 80       	mov    %al,0x80119fb3
  
  pci_access_config(bus_num,device_num,function_num,0x10,&data);
80108acb:	83 ec 0c             	sub    $0xc,%esp
80108ace:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108ad1:	50                   	push   %eax
80108ad2:	6a 10                	push   $0x10
80108ad4:	ff 75 10             	push   0x10(%ebp)
80108ad7:	ff 75 0c             	push   0xc(%ebp)
80108ada:	ff 75 08             	push   0x8(%ebp)
80108add:	e8 40 fe ff ff       	call   80108922 <pci_access_config>
80108ae2:	83 c4 20             	add    $0x20,%esp
  dev.bar0 = data;
80108ae5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108ae8:	a3 b4 9f 11 80       	mov    %eax,0x80119fb4
  pci_access_config(bus_num,device_num,function_num,0x14,&data);
80108aed:	83 ec 0c             	sub    $0xc,%esp
80108af0:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108af3:	50                   	push   %eax
80108af4:	6a 14                	push   $0x14
80108af6:	ff 75 10             	push   0x10(%ebp)
80108af9:	ff 75 0c             	push   0xc(%ebp)
80108afc:	ff 75 08             	push   0x8(%ebp)
80108aff:	e8 1e fe ff ff       	call   80108922 <pci_access_config>
80108b04:	83 c4 20             	add    $0x20,%esp
  dev.bar1 = data;
80108b07:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108b0a:	a3 b8 9f 11 80       	mov    %eax,0x80119fb8
  if(device_id == I8254_DEVICE_ID && vendor_id == I8254_VENDOR_ID){
80108b0f:	81 7d f4 0e 10 00 00 	cmpl   $0x100e,-0xc(%ebp)
80108b16:	75 5a                	jne    80108b72 <pci_init_device+0x1a5>
80108b18:	81 7d f0 86 80 00 00 	cmpl   $0x8086,-0x10(%ebp)
80108b1f:	75 51                	jne    80108b72 <pci_init_device+0x1a5>
    cprintf("E1000 Ethernet NIC Found\n");
80108b21:	83 ec 0c             	sub    $0xc,%esp
80108b24:	68 41 c5 10 80       	push   $0x8010c541
80108b29:	e8 c6 78 ff ff       	call   801003f4 <cprintf>
80108b2e:	83 c4 10             	add    $0x10,%esp
    pci_access_config(bus_num,device_num,function_num,0xF0,&data);
80108b31:	83 ec 0c             	sub    $0xc,%esp
80108b34:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108b37:	50                   	push   %eax
80108b38:	68 f0 00 00 00       	push   $0xf0
80108b3d:	ff 75 10             	push   0x10(%ebp)
80108b40:	ff 75 0c             	push   0xc(%ebp)
80108b43:	ff 75 08             	push   0x8(%ebp)
80108b46:	e8 d7 fd ff ff       	call   80108922 <pci_access_config>
80108b4b:	83 c4 20             	add    $0x20,%esp
    cprintf("Message Control:%x\n",data);
80108b4e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108b51:	83 ec 08             	sub    $0x8,%esp
80108b54:	50                   	push   %eax
80108b55:	68 5b c5 10 80       	push   $0x8010c55b
80108b5a:	e8 95 78 ff ff       	call   801003f4 <cprintf>
80108b5f:	83 c4 10             	add    $0x10,%esp
    i8254_init(&dev);
80108b62:	83 ec 0c             	sub    $0xc,%esp
80108b65:	68 a4 9f 11 80       	push   $0x80119fa4
80108b6a:	e8 09 00 00 00       	call   80108b78 <i8254_init>
80108b6f:	83 c4 10             	add    $0x10,%esp
  }
}
80108b72:	90                   	nop
80108b73:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108b76:	c9                   	leave
80108b77:	c3                   	ret

80108b78 <i8254_init>:

uint base_addr;
uchar mac_addr[6] = {0};
uchar my_ip[4] = {10,0,1,10}; 
uint *intr_addr;
void i8254_init(struct pci_dev *dev){
80108b78:	55                   	push   %ebp
80108b79:	89 e5                	mov    %esp,%ebp
80108b7b:	53                   	push   %ebx
80108b7c:	83 ec 14             	sub    $0x14,%esp
  uint cmd_reg;
  //Enable Bus Master
  pci_access_config(dev->bus_num,dev->device_num,dev->function_num,0x04,&cmd_reg);
80108b7f:	8b 45 08             	mov    0x8(%ebp),%eax
80108b82:	0f b6 40 02          	movzbl 0x2(%eax),%eax
80108b86:	0f b6 c8             	movzbl %al,%ecx
80108b89:	8b 45 08             	mov    0x8(%ebp),%eax
80108b8c:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108b90:	0f b6 d0             	movzbl %al,%edx
80108b93:	8b 45 08             	mov    0x8(%ebp),%eax
80108b96:	0f b6 00             	movzbl (%eax),%eax
80108b99:	0f b6 c0             	movzbl %al,%eax
80108b9c:	83 ec 0c             	sub    $0xc,%esp
80108b9f:	8d 5d ec             	lea    -0x14(%ebp),%ebx
80108ba2:	53                   	push   %ebx
80108ba3:	6a 04                	push   $0x4
80108ba5:	51                   	push   %ecx
80108ba6:	52                   	push   %edx
80108ba7:	50                   	push   %eax
80108ba8:	e8 75 fd ff ff       	call   80108922 <pci_access_config>
80108bad:	83 c4 20             	add    $0x20,%esp
  cmd_reg = cmd_reg | PCI_CMD_BUS_MASTER;
80108bb0:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108bb3:	83 c8 04             	or     $0x4,%eax
80108bb6:	89 45 ec             	mov    %eax,-0x14(%ebp)
  pci_write_config_register(dev->bus_num,dev->device_num,dev->function_num,0x04,cmd_reg);
80108bb9:	8b 5d ec             	mov    -0x14(%ebp),%ebx
80108bbc:	8b 45 08             	mov    0x8(%ebp),%eax
80108bbf:	0f b6 40 02          	movzbl 0x2(%eax),%eax
80108bc3:	0f b6 c8             	movzbl %al,%ecx
80108bc6:	8b 45 08             	mov    0x8(%ebp),%eax
80108bc9:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108bcd:	0f b6 d0             	movzbl %al,%edx
80108bd0:	8b 45 08             	mov    0x8(%ebp),%eax
80108bd3:	0f b6 00             	movzbl (%eax),%eax
80108bd6:	0f b6 c0             	movzbl %al,%eax
80108bd9:	83 ec 0c             	sub    $0xc,%esp
80108bdc:	53                   	push   %ebx
80108bdd:	6a 04                	push   $0x4
80108bdf:	51                   	push   %ecx
80108be0:	52                   	push   %edx
80108be1:	50                   	push   %eax
80108be2:	e8 90 fd ff ff       	call   80108977 <pci_write_config_register>
80108be7:	83 c4 20             	add    $0x20,%esp
  
  base_addr = PCI_P2V(dev->bar0);
80108bea:	8b 45 08             	mov    0x8(%ebp),%eax
80108bed:	8b 40 10             	mov    0x10(%eax),%eax
80108bf0:	05 00 00 00 40       	add    $0x40000000,%eax
80108bf5:	a3 bc 9f 11 80       	mov    %eax,0x80119fbc
  uint *ctrl = (uint *)base_addr;
80108bfa:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108bff:	89 45 f4             	mov    %eax,-0xc(%ebp)
  //Disable Interrupts
  uint *imc = (uint *)(base_addr+0xD8);
80108c02:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108c07:	05 d8 00 00 00       	add    $0xd8,%eax
80108c0c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  *imc = 0xFFFFFFFF;
80108c0f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108c12:	c7 00 ff ff ff ff    	movl   $0xffffffff,(%eax)
  
  //Reset NIC
  *ctrl = *ctrl | I8254_CTRL_RST;
80108c18:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108c1b:	8b 00                	mov    (%eax),%eax
80108c1d:	0d 00 00 00 04       	or     $0x4000000,%eax
80108c22:	89 c2                	mov    %eax,%edx
80108c24:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108c27:	89 10                	mov    %edx,(%eax)

  //Enable Interrupts
  *imc = 0xFFFFFFFF;
80108c29:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108c2c:	c7 00 ff ff ff ff    	movl   $0xffffffff,(%eax)

  //Enable Link
  *ctrl |= I8254_CTRL_SLU;
80108c32:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108c35:	8b 00                	mov    (%eax),%eax
80108c37:	83 c8 40             	or     $0x40,%eax
80108c3a:	89 c2                	mov    %eax,%edx
80108c3c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108c3f:	89 10                	mov    %edx,(%eax)
  
  //General Configuration
  *ctrl &= (~I8254_CTRL_PHY_RST | ~I8254_CTRL_VME | ~I8254_CTRL_ILOS);
80108c41:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108c44:	8b 10                	mov    (%eax),%edx
80108c46:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108c49:	89 10                	mov    %edx,(%eax)
  cprintf("E1000 General Configuration Done\n");
80108c4b:	83 ec 0c             	sub    $0xc,%esp
80108c4e:	68 70 c5 10 80       	push   $0x8010c570
80108c53:	e8 9c 77 ff ff       	call   801003f4 <cprintf>
80108c58:	83 c4 10             	add    $0x10,%esp
  intr_addr = (uint *)kalloc();
80108c5b:	e8 2a a0 ff ff       	call   80102c8a <kalloc>
80108c60:	a3 c8 9f 11 80       	mov    %eax,0x80119fc8
  *intr_addr = 0;
80108c65:	a1 c8 9f 11 80       	mov    0x80119fc8,%eax
80108c6a:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  cprintf("INTR_ADDR:%x\n",intr_addr);
80108c70:	a1 c8 9f 11 80       	mov    0x80119fc8,%eax
80108c75:	83 ec 08             	sub    $0x8,%esp
80108c78:	50                   	push   %eax
80108c79:	68 92 c5 10 80       	push   $0x8010c592
80108c7e:	e8 71 77 ff ff       	call   801003f4 <cprintf>
80108c83:	83 c4 10             	add    $0x10,%esp
  i8254_init_recv();
80108c86:	e8 50 00 00 00       	call   80108cdb <i8254_init_recv>
  i8254_init_send();
80108c8b:	e8 69 03 00 00       	call   80108ff9 <i8254_init_send>
  cprintf("IP Address %d.%d.%d.%d\n",
      my_ip[0],
      my_ip[1],
      my_ip[2],
      my_ip[3]);
80108c90:	0f b6 05 07 f5 10 80 	movzbl 0x8010f507,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108c97:	0f b6 d8             	movzbl %al,%ebx
      my_ip[2],
80108c9a:	0f b6 05 06 f5 10 80 	movzbl 0x8010f506,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108ca1:	0f b6 c8             	movzbl %al,%ecx
      my_ip[1],
80108ca4:	0f b6 05 05 f5 10 80 	movzbl 0x8010f505,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108cab:	0f b6 d0             	movzbl %al,%edx
      my_ip[0],
80108cae:	0f b6 05 04 f5 10 80 	movzbl 0x8010f504,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108cb5:	0f b6 c0             	movzbl %al,%eax
80108cb8:	83 ec 0c             	sub    $0xc,%esp
80108cbb:	53                   	push   %ebx
80108cbc:	51                   	push   %ecx
80108cbd:	52                   	push   %edx
80108cbe:	50                   	push   %eax
80108cbf:	68 a0 c5 10 80       	push   $0x8010c5a0
80108cc4:	e8 2b 77 ff ff       	call   801003f4 <cprintf>
80108cc9:	83 c4 20             	add    $0x20,%esp
  *imc = 0x0;
80108ccc:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108ccf:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
}
80108cd5:	90                   	nop
80108cd6:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108cd9:	c9                   	leave
80108cda:	c3                   	ret

80108cdb <i8254_init_recv>:

void i8254_init_recv(){
80108cdb:	55                   	push   %ebp
80108cdc:	89 e5                	mov    %esp,%ebp
80108cde:	57                   	push   %edi
80108cdf:	56                   	push   %esi
80108ce0:	53                   	push   %ebx
80108ce1:	83 ec 6c             	sub    $0x6c,%esp
  
  uint data_l = i8254_read_eeprom(0x0);
80108ce4:	83 ec 0c             	sub    $0xc,%esp
80108ce7:	6a 00                	push   $0x0
80108ce9:	e8 e8 04 00 00       	call   801091d6 <i8254_read_eeprom>
80108cee:	83 c4 10             	add    $0x10,%esp
80108cf1:	89 45 d8             	mov    %eax,-0x28(%ebp)
  mac_addr[0] = data_l&0xFF;
80108cf4:	8b 45 d8             	mov    -0x28(%ebp),%eax
80108cf7:	a2 c0 9f 11 80       	mov    %al,0x80119fc0
  mac_addr[1] = data_l>>8;
80108cfc:	8b 45 d8             	mov    -0x28(%ebp),%eax
80108cff:	c1 e8 08             	shr    $0x8,%eax
80108d02:	a2 c1 9f 11 80       	mov    %al,0x80119fc1
  uint data_m = i8254_read_eeprom(0x1);
80108d07:	83 ec 0c             	sub    $0xc,%esp
80108d0a:	6a 01                	push   $0x1
80108d0c:	e8 c5 04 00 00       	call   801091d6 <i8254_read_eeprom>
80108d11:	83 c4 10             	add    $0x10,%esp
80108d14:	89 45 d4             	mov    %eax,-0x2c(%ebp)
  mac_addr[2] = data_m&0xFF;
80108d17:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108d1a:	a2 c2 9f 11 80       	mov    %al,0x80119fc2
  mac_addr[3] = data_m>>8;
80108d1f:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108d22:	c1 e8 08             	shr    $0x8,%eax
80108d25:	a2 c3 9f 11 80       	mov    %al,0x80119fc3
  uint data_h = i8254_read_eeprom(0x2);
80108d2a:	83 ec 0c             	sub    $0xc,%esp
80108d2d:	6a 02                	push   $0x2
80108d2f:	e8 a2 04 00 00       	call   801091d6 <i8254_read_eeprom>
80108d34:	83 c4 10             	add    $0x10,%esp
80108d37:	89 45 d0             	mov    %eax,-0x30(%ebp)
  mac_addr[4] = data_h&0xFF;
80108d3a:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d3d:	a2 c4 9f 11 80       	mov    %al,0x80119fc4
  mac_addr[5] = data_h>>8;
80108d42:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d45:	c1 e8 08             	shr    $0x8,%eax
80108d48:	a2 c5 9f 11 80       	mov    %al,0x80119fc5
      mac_addr[0],
      mac_addr[1],
      mac_addr[2],
      mac_addr[3],
      mac_addr[4],
      mac_addr[5]);
80108d4d:	0f b6 05 c5 9f 11 80 	movzbl 0x80119fc5,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d54:	0f b6 f8             	movzbl %al,%edi
      mac_addr[4],
80108d57:	0f b6 05 c4 9f 11 80 	movzbl 0x80119fc4,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d5e:	0f b6 f0             	movzbl %al,%esi
      mac_addr[3],
80108d61:	0f b6 05 c3 9f 11 80 	movzbl 0x80119fc3,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d68:	0f b6 d8             	movzbl %al,%ebx
      mac_addr[2],
80108d6b:	0f b6 05 c2 9f 11 80 	movzbl 0x80119fc2,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d72:	0f b6 c8             	movzbl %al,%ecx
      mac_addr[1],
80108d75:	0f b6 05 c1 9f 11 80 	movzbl 0x80119fc1,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d7c:	0f b6 d0             	movzbl %al,%edx
      mac_addr[0],
80108d7f:	0f b6 05 c0 9f 11 80 	movzbl 0x80119fc0,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108d86:	0f b6 c0             	movzbl %al,%eax
80108d89:	83 ec 04             	sub    $0x4,%esp
80108d8c:	57                   	push   %edi
80108d8d:	56                   	push   %esi
80108d8e:	53                   	push   %ebx
80108d8f:	51                   	push   %ecx
80108d90:	52                   	push   %edx
80108d91:	50                   	push   %eax
80108d92:	68 b8 c5 10 80       	push   $0x8010c5b8
80108d97:	e8 58 76 ff ff       	call   801003f4 <cprintf>
80108d9c:	83 c4 20             	add    $0x20,%esp

  uint *ral = (uint *)(base_addr + 0x5400);
80108d9f:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108da4:	05 00 54 00 00       	add    $0x5400,%eax
80108da9:	89 45 cc             	mov    %eax,-0x34(%ebp)
  uint *rah = (uint *)(base_addr + 0x5404);
80108dac:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108db1:	05 04 54 00 00       	add    $0x5404,%eax
80108db6:	89 45 c8             	mov    %eax,-0x38(%ebp)

  *ral = (data_l | (data_m << 16));
80108db9:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108dbc:	c1 e0 10             	shl    $0x10,%eax
80108dbf:	0b 45 d8             	or     -0x28(%ebp),%eax
80108dc2:	89 c2                	mov    %eax,%edx
80108dc4:	8b 45 cc             	mov    -0x34(%ebp),%eax
80108dc7:	89 10                	mov    %edx,(%eax)
  *rah = (data_h | I8254_RAH_AS_DEST | I8254_RAH_AV);
80108dc9:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108dcc:	0d 00 00 00 80       	or     $0x80000000,%eax
80108dd1:	89 c2                	mov    %eax,%edx
80108dd3:	8b 45 c8             	mov    -0x38(%ebp),%eax
80108dd6:	89 10                	mov    %edx,(%eax)

  uint *mta = (uint *)(base_addr + 0x5200);
80108dd8:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108ddd:	05 00 52 00 00       	add    $0x5200,%eax
80108de2:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  for(int i=0;i<128;i++){
80108de5:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80108dec:	eb 19                	jmp    80108e07 <i8254_init_recv+0x12c>
    mta[i] = 0;
80108dee:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108df1:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80108df8:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80108dfb:	01 d0                	add    %edx,%eax
80108dfd:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(int i=0;i<128;i++){
80108e03:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80108e07:	83 7d e4 7f          	cmpl   $0x7f,-0x1c(%ebp)
80108e0b:	7e e1                	jle    80108dee <i8254_init_recv+0x113>
  }

  uint *ims = (uint *)(base_addr + 0xD0);
80108e0d:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e12:	05 d0 00 00 00       	add    $0xd0,%eax
80108e17:	89 45 c0             	mov    %eax,-0x40(%ebp)
  *ims = (I8254_IMS_RXT0 | I8254_IMS_RXDMT0 | I8254_IMS_RXSEQ | I8254_IMS_LSC | I8254_IMS_RXO);
80108e1a:	8b 45 c0             	mov    -0x40(%ebp),%eax
80108e1d:	c7 00 dc 00 00 00    	movl   $0xdc,(%eax)
  uint *ics = (uint *)(base_addr + 0xC8);
80108e23:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e28:	05 c8 00 00 00       	add    $0xc8,%eax
80108e2d:	89 45 bc             	mov    %eax,-0x44(%ebp)
  *ics = (I8254_IMS_RXT0 | I8254_IMS_RXDMT0 | I8254_IMS_RXSEQ | I8254_IMS_LSC | I8254_IMS_RXO);
80108e30:	8b 45 bc             	mov    -0x44(%ebp),%eax
80108e33:	c7 00 dc 00 00 00    	movl   $0xdc,(%eax)



  uint *rxdctl = (uint *)(base_addr + 0x2828);
80108e39:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e3e:	05 28 28 00 00       	add    $0x2828,%eax
80108e43:	89 45 b8             	mov    %eax,-0x48(%ebp)
  *rxdctl = 0;
80108e46:	8b 45 b8             	mov    -0x48(%ebp),%eax
80108e49:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  uint *rctl = (uint *)(base_addr + 0x100);
80108e4f:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e54:	05 00 01 00 00       	add    $0x100,%eax
80108e59:	89 45 b4             	mov    %eax,-0x4c(%ebp)
  *rctl = (I8254_RCTL_UPE | I8254_RCTL_MPE | I8254_RCTL_BAM | I8254_RCTL_BSIZE | I8254_RCTL_SECRC);
80108e5c:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108e5f:	c7 00 18 80 00 04    	movl   $0x4008018,(%eax)

  uint recv_desc_addr = (uint)kalloc();
80108e65:	e8 20 9e ff ff       	call   80102c8a <kalloc>
80108e6a:	89 45 b0             	mov    %eax,-0x50(%ebp)
  uint *rdbal = (uint *)(base_addr + 0x2800);
80108e6d:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e72:	05 00 28 00 00       	add    $0x2800,%eax
80108e77:	89 45 ac             	mov    %eax,-0x54(%ebp)
  uint *rdbah = (uint *)(base_addr + 0x2804);
80108e7a:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e7f:	05 04 28 00 00       	add    $0x2804,%eax
80108e84:	89 45 a8             	mov    %eax,-0x58(%ebp)
  uint *rdlen = (uint *)(base_addr + 0x2808);
80108e87:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e8c:	05 08 28 00 00       	add    $0x2808,%eax
80108e91:	89 45 a4             	mov    %eax,-0x5c(%ebp)
  uint *rdh = (uint *)(base_addr + 0x2810);
80108e94:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108e99:	05 10 28 00 00       	add    $0x2810,%eax
80108e9e:	89 45 a0             	mov    %eax,-0x60(%ebp)
  uint *rdt = (uint *)(base_addr + 0x2818);
80108ea1:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80108ea6:	05 18 28 00 00       	add    $0x2818,%eax
80108eab:	89 45 9c             	mov    %eax,-0x64(%ebp)

  *rdbal = V2P(recv_desc_addr);
80108eae:	8b 45 b0             	mov    -0x50(%ebp),%eax
80108eb1:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80108eb7:	8b 45 ac             	mov    -0x54(%ebp),%eax
80108eba:	89 10                	mov    %edx,(%eax)
  *rdbah = 0;
80108ebc:	8b 45 a8             	mov    -0x58(%ebp),%eax
80108ebf:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *rdlen = sizeof(struct i8254_recv_desc)*I8254_RECV_DESC_NUM;
80108ec5:	8b 45 a4             	mov    -0x5c(%ebp),%eax
80108ec8:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  *rdh = 0;
80108ece:	8b 45 a0             	mov    -0x60(%ebp),%eax
80108ed1:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *rdt = I8254_RECV_DESC_NUM;
80108ed7:	8b 45 9c             	mov    -0x64(%ebp),%eax
80108eda:	c7 00 00 01 00 00    	movl   $0x100,(%eax)

  struct i8254_recv_desc *recv_desc = (struct i8254_recv_desc *)recv_desc_addr;
80108ee0:	8b 45 b0             	mov    -0x50(%ebp),%eax
80108ee3:	89 45 98             	mov    %eax,-0x68(%ebp)
  for(int i=0;i<I8254_RECV_DESC_NUM;i++){
80108ee6:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
80108eed:	eb 73                	jmp    80108f62 <i8254_init_recv+0x287>
    recv_desc[i].padding = 0;
80108eef:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108ef2:	c1 e0 04             	shl    $0x4,%eax
80108ef5:	89 c2                	mov    %eax,%edx
80108ef7:	8b 45 98             	mov    -0x68(%ebp),%eax
80108efa:	01 d0                	add    %edx,%eax
80108efc:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
    recv_desc[i].len = 0;
80108f03:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108f06:	c1 e0 04             	shl    $0x4,%eax
80108f09:	89 c2                	mov    %eax,%edx
80108f0b:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f0e:	01 d0                	add    %edx,%eax
80108f10:	66 c7 40 08 00 00    	movw   $0x0,0x8(%eax)
    recv_desc[i].chk_sum = 0;
80108f16:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108f19:	c1 e0 04             	shl    $0x4,%eax
80108f1c:	89 c2                	mov    %eax,%edx
80108f1e:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f21:	01 d0                	add    %edx,%eax
80108f23:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
    recv_desc[i].status = 0;
80108f29:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108f2c:	c1 e0 04             	shl    $0x4,%eax
80108f2f:	89 c2                	mov    %eax,%edx
80108f31:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f34:	01 d0                	add    %edx,%eax
80108f36:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    recv_desc[i].errors = 0;
80108f3a:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108f3d:	c1 e0 04             	shl    $0x4,%eax
80108f40:	89 c2                	mov    %eax,%edx
80108f42:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f45:	01 d0                	add    %edx,%eax
80108f47:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    recv_desc[i].special = 0;
80108f4b:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108f4e:	c1 e0 04             	shl    $0x4,%eax
80108f51:	89 c2                	mov    %eax,%edx
80108f53:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f56:	01 d0                	add    %edx,%eax
80108f58:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
  for(int i=0;i<I8254_RECV_DESC_NUM;i++){
80108f5e:	83 45 e0 01          	addl   $0x1,-0x20(%ebp)
80108f62:	81 7d e0 ff 00 00 00 	cmpl   $0xff,-0x20(%ebp)
80108f69:	7e 84                	jle    80108eef <i8254_init_recv+0x214>
  }

  for(int i=0;i<(I8254_RECV_DESC_NUM)/2;i++){
80108f6b:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
80108f72:	eb 57                	jmp    80108fcb <i8254_init_recv+0x2f0>
    uint buf_addr = (uint)kalloc();
80108f74:	e8 11 9d ff ff       	call   80102c8a <kalloc>
80108f79:	89 45 94             	mov    %eax,-0x6c(%ebp)
    if(buf_addr == 0){
80108f7c:	83 7d 94 00          	cmpl   $0x0,-0x6c(%ebp)
80108f80:	75 12                	jne    80108f94 <i8254_init_recv+0x2b9>
      cprintf("failed to allocate buffer area\n");
80108f82:	83 ec 0c             	sub    $0xc,%esp
80108f85:	68 d8 c5 10 80       	push   $0x8010c5d8
80108f8a:	e8 65 74 ff ff       	call   801003f4 <cprintf>
80108f8f:	83 c4 10             	add    $0x10,%esp
      break;
80108f92:	eb 3d                	jmp    80108fd1 <i8254_init_recv+0x2f6>
    }
    recv_desc[i].buf_addr = V2P(buf_addr);
80108f94:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108f97:	c1 e0 04             	shl    $0x4,%eax
80108f9a:	89 c2                	mov    %eax,%edx
80108f9c:	8b 45 98             	mov    -0x68(%ebp),%eax
80108f9f:	01 d0                	add    %edx,%eax
80108fa1:	8b 55 94             	mov    -0x6c(%ebp),%edx
80108fa4:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80108faa:	89 10                	mov    %edx,(%eax)
    recv_desc[i+1].buf_addr = V2P(buf_addr + 0x800);
80108fac:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108faf:	83 c0 01             	add    $0x1,%eax
80108fb2:	c1 e0 04             	shl    $0x4,%eax
80108fb5:	89 c2                	mov    %eax,%edx
80108fb7:	8b 45 98             	mov    -0x68(%ebp),%eax
80108fba:	01 d0                	add    %edx,%eax
80108fbc:	8b 55 94             	mov    -0x6c(%ebp),%edx
80108fbf:	81 ea 00 f8 ff 7f    	sub    $0x7ffff800,%edx
80108fc5:	89 10                	mov    %edx,(%eax)
  for(int i=0;i<(I8254_RECV_DESC_NUM)/2;i++){
80108fc7:	83 45 dc 01          	addl   $0x1,-0x24(%ebp)
80108fcb:	83 7d dc 7f          	cmpl   $0x7f,-0x24(%ebp)
80108fcf:	7e a3                	jle    80108f74 <i8254_init_recv+0x299>
  }

  *rctl |= I8254_RCTL_EN;
80108fd1:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108fd4:	8b 00                	mov    (%eax),%eax
80108fd6:	83 c8 02             	or     $0x2,%eax
80108fd9:	89 c2                	mov    %eax,%edx
80108fdb:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108fde:	89 10                	mov    %edx,(%eax)
  cprintf("E1000 Recieve Initialize Done\n");
80108fe0:	83 ec 0c             	sub    $0xc,%esp
80108fe3:	68 f8 c5 10 80       	push   $0x8010c5f8
80108fe8:	e8 07 74 ff ff       	call   801003f4 <cprintf>
80108fed:	83 c4 10             	add    $0x10,%esp
}
80108ff0:	90                   	nop
80108ff1:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108ff4:	5b                   	pop    %ebx
80108ff5:	5e                   	pop    %esi
80108ff6:	5f                   	pop    %edi
80108ff7:	5d                   	pop    %ebp
80108ff8:	c3                   	ret

80108ff9 <i8254_init_send>:

void i8254_init_send(){
80108ff9:	55                   	push   %ebp
80108ffa:	89 e5                	mov    %esp,%ebp
80108ffc:	83 ec 48             	sub    $0x48,%esp
  uint *txdctl = (uint *)(base_addr + 0x3828);
80108fff:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109004:	05 28 38 00 00       	add    $0x3828,%eax
80109009:	89 45 ec             	mov    %eax,-0x14(%ebp)
  *txdctl = (I8254_TXDCTL_WTHRESH | I8254_TXDCTL_GRAN_DESC);
8010900c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010900f:	c7 00 00 00 01 01    	movl   $0x1010000,(%eax)

  uint tx_desc_addr = (uint)kalloc();
80109015:	e8 70 9c ff ff       	call   80102c8a <kalloc>
8010901a:	89 45 e8             	mov    %eax,-0x18(%ebp)
  uint *tdbal = (uint *)(base_addr + 0x3800);
8010901d:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109022:	05 00 38 00 00       	add    $0x3800,%eax
80109027:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  uint *tdbah = (uint *)(base_addr + 0x3804);
8010902a:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010902f:	05 04 38 00 00       	add    $0x3804,%eax
80109034:	89 45 e0             	mov    %eax,-0x20(%ebp)
  uint *tdlen = (uint *)(base_addr + 0x3808);
80109037:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010903c:	05 08 38 00 00       	add    $0x3808,%eax
80109041:	89 45 dc             	mov    %eax,-0x24(%ebp)

  *tdbal = V2P(tx_desc_addr);
80109044:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109047:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
8010904d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109050:	89 10                	mov    %edx,(%eax)
  *tdbah = 0;
80109052:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109055:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *tdlen = sizeof(struct i8254_send_desc)*I8254_SEND_DESC_NUM;
8010905b:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010905e:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  uint *tdh = (uint *)(base_addr + 0x3810);
80109064:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109069:	05 10 38 00 00       	add    $0x3810,%eax
8010906e:	89 45 d8             	mov    %eax,-0x28(%ebp)
  uint *tdt = (uint *)(base_addr + 0x3818);
80109071:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109076:	05 18 38 00 00       	add    $0x3818,%eax
8010907b:	89 45 d4             	mov    %eax,-0x2c(%ebp)
  
  *tdh = 0;
8010907e:	8b 45 d8             	mov    -0x28(%ebp),%eax
80109081:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *tdt = 0;
80109087:	8b 45 d4             	mov    -0x2c(%ebp),%eax
8010908a:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  struct i8254_send_desc *send_desc = (struct i8254_send_desc *)tx_desc_addr;
80109090:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109093:	89 45 d0             	mov    %eax,-0x30(%ebp)
  for(int i=0;i<I8254_SEND_DESC_NUM;i++){
80109096:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010909d:	e9 82 00 00 00       	jmp    80109124 <i8254_init_send+0x12b>
    send_desc[i].padding = 0;
801090a2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090a5:	c1 e0 04             	shl    $0x4,%eax
801090a8:	89 c2                	mov    %eax,%edx
801090aa:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090ad:	01 d0                	add    %edx,%eax
801090af:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
    send_desc[i].len = 0;
801090b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090b9:	c1 e0 04             	shl    $0x4,%eax
801090bc:	89 c2                	mov    %eax,%edx
801090be:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090c1:	01 d0                	add    %edx,%eax
801090c3:	66 c7 40 08 00 00    	movw   $0x0,0x8(%eax)
    send_desc[i].cso = 0;
801090c9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090cc:	c1 e0 04             	shl    $0x4,%eax
801090cf:	89 c2                	mov    %eax,%edx
801090d1:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090d4:	01 d0                	add    %edx,%eax
801090d6:	c6 40 0a 00          	movb   $0x0,0xa(%eax)
    send_desc[i].cmd = 0;
801090da:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090dd:	c1 e0 04             	shl    $0x4,%eax
801090e0:	89 c2                	mov    %eax,%edx
801090e2:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090e5:	01 d0                	add    %edx,%eax
801090e7:	c6 40 0b 00          	movb   $0x0,0xb(%eax)
    send_desc[i].sta = 0;
801090eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090ee:	c1 e0 04             	shl    $0x4,%eax
801090f1:	89 c2                	mov    %eax,%edx
801090f3:	8b 45 d0             	mov    -0x30(%ebp),%eax
801090f6:	01 d0                	add    %edx,%eax
801090f8:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    send_desc[i].css = 0;
801090fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090ff:	c1 e0 04             	shl    $0x4,%eax
80109102:	89 c2                	mov    %eax,%edx
80109104:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109107:	01 d0                	add    %edx,%eax
80109109:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    send_desc[i].special = 0;
8010910d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109110:	c1 e0 04             	shl    $0x4,%eax
80109113:	89 c2                	mov    %eax,%edx
80109115:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109118:	01 d0                	add    %edx,%eax
8010911a:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
  for(int i=0;i<I8254_SEND_DESC_NUM;i++){
80109120:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80109124:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
8010912b:	0f 8e 71 ff ff ff    	jle    801090a2 <i8254_init_send+0xa9>
  }

  for(int i=0;i<(I8254_SEND_DESC_NUM)/2;i++){
80109131:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80109138:	eb 57                	jmp    80109191 <i8254_init_send+0x198>
    uint buf_addr = (uint)kalloc();
8010913a:	e8 4b 9b ff ff       	call   80102c8a <kalloc>
8010913f:	89 45 cc             	mov    %eax,-0x34(%ebp)
    if(buf_addr == 0){
80109142:	83 7d cc 00          	cmpl   $0x0,-0x34(%ebp)
80109146:	75 12                	jne    8010915a <i8254_init_send+0x161>
      cprintf("failed to allocate buffer area\n");
80109148:	83 ec 0c             	sub    $0xc,%esp
8010914b:	68 d8 c5 10 80       	push   $0x8010c5d8
80109150:	e8 9f 72 ff ff       	call   801003f4 <cprintf>
80109155:	83 c4 10             	add    $0x10,%esp
      break;
80109158:	eb 3d                	jmp    80109197 <i8254_init_send+0x19e>
    }
    send_desc[i].buf_addr = V2P(buf_addr);
8010915a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010915d:	c1 e0 04             	shl    $0x4,%eax
80109160:	89 c2                	mov    %eax,%edx
80109162:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109165:	01 d0                	add    %edx,%eax
80109167:	8b 55 cc             	mov    -0x34(%ebp),%edx
8010916a:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80109170:	89 10                	mov    %edx,(%eax)
    send_desc[i+1].buf_addr = V2P(buf_addr + 0x800);
80109172:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109175:	83 c0 01             	add    $0x1,%eax
80109178:	c1 e0 04             	shl    $0x4,%eax
8010917b:	89 c2                	mov    %eax,%edx
8010917d:	8b 45 d0             	mov    -0x30(%ebp),%eax
80109180:	01 d0                	add    %edx,%eax
80109182:	8b 55 cc             	mov    -0x34(%ebp),%edx
80109185:	81 ea 00 f8 ff 7f    	sub    $0x7ffff800,%edx
8010918b:	89 10                	mov    %edx,(%eax)
  for(int i=0;i<(I8254_SEND_DESC_NUM)/2;i++){
8010918d:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80109191:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
80109195:	7e a3                	jle    8010913a <i8254_init_send+0x141>
  }

  uint *tctl = (uint *)(base_addr + 0x400);
80109197:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010919c:	05 00 04 00 00       	add    $0x400,%eax
801091a1:	89 45 c8             	mov    %eax,-0x38(%ebp)
  *tctl = (I8254_TCTL_EN | I8254_TCTL_PSP | I8254_TCTL_COLD | I8254_TCTL_CT);
801091a4:	8b 45 c8             	mov    -0x38(%ebp),%eax
801091a7:	c7 00 fa 00 04 00    	movl   $0x400fa,(%eax)

  uint *tipg = (uint *)(base_addr + 0x410);
801091ad:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801091b2:	05 10 04 00 00       	add    $0x410,%eax
801091b7:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  *tipg = (10 | (10<<10) | (10<<20));
801091ba:	8b 45 c4             	mov    -0x3c(%ebp),%eax
801091bd:	c7 00 0a 28 a0 00    	movl   $0xa0280a,(%eax)
  cprintf("E1000 Transmit Initialize Done\n");
801091c3:	83 ec 0c             	sub    $0xc,%esp
801091c6:	68 18 c6 10 80       	push   $0x8010c618
801091cb:	e8 24 72 ff ff       	call   801003f4 <cprintf>
801091d0:	83 c4 10             	add    $0x10,%esp

}
801091d3:	90                   	nop
801091d4:	c9                   	leave
801091d5:	c3                   	ret

801091d6 <i8254_read_eeprom>:
uint i8254_read_eeprom(uint addr){
801091d6:	55                   	push   %ebp
801091d7:	89 e5                	mov    %esp,%ebp
801091d9:	83 ec 18             	sub    $0x18,%esp
  uint *eerd = (uint *)(base_addr + 0x14);
801091dc:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801091e1:	83 c0 14             	add    $0x14,%eax
801091e4:	89 45 f4             	mov    %eax,-0xc(%ebp)
  *eerd = (((addr & 0xFF) << 8) | 1);
801091e7:	8b 45 08             	mov    0x8(%ebp),%eax
801091ea:	c1 e0 08             	shl    $0x8,%eax
801091ed:	0f b7 c0             	movzwl %ax,%eax
801091f0:	83 c8 01             	or     $0x1,%eax
801091f3:	89 c2                	mov    %eax,%edx
801091f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801091f8:	89 10                	mov    %edx,(%eax)
  while(1){
    cprintf("");
801091fa:	83 ec 0c             	sub    $0xc,%esp
801091fd:	68 38 c6 10 80       	push   $0x8010c638
80109202:	e8 ed 71 ff ff       	call   801003f4 <cprintf>
80109207:	83 c4 10             	add    $0x10,%esp
    volatile uint data = *eerd;
8010920a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010920d:	8b 00                	mov    (%eax),%eax
8010920f:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if((data & (1<<4)) != 0){
80109212:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109215:	83 e0 10             	and    $0x10,%eax
80109218:	85 c0                	test   %eax,%eax
8010921a:	75 02                	jne    8010921e <i8254_read_eeprom+0x48>
  while(1){
8010921c:	eb dc                	jmp    801091fa <i8254_read_eeprom+0x24>
      break;
8010921e:	90                   	nop
    }
  }

  return (*eerd >> 16) & 0xFFFF;
8010921f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109222:	8b 00                	mov    (%eax),%eax
80109224:	c1 e8 10             	shr    $0x10,%eax
}
80109227:	c9                   	leave
80109228:	c3                   	ret

80109229 <i8254_recv>:
void i8254_recv(){
80109229:	55                   	push   %ebp
8010922a:	89 e5                	mov    %esp,%ebp
8010922c:	83 ec 28             	sub    $0x28,%esp
  uint *rdh = (uint *)(base_addr + 0x2810);
8010922f:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109234:	05 10 28 00 00       	add    $0x2810,%eax
80109239:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint *rdt = (uint *)(base_addr + 0x2818);
8010923c:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
80109241:	05 18 28 00 00       	add    $0x2818,%eax
80109246:	89 45 f0             	mov    %eax,-0x10(%ebp)
//  uint *torl = (uint *)(base_addr + 0x40C0);
//  uint *tpr = (uint *)(base_addr + 0x40D0);
//  uint *icr = (uint *)(base_addr + 0xC0);
  uint *rdbal = (uint *)(base_addr + 0x2800);
80109249:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
8010924e:	05 00 28 00 00       	add    $0x2800,%eax
80109253:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct i8254_recv_desc *recv_desc = (struct i8254_recv_desc *)(P2V(*rdbal));
80109256:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109259:	8b 00                	mov    (%eax),%eax
8010925b:	05 00 00 00 80       	add    $0x80000000,%eax
80109260:	89 45 e8             	mov    %eax,-0x18(%ebp)
  while(1){
    int rx_available = (I8254_RECV_DESC_NUM - *rdt + *rdh)%I8254_RECV_DESC_NUM;
80109263:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109266:	8b 10                	mov    (%eax),%edx
80109268:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010926b:	8b 00                	mov    (%eax),%eax
8010926d:	29 c2                	sub    %eax,%edx
8010926f:	89 d0                	mov    %edx,%eax
80109271:	25 ff 00 00 00       	and    $0xff,%eax
80109276:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(rx_available > 0){
80109279:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
8010927d:	7e 37                	jle    801092b6 <i8254_recv+0x8d>
      uint buffer_addr = P2V_WO(recv_desc[*rdt].buf_addr);
8010927f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109282:	8b 00                	mov    (%eax),%eax
80109284:	c1 e0 04             	shl    $0x4,%eax
80109287:	89 c2                	mov    %eax,%edx
80109289:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010928c:	01 d0                	add    %edx,%eax
8010928e:	8b 00                	mov    (%eax),%eax
80109290:	05 00 00 00 80       	add    $0x80000000,%eax
80109295:	89 45 e0             	mov    %eax,-0x20(%ebp)
      *rdt = (*rdt + 1)%I8254_RECV_DESC_NUM;
80109298:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010929b:	8b 00                	mov    (%eax),%eax
8010929d:	83 c0 01             	add    $0x1,%eax
801092a0:	0f b6 d0             	movzbl %al,%edx
801092a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801092a6:	89 10                	mov    %edx,(%eax)
      eth_proc(buffer_addr);
801092a8:	83 ec 0c             	sub    $0xc,%esp
801092ab:	ff 75 e0             	push   -0x20(%ebp)
801092ae:	e8 13 09 00 00       	call   80109bc6 <eth_proc>
801092b3:	83 c4 10             	add    $0x10,%esp
    }
    if(*rdt == *rdh) {
801092b6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801092b9:	8b 10                	mov    (%eax),%edx
801092bb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801092be:	8b 00                	mov    (%eax),%eax
801092c0:	39 c2                	cmp    %eax,%edx
801092c2:	75 9f                	jne    80109263 <i8254_recv+0x3a>
      (*rdt)--;
801092c4:	8b 45 f0             	mov    -0x10(%ebp),%eax
801092c7:	8b 00                	mov    (%eax),%eax
801092c9:	8d 50 ff             	lea    -0x1(%eax),%edx
801092cc:	8b 45 f0             	mov    -0x10(%ebp),%eax
801092cf:	89 10                	mov    %edx,(%eax)
  while(1){
801092d1:	eb 90                	jmp    80109263 <i8254_recv+0x3a>

801092d3 <i8254_send>:
    }
  }
}

int i8254_send(const uint pkt_addr,uint len){
801092d3:	55                   	push   %ebp
801092d4:	89 e5                	mov    %esp,%ebp
801092d6:	83 ec 28             	sub    $0x28,%esp
  uint *tdh = (uint *)(base_addr + 0x3810);
801092d9:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801092de:	05 10 38 00 00       	add    $0x3810,%eax
801092e3:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint *tdt = (uint *)(base_addr + 0x3818);
801092e6:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801092eb:	05 18 38 00 00       	add    $0x3818,%eax
801092f0:	89 45 f0             	mov    %eax,-0x10(%ebp)
  uint *tdbal = (uint *)(base_addr + 0x3800);
801092f3:	a1 bc 9f 11 80       	mov    0x80119fbc,%eax
801092f8:	05 00 38 00 00       	add    $0x3800,%eax
801092fd:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct i8254_send_desc *txdesc = (struct i8254_send_desc *)P2V_WO(*tdbal);
80109300:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109303:	8b 00                	mov    (%eax),%eax
80109305:	05 00 00 00 80       	add    $0x80000000,%eax
8010930a:	89 45 e8             	mov    %eax,-0x18(%ebp)
  int tx_available = I8254_SEND_DESC_NUM - ((I8254_SEND_DESC_NUM - *tdh + *tdt) % I8254_SEND_DESC_NUM);
8010930d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109310:	8b 10                	mov    (%eax),%edx
80109312:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109315:	8b 00                	mov    (%eax),%eax
80109317:	29 c2                	sub    %eax,%edx
80109319:	0f b6 c2             	movzbl %dl,%eax
8010931c:	ba 00 01 00 00       	mov    $0x100,%edx
80109321:	29 c2                	sub    %eax,%edx
80109323:	89 55 e4             	mov    %edx,-0x1c(%ebp)
  uint index = *tdt%I8254_SEND_DESC_NUM;
80109326:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109329:	8b 00                	mov    (%eax),%eax
8010932b:	25 ff 00 00 00       	and    $0xff,%eax
80109330:	89 45 e0             	mov    %eax,-0x20(%ebp)
  if(tx_available > 0) {
80109333:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80109337:	0f 8e a8 00 00 00    	jle    801093e5 <i8254_send+0x112>
    memmove(P2V_WO((void *)txdesc[index].buf_addr),(void *)pkt_addr,len);
8010933d:	8b 45 08             	mov    0x8(%ebp),%eax
80109340:	8b 55 e0             	mov    -0x20(%ebp),%edx
80109343:	89 d1                	mov    %edx,%ecx
80109345:	c1 e1 04             	shl    $0x4,%ecx
80109348:	8b 55 e8             	mov    -0x18(%ebp),%edx
8010934b:	01 ca                	add    %ecx,%edx
8010934d:	8b 12                	mov    (%edx),%edx
8010934f:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80109355:	83 ec 04             	sub    $0x4,%esp
80109358:	ff 75 0c             	push   0xc(%ebp)
8010935b:	50                   	push   %eax
8010935c:	52                   	push   %edx
8010935d:	e8 3c be ff ff       	call   8010519e <memmove>
80109362:	83 c4 10             	add    $0x10,%esp
    txdesc[index].len = len;
80109365:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109368:	c1 e0 04             	shl    $0x4,%eax
8010936b:	89 c2                	mov    %eax,%edx
8010936d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109370:	01 d0                	add    %edx,%eax
80109372:	8b 55 0c             	mov    0xc(%ebp),%edx
80109375:	66 89 50 08          	mov    %dx,0x8(%eax)
    txdesc[index].sta = 0;
80109379:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010937c:	c1 e0 04             	shl    $0x4,%eax
8010937f:	89 c2                	mov    %eax,%edx
80109381:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109384:	01 d0                	add    %edx,%eax
80109386:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    txdesc[index].css = 0;
8010938a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010938d:	c1 e0 04             	shl    $0x4,%eax
80109390:	89 c2                	mov    %eax,%edx
80109392:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109395:	01 d0                	add    %edx,%eax
80109397:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    txdesc[index].cmd = 0xb;
8010939b:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010939e:	c1 e0 04             	shl    $0x4,%eax
801093a1:	89 c2                	mov    %eax,%edx
801093a3:	8b 45 e8             	mov    -0x18(%ebp),%eax
801093a6:	01 d0                	add    %edx,%eax
801093a8:	c6 40 0b 0b          	movb   $0xb,0xb(%eax)
    txdesc[index].special = 0;
801093ac:	8b 45 e0             	mov    -0x20(%ebp),%eax
801093af:	c1 e0 04             	shl    $0x4,%eax
801093b2:	89 c2                	mov    %eax,%edx
801093b4:	8b 45 e8             	mov    -0x18(%ebp),%eax
801093b7:	01 d0                	add    %edx,%eax
801093b9:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
    txdesc[index].cso = 0;
801093bf:	8b 45 e0             	mov    -0x20(%ebp),%eax
801093c2:	c1 e0 04             	shl    $0x4,%eax
801093c5:	89 c2                	mov    %eax,%edx
801093c7:	8b 45 e8             	mov    -0x18(%ebp),%eax
801093ca:	01 d0                	add    %edx,%eax
801093cc:	c6 40 0a 00          	movb   $0x0,0xa(%eax)
    *tdt = (*tdt + 1)%I8254_SEND_DESC_NUM;
801093d0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801093d3:	8b 00                	mov    (%eax),%eax
801093d5:	83 c0 01             	add    $0x1,%eax
801093d8:	0f b6 d0             	movzbl %al,%edx
801093db:	8b 45 f0             	mov    -0x10(%ebp),%eax
801093de:	89 10                	mov    %edx,(%eax)
    return len;
801093e0:	8b 45 0c             	mov    0xc(%ebp),%eax
801093e3:	eb 05                	jmp    801093ea <i8254_send+0x117>
  }else{
    return -1;
801093e5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
  return 0;
}
801093ea:	c9                   	leave
801093eb:	c3                   	ret

801093ec <i8254_intr>:

void i8254_intr(){
801093ec:	55                   	push   %ebp
801093ed:	89 e5                	mov    %esp,%ebp
  *intr_addr = 0xEEEEEE;
801093ef:	a1 c8 9f 11 80       	mov    0x80119fc8,%eax
801093f4:	c7 00 ee ee ee 00    	movl   $0xeeeeee,(%eax)
}
801093fa:	90                   	nop
801093fb:	5d                   	pop    %ebp
801093fc:	c3                   	ret

801093fd <arp_proc>:
extern uchar mac_addr[6];
extern uchar my_ip[4];

struct arp_entry arp_table[ARP_TABLE_MAX] = {0};

int arp_proc(uint buffer_addr){
801093fd:	55                   	push   %ebp
801093fe:	89 e5                	mov    %esp,%ebp
80109400:	83 ec 18             	sub    $0x18,%esp
  struct arp_pkt *arp_p = (struct arp_pkt *)(buffer_addr);
80109403:	8b 45 08             	mov    0x8(%ebp),%eax
80109406:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(arp_p->hrd_type != ARP_HARDWARE_TYPE) return -1;
80109409:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010940c:	0f b7 00             	movzwl (%eax),%eax
8010940f:	66 3d 00 01          	cmp    $0x100,%ax
80109413:	74 0a                	je     8010941f <arp_proc+0x22>
80109415:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010941a:	e9 4f 01 00 00       	jmp    8010956e <arp_proc+0x171>
  if(arp_p->pro_type != ARP_PROTOCOL_TYPE) return -1;
8010941f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109422:	0f b7 40 02          	movzwl 0x2(%eax),%eax
80109426:	66 83 f8 08          	cmp    $0x8,%ax
8010942a:	74 0a                	je     80109436 <arp_proc+0x39>
8010942c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80109431:	e9 38 01 00 00       	jmp    8010956e <arp_proc+0x171>
  if(arp_p->hrd_len != 6) return -1;
80109436:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109439:	0f b6 40 04          	movzbl 0x4(%eax),%eax
8010943d:	3c 06                	cmp    $0x6,%al
8010943f:	74 0a                	je     8010944b <arp_proc+0x4e>
80109441:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80109446:	e9 23 01 00 00       	jmp    8010956e <arp_proc+0x171>
  if(arp_p->pro_len != 4) return -1;
8010944b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010944e:	0f b6 40 05          	movzbl 0x5(%eax),%eax
80109452:	3c 04                	cmp    $0x4,%al
80109454:	74 0a                	je     80109460 <arp_proc+0x63>
80109456:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010945b:	e9 0e 01 00 00       	jmp    8010956e <arp_proc+0x171>
  if(memcmp(my_ip,arp_p->dst_ip,4) != 0 && memcmp(my_ip,arp_p->src_ip,4) != 0) return -1;
80109460:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109463:	83 c0 18             	add    $0x18,%eax
80109466:	83 ec 04             	sub    $0x4,%esp
80109469:	6a 04                	push   $0x4
8010946b:	50                   	push   %eax
8010946c:	68 04 f5 10 80       	push   $0x8010f504
80109471:	e8 d0 bc ff ff       	call   80105146 <memcmp>
80109476:	83 c4 10             	add    $0x10,%esp
80109479:	85 c0                	test   %eax,%eax
8010947b:	74 27                	je     801094a4 <arp_proc+0xa7>
8010947d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109480:	83 c0 0e             	add    $0xe,%eax
80109483:	83 ec 04             	sub    $0x4,%esp
80109486:	6a 04                	push   $0x4
80109488:	50                   	push   %eax
80109489:	68 04 f5 10 80       	push   $0x8010f504
8010948e:	e8 b3 bc ff ff       	call   80105146 <memcmp>
80109493:	83 c4 10             	add    $0x10,%esp
80109496:	85 c0                	test   %eax,%eax
80109498:	74 0a                	je     801094a4 <arp_proc+0xa7>
8010949a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010949f:	e9 ca 00 00 00       	jmp    8010956e <arp_proc+0x171>
  if(arp_p->op == ARP_OPS_REQUEST && memcmp(my_ip,arp_p->dst_ip,4) == 0){
801094a4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801094a7:	0f b7 40 06          	movzwl 0x6(%eax),%eax
801094ab:	66 3d 00 01          	cmp    $0x100,%ax
801094af:	75 69                	jne    8010951a <arp_proc+0x11d>
801094b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801094b4:	83 c0 18             	add    $0x18,%eax
801094b7:	83 ec 04             	sub    $0x4,%esp
801094ba:	6a 04                	push   $0x4
801094bc:	50                   	push   %eax
801094bd:	68 04 f5 10 80       	push   $0x8010f504
801094c2:	e8 7f bc ff ff       	call   80105146 <memcmp>
801094c7:	83 c4 10             	add    $0x10,%esp
801094ca:	85 c0                	test   %eax,%eax
801094cc:	75 4c                	jne    8010951a <arp_proc+0x11d>
    uint send = (uint)kalloc();
801094ce:	e8 b7 97 ff ff       	call   80102c8a <kalloc>
801094d3:	89 45 f0             	mov    %eax,-0x10(%ebp)
    uint send_size=0;
801094d6:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
    arp_reply_pkt_create(arp_p,send,&send_size);
801094dd:	83 ec 04             	sub    $0x4,%esp
801094e0:	8d 45 ec             	lea    -0x14(%ebp),%eax
801094e3:	50                   	push   %eax
801094e4:	ff 75 f0             	push   -0x10(%ebp)
801094e7:	ff 75 f4             	push   -0xc(%ebp)
801094ea:	e8 1f 04 00 00       	call   8010990e <arp_reply_pkt_create>
801094ef:	83 c4 10             	add    $0x10,%esp
    i8254_send(send,send_size);
801094f2:	8b 45 ec             	mov    -0x14(%ebp),%eax
801094f5:	83 ec 08             	sub    $0x8,%esp
801094f8:	50                   	push   %eax
801094f9:	ff 75 f0             	push   -0x10(%ebp)
801094fc:	e8 d2 fd ff ff       	call   801092d3 <i8254_send>
80109501:	83 c4 10             	add    $0x10,%esp
    kfree((char *)send);
80109504:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109507:	83 ec 0c             	sub    $0xc,%esp
8010950a:	50                   	push   %eax
8010950b:	e8 e0 96 ff ff       	call   80102bf0 <kfree>
80109510:	83 c4 10             	add    $0x10,%esp
    return ARP_CREATED_REPLY;
80109513:	b8 02 00 00 00       	mov    $0x2,%eax
80109518:	eb 54                	jmp    8010956e <arp_proc+0x171>
  }else if(arp_p->op == ARP_OPS_REPLY && memcmp(my_ip,arp_p->dst_ip,4) == 0){
8010951a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010951d:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109521:	66 3d 00 02          	cmp    $0x200,%ax
80109525:	75 42                	jne    80109569 <arp_proc+0x16c>
80109527:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010952a:	83 c0 18             	add    $0x18,%eax
8010952d:	83 ec 04             	sub    $0x4,%esp
80109530:	6a 04                	push   $0x4
80109532:	50                   	push   %eax
80109533:	68 04 f5 10 80       	push   $0x8010f504
80109538:	e8 09 bc ff ff       	call   80105146 <memcmp>
8010953d:	83 c4 10             	add    $0x10,%esp
80109540:	85 c0                	test   %eax,%eax
80109542:	75 25                	jne    80109569 <arp_proc+0x16c>
    cprintf("ARP TABLE UPDATED\n");
80109544:	83 ec 0c             	sub    $0xc,%esp
80109547:	68 3c c6 10 80       	push   $0x8010c63c
8010954c:	e8 a3 6e ff ff       	call   801003f4 <cprintf>
80109551:	83 c4 10             	add    $0x10,%esp
    arp_table_update(arp_p);
80109554:	83 ec 0c             	sub    $0xc,%esp
80109557:	ff 75 f4             	push   -0xc(%ebp)
8010955a:	e8 af 01 00 00       	call   8010970e <arp_table_update>
8010955f:	83 c4 10             	add    $0x10,%esp
    return ARP_UPDATED_TABLE;
80109562:	b8 01 00 00 00       	mov    $0x1,%eax
80109567:	eb 05                	jmp    8010956e <arp_proc+0x171>
  }else{
    return -1;
80109569:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
}
8010956e:	c9                   	leave
8010956f:	c3                   	ret

80109570 <arp_scan>:

void arp_scan(){
80109570:	55                   	push   %ebp
80109571:	89 e5                	mov    %esp,%ebp
80109573:	83 ec 18             	sub    $0x18,%esp
  uint send_size;
  for(int i=0;i<256;i++){
80109576:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010957d:	eb 6f                	jmp    801095ee <arp_scan+0x7e>
    uint send = (uint)kalloc();
8010957f:	e8 06 97 ff ff       	call   80102c8a <kalloc>
80109584:	89 45 ec             	mov    %eax,-0x14(%ebp)
    arp_broadcast(send,&send_size,i);
80109587:	83 ec 04             	sub    $0x4,%esp
8010958a:	ff 75 f4             	push   -0xc(%ebp)
8010958d:	8d 45 e8             	lea    -0x18(%ebp),%eax
80109590:	50                   	push   %eax
80109591:	ff 75 ec             	push   -0x14(%ebp)
80109594:	e8 62 00 00 00       	call   801095fb <arp_broadcast>
80109599:	83 c4 10             	add    $0x10,%esp
    uint res = i8254_send(send,send_size);
8010959c:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010959f:	83 ec 08             	sub    $0x8,%esp
801095a2:	50                   	push   %eax
801095a3:	ff 75 ec             	push   -0x14(%ebp)
801095a6:	e8 28 fd ff ff       	call   801092d3 <i8254_send>
801095ab:	83 c4 10             	add    $0x10,%esp
801095ae:	89 45 f0             	mov    %eax,-0x10(%ebp)
    while(res == -1){
801095b1:	eb 22                	jmp    801095d5 <arp_scan+0x65>
      microdelay(1);
801095b3:	83 ec 0c             	sub    $0xc,%esp
801095b6:	6a 01                	push   $0x1
801095b8:	e8 5e 9a ff ff       	call   8010301b <microdelay>
801095bd:	83 c4 10             	add    $0x10,%esp
      res = i8254_send(send,send_size);
801095c0:	8b 45 e8             	mov    -0x18(%ebp),%eax
801095c3:	83 ec 08             	sub    $0x8,%esp
801095c6:	50                   	push   %eax
801095c7:	ff 75 ec             	push   -0x14(%ebp)
801095ca:	e8 04 fd ff ff       	call   801092d3 <i8254_send>
801095cf:	83 c4 10             	add    $0x10,%esp
801095d2:	89 45 f0             	mov    %eax,-0x10(%ebp)
    while(res == -1){
801095d5:	83 7d f0 ff          	cmpl   $0xffffffff,-0x10(%ebp)
801095d9:	74 d8                	je     801095b3 <arp_scan+0x43>
    }
    kfree((char *)send);
801095db:	8b 45 ec             	mov    -0x14(%ebp),%eax
801095de:	83 ec 0c             	sub    $0xc,%esp
801095e1:	50                   	push   %eax
801095e2:	e8 09 96 ff ff       	call   80102bf0 <kfree>
801095e7:	83 c4 10             	add    $0x10,%esp
  for(int i=0;i<256;i++){
801095ea:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801095ee:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
801095f5:	7e 88                	jle    8010957f <arp_scan+0xf>
  }
}
801095f7:	90                   	nop
801095f8:	90                   	nop
801095f9:	c9                   	leave
801095fa:	c3                   	ret

801095fb <arp_broadcast>:

void arp_broadcast(uint send,uint *send_size,uint ip){
801095fb:	55                   	push   %ebp
801095fc:	89 e5                	mov    %esp,%ebp
801095fe:	83 ec 28             	sub    $0x28,%esp
  uchar dst_ip[4] = {10,0,1,ip};
80109601:	c6 45 ec 0a          	movb   $0xa,-0x14(%ebp)
80109605:	c6 45 ed 00          	movb   $0x0,-0x13(%ebp)
80109609:	c6 45 ee 01          	movb   $0x1,-0x12(%ebp)
8010960d:	8b 45 10             	mov    0x10(%ebp),%eax
80109610:	88 45 ef             	mov    %al,-0x11(%ebp)
  uchar dst_mac_eth[6] = {0xff,0xff,0xff,0xff,0xff,0xff};
80109613:	c7 45 e6 ff ff ff ff 	movl   $0xffffffff,-0x1a(%ebp)
8010961a:	66 c7 45 ea ff ff    	movw   $0xffff,-0x16(%ebp)
  uchar dst_mac_arp[6] = {0,0,0,0,0,0};
80109620:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
80109627:	66 c7 45 e4 00 00    	movw   $0x0,-0x1c(%ebp)
  
  *send_size = sizeof(struct eth_pkt) + sizeof(struct arp_pkt);
8010962d:	8b 45 0c             	mov    0xc(%ebp),%eax
80109630:	c7 00 2c 00 00 00    	movl   $0x2c,(%eax)

  struct eth_pkt *reply_eth = (struct eth_pkt *)send;
80109636:	8b 45 08             	mov    0x8(%ebp),%eax
80109639:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct arp_pkt *reply_arp = (struct arp_pkt *)(send + sizeof(struct eth_pkt));
8010963c:	8b 45 08             	mov    0x8(%ebp),%eax
8010963f:	83 c0 0e             	add    $0xe,%eax
80109642:	89 45 f0             	mov    %eax,-0x10(%ebp)
  
  reply_eth->type[0] = 0x08;
80109645:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109648:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  reply_eth->type[1] = 0x06;
8010964c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010964f:	c6 40 0d 06          	movb   $0x6,0xd(%eax)
  memmove(reply_eth->dst_mac,dst_mac_eth,6);
80109653:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109656:	83 ec 04             	sub    $0x4,%esp
80109659:	6a 06                	push   $0x6
8010965b:	8d 55 e6             	lea    -0x1a(%ebp),%edx
8010965e:	52                   	push   %edx
8010965f:	50                   	push   %eax
80109660:	e8 39 bb ff ff       	call   8010519e <memmove>
80109665:	83 c4 10             	add    $0x10,%esp
  memmove(reply_eth->src_mac,mac_addr,6);
80109668:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010966b:	83 c0 06             	add    $0x6,%eax
8010966e:	83 ec 04             	sub    $0x4,%esp
80109671:	6a 06                	push   $0x6
80109673:	68 c0 9f 11 80       	push   $0x80119fc0
80109678:	50                   	push   %eax
80109679:	e8 20 bb ff ff       	call   8010519e <memmove>
8010967e:	83 c4 10             	add    $0x10,%esp

  reply_arp->hrd_type = ARP_HARDWARE_TYPE;
80109681:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109684:	66 c7 00 00 01       	movw   $0x100,(%eax)
  reply_arp->pro_type = ARP_PROTOCOL_TYPE;
80109689:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010968c:	66 c7 40 02 08 00    	movw   $0x8,0x2(%eax)
  reply_arp->hrd_len = 6;
80109692:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109695:	c6 40 04 06          	movb   $0x6,0x4(%eax)
  reply_arp->pro_len = 4;
80109699:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010969c:	c6 40 05 04          	movb   $0x4,0x5(%eax)
  reply_arp->op = ARP_OPS_REQUEST;
801096a0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801096a3:	66 c7 40 06 00 01    	movw   $0x100,0x6(%eax)
  memmove(reply_arp->dst_mac,dst_mac_arp,6);
801096a9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801096ac:	8d 50 12             	lea    0x12(%eax),%edx
801096af:	83 ec 04             	sub    $0x4,%esp
801096b2:	6a 06                	push   $0x6
801096b4:	8d 45 e0             	lea    -0x20(%ebp),%eax
801096b7:	50                   	push   %eax
801096b8:	52                   	push   %edx
801096b9:	e8 e0 ba ff ff       	call   8010519e <memmove>
801096be:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->dst_ip,dst_ip,4);
801096c1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801096c4:	8d 50 18             	lea    0x18(%eax),%edx
801096c7:	83 ec 04             	sub    $0x4,%esp
801096ca:	6a 04                	push   $0x4
801096cc:	8d 45 ec             	lea    -0x14(%ebp),%eax
801096cf:	50                   	push   %eax
801096d0:	52                   	push   %edx
801096d1:	e8 c8 ba ff ff       	call   8010519e <memmove>
801096d6:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_mac,mac_addr,6);
801096d9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801096dc:	83 c0 08             	add    $0x8,%eax
801096df:	83 ec 04             	sub    $0x4,%esp
801096e2:	6a 06                	push   $0x6
801096e4:	68 c0 9f 11 80       	push   $0x80119fc0
801096e9:	50                   	push   %eax
801096ea:	e8 af ba ff ff       	call   8010519e <memmove>
801096ef:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_ip,my_ip,4);
801096f2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801096f5:	83 c0 0e             	add    $0xe,%eax
801096f8:	83 ec 04             	sub    $0x4,%esp
801096fb:	6a 04                	push   $0x4
801096fd:	68 04 f5 10 80       	push   $0x8010f504
80109702:	50                   	push   %eax
80109703:	e8 96 ba ff ff       	call   8010519e <memmove>
80109708:	83 c4 10             	add    $0x10,%esp
}
8010970b:	90                   	nop
8010970c:	c9                   	leave
8010970d:	c3                   	ret

8010970e <arp_table_update>:

void arp_table_update(struct arp_pkt *recv_arp){
8010970e:	55                   	push   %ebp
8010970f:	89 e5                	mov    %esp,%ebp
80109711:	83 ec 18             	sub    $0x18,%esp
  int index = arp_table_search(recv_arp->src_ip);
80109714:	8b 45 08             	mov    0x8(%ebp),%eax
80109717:	83 c0 0e             	add    $0xe,%eax
8010971a:	83 ec 0c             	sub    $0xc,%esp
8010971d:	50                   	push   %eax
8010971e:	e8 bc 00 00 00       	call   801097df <arp_table_search>
80109723:	83 c4 10             	add    $0x10,%esp
80109726:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(index > -1){
80109729:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010972d:	78 2d                	js     8010975c <arp_table_update+0x4e>
    memmove(arp_table[index].mac,recv_arp->src_mac,6);
8010972f:	8b 45 08             	mov    0x8(%ebp),%eax
80109732:	8d 48 08             	lea    0x8(%eax),%ecx
80109735:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109738:	89 d0                	mov    %edx,%eax
8010973a:	c1 e0 02             	shl    $0x2,%eax
8010973d:	01 d0                	add    %edx,%eax
8010973f:	01 c0                	add    %eax,%eax
80109741:	01 d0                	add    %edx,%eax
80109743:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
80109748:	83 c0 04             	add    $0x4,%eax
8010974b:	83 ec 04             	sub    $0x4,%esp
8010974e:	6a 06                	push   $0x6
80109750:	51                   	push   %ecx
80109751:	50                   	push   %eax
80109752:	e8 47 ba ff ff       	call   8010519e <memmove>
80109757:	83 c4 10             	add    $0x10,%esp
8010975a:	eb 70                	jmp    801097cc <arp_table_update+0xbe>
  }else{
    index += 1;
8010975c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    index = -index;
80109760:	f7 5d f4             	negl   -0xc(%ebp)
    memmove(arp_table[index].mac,recv_arp->src_mac,6);
80109763:	8b 45 08             	mov    0x8(%ebp),%eax
80109766:	8d 48 08             	lea    0x8(%eax),%ecx
80109769:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010976c:	89 d0                	mov    %edx,%eax
8010976e:	c1 e0 02             	shl    $0x2,%eax
80109771:	01 d0                	add    %edx,%eax
80109773:	01 c0                	add    %eax,%eax
80109775:	01 d0                	add    %edx,%eax
80109777:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
8010977c:	83 c0 04             	add    $0x4,%eax
8010977f:	83 ec 04             	sub    $0x4,%esp
80109782:	6a 06                	push   $0x6
80109784:	51                   	push   %ecx
80109785:	50                   	push   %eax
80109786:	e8 13 ba ff ff       	call   8010519e <memmove>
8010978b:	83 c4 10             	add    $0x10,%esp
    memmove(arp_table[index].ip,recv_arp->src_ip,4);
8010978e:	8b 45 08             	mov    0x8(%ebp),%eax
80109791:	8d 48 0e             	lea    0xe(%eax),%ecx
80109794:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109797:	89 d0                	mov    %edx,%eax
80109799:	c1 e0 02             	shl    $0x2,%eax
8010979c:	01 d0                	add    %edx,%eax
8010979e:	01 c0                	add    %eax,%eax
801097a0:	01 d0                	add    %edx,%eax
801097a2:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
801097a7:	83 ec 04             	sub    $0x4,%esp
801097aa:	6a 04                	push   $0x4
801097ac:	51                   	push   %ecx
801097ad:	50                   	push   %eax
801097ae:	e8 eb b9 ff ff       	call   8010519e <memmove>
801097b3:	83 c4 10             	add    $0x10,%esp
    arp_table[index].use = 1;
801097b6:	8b 55 f4             	mov    -0xc(%ebp),%edx
801097b9:	89 d0                	mov    %edx,%eax
801097bb:	c1 e0 02             	shl    $0x2,%eax
801097be:	01 d0                	add    %edx,%eax
801097c0:	01 c0                	add    %eax,%eax
801097c2:	01 d0                	add    %edx,%eax
801097c4:	05 ea 9f 11 80       	add    $0x80119fea,%eax
801097c9:	c6 00 01             	movb   $0x1,(%eax)
  }
  print_arp_table(arp_table);
801097cc:	83 ec 0c             	sub    $0xc,%esp
801097cf:	68 e0 9f 11 80       	push   $0x80119fe0
801097d4:	e8 83 00 00 00       	call   8010985c <print_arp_table>
801097d9:	83 c4 10             	add    $0x10,%esp
}
801097dc:	90                   	nop
801097dd:	c9                   	leave
801097de:	c3                   	ret

801097df <arp_table_search>:

int arp_table_search(uchar *ip){
801097df:	55                   	push   %ebp
801097e0:	89 e5                	mov    %esp,%ebp
801097e2:	83 ec 18             	sub    $0x18,%esp
  int empty=1;
801097e5:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
  for(int i=0;i<ARP_TABLE_MAX;i++){
801097ec:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801097f3:	eb 59                	jmp    8010984e <arp_table_search+0x6f>
    if(memcmp(arp_table[i].ip,ip,4) == 0){
801097f5:	8b 55 f0             	mov    -0x10(%ebp),%edx
801097f8:	89 d0                	mov    %edx,%eax
801097fa:	c1 e0 02             	shl    $0x2,%eax
801097fd:	01 d0                	add    %edx,%eax
801097ff:	01 c0                	add    %eax,%eax
80109801:	01 d0                	add    %edx,%eax
80109803:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
80109808:	83 ec 04             	sub    $0x4,%esp
8010980b:	6a 04                	push   $0x4
8010980d:	ff 75 08             	push   0x8(%ebp)
80109810:	50                   	push   %eax
80109811:	e8 30 b9 ff ff       	call   80105146 <memcmp>
80109816:	83 c4 10             	add    $0x10,%esp
80109819:	85 c0                	test   %eax,%eax
8010981b:	75 05                	jne    80109822 <arp_table_search+0x43>
      return i;
8010981d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109820:	eb 38                	jmp    8010985a <arp_table_search+0x7b>
    }
    if(arp_table[i].use == 0 && empty == 1){
80109822:	8b 55 f0             	mov    -0x10(%ebp),%edx
80109825:	89 d0                	mov    %edx,%eax
80109827:	c1 e0 02             	shl    $0x2,%eax
8010982a:	01 d0                	add    %edx,%eax
8010982c:	01 c0                	add    %eax,%eax
8010982e:	01 d0                	add    %edx,%eax
80109830:	05 ea 9f 11 80       	add    $0x80119fea,%eax
80109835:	0f b6 00             	movzbl (%eax),%eax
80109838:	84 c0                	test   %al,%al
8010983a:	75 0e                	jne    8010984a <arp_table_search+0x6b>
8010983c:	83 7d f4 01          	cmpl   $0x1,-0xc(%ebp)
80109840:	75 08                	jne    8010984a <arp_table_search+0x6b>
      empty = -i;
80109842:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109845:	f7 d8                	neg    %eax
80109847:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(int i=0;i<ARP_TABLE_MAX;i++){
8010984a:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
8010984e:	83 7d f0 3f          	cmpl   $0x3f,-0x10(%ebp)
80109852:	7e a1                	jle    801097f5 <arp_table_search+0x16>
    }
  }
  return empty-1;
80109854:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109857:	83 e8 01             	sub    $0x1,%eax
}
8010985a:	c9                   	leave
8010985b:	c3                   	ret

8010985c <print_arp_table>:

void print_arp_table(){
8010985c:	55                   	push   %ebp
8010985d:	89 e5                	mov    %esp,%ebp
8010985f:	83 ec 18             	sub    $0x18,%esp
  for(int i=0;i < ARP_TABLE_MAX;i++){
80109862:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80109869:	e9 92 00 00 00       	jmp    80109900 <print_arp_table+0xa4>
    if(arp_table[i].use != 0){
8010986e:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109871:	89 d0                	mov    %edx,%eax
80109873:	c1 e0 02             	shl    $0x2,%eax
80109876:	01 d0                	add    %edx,%eax
80109878:	01 c0                	add    %eax,%eax
8010987a:	01 d0                	add    %edx,%eax
8010987c:	05 ea 9f 11 80       	add    $0x80119fea,%eax
80109881:	0f b6 00             	movzbl (%eax),%eax
80109884:	84 c0                	test   %al,%al
80109886:	74 74                	je     801098fc <print_arp_table+0xa0>
      cprintf("Entry Num: %d ",i);
80109888:	83 ec 08             	sub    $0x8,%esp
8010988b:	ff 75 f4             	push   -0xc(%ebp)
8010988e:	68 4f c6 10 80       	push   $0x8010c64f
80109893:	e8 5c 6b ff ff       	call   801003f4 <cprintf>
80109898:	83 c4 10             	add    $0x10,%esp
      print_ipv4(arp_table[i].ip);
8010989b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010989e:	89 d0                	mov    %edx,%eax
801098a0:	c1 e0 02             	shl    $0x2,%eax
801098a3:	01 d0                	add    %edx,%eax
801098a5:	01 c0                	add    %eax,%eax
801098a7:	01 d0                	add    %edx,%eax
801098a9:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
801098ae:	83 ec 0c             	sub    $0xc,%esp
801098b1:	50                   	push   %eax
801098b2:	e8 54 02 00 00       	call   80109b0b <print_ipv4>
801098b7:	83 c4 10             	add    $0x10,%esp
      cprintf(" ");
801098ba:	83 ec 0c             	sub    $0xc,%esp
801098bd:	68 5e c6 10 80       	push   $0x8010c65e
801098c2:	e8 2d 6b ff ff       	call   801003f4 <cprintf>
801098c7:	83 c4 10             	add    $0x10,%esp
      print_mac(arp_table[i].mac);
801098ca:	8b 55 f4             	mov    -0xc(%ebp),%edx
801098cd:	89 d0                	mov    %edx,%eax
801098cf:	c1 e0 02             	shl    $0x2,%eax
801098d2:	01 d0                	add    %edx,%eax
801098d4:	01 c0                	add    %eax,%eax
801098d6:	01 d0                	add    %edx,%eax
801098d8:	05 e0 9f 11 80       	add    $0x80119fe0,%eax
801098dd:	83 c0 04             	add    $0x4,%eax
801098e0:	83 ec 0c             	sub    $0xc,%esp
801098e3:	50                   	push   %eax
801098e4:	e8 70 02 00 00       	call   80109b59 <print_mac>
801098e9:	83 c4 10             	add    $0x10,%esp
      cprintf("\n");
801098ec:	83 ec 0c             	sub    $0xc,%esp
801098ef:	68 60 c6 10 80       	push   $0x8010c660
801098f4:	e8 fb 6a ff ff       	call   801003f4 <cprintf>
801098f9:	83 c4 10             	add    $0x10,%esp
  for(int i=0;i < ARP_TABLE_MAX;i++){
801098fc:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80109900:	83 7d f4 3f          	cmpl   $0x3f,-0xc(%ebp)
80109904:	0f 8e 64 ff ff ff    	jle    8010986e <print_arp_table+0x12>
    }
  }
}
8010990a:	90                   	nop
8010990b:	90                   	nop
8010990c:	c9                   	leave
8010990d:	c3                   	ret

8010990e <arp_reply_pkt_create>:


void arp_reply_pkt_create(struct arp_pkt *arp_recv,uint send,uint *send_size){
8010990e:	55                   	push   %ebp
8010990f:	89 e5                	mov    %esp,%ebp
80109911:	83 ec 18             	sub    $0x18,%esp
  *send_size = sizeof(struct eth_pkt) + sizeof(struct arp_pkt);
80109914:	8b 45 10             	mov    0x10(%ebp),%eax
80109917:	c7 00 2c 00 00 00    	movl   $0x2c,(%eax)
  
  struct eth_pkt *reply_eth = (struct eth_pkt *)send;
8010991d:	8b 45 0c             	mov    0xc(%ebp),%eax
80109920:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct arp_pkt *reply_arp = (struct arp_pkt *)(send + sizeof(struct eth_pkt));
80109923:	8b 45 0c             	mov    0xc(%ebp),%eax
80109926:	83 c0 0e             	add    $0xe,%eax
80109929:	89 45 f0             	mov    %eax,-0x10(%ebp)

  reply_eth->type[0] = 0x08;
8010992c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010992f:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  reply_eth->type[1] = 0x06;
80109933:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109936:	c6 40 0d 06          	movb   $0x6,0xd(%eax)
  memmove(reply_eth->dst_mac,arp_recv->src_mac,6);
8010993a:	8b 45 08             	mov    0x8(%ebp),%eax
8010993d:	8d 50 08             	lea    0x8(%eax),%edx
80109940:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109943:	83 ec 04             	sub    $0x4,%esp
80109946:	6a 06                	push   $0x6
80109948:	52                   	push   %edx
80109949:	50                   	push   %eax
8010994a:	e8 4f b8 ff ff       	call   8010519e <memmove>
8010994f:	83 c4 10             	add    $0x10,%esp
  memmove(reply_eth->src_mac,mac_addr,6);
80109952:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109955:	83 c0 06             	add    $0x6,%eax
80109958:	83 ec 04             	sub    $0x4,%esp
8010995b:	6a 06                	push   $0x6
8010995d:	68 c0 9f 11 80       	push   $0x80119fc0
80109962:	50                   	push   %eax
80109963:	e8 36 b8 ff ff       	call   8010519e <memmove>
80109968:	83 c4 10             	add    $0x10,%esp

  reply_arp->hrd_type = ARP_HARDWARE_TYPE;
8010996b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010996e:	66 c7 00 00 01       	movw   $0x100,(%eax)
  reply_arp->pro_type = ARP_PROTOCOL_TYPE;
80109973:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109976:	66 c7 40 02 08 00    	movw   $0x8,0x2(%eax)
  reply_arp->hrd_len = 6;
8010997c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010997f:	c6 40 04 06          	movb   $0x6,0x4(%eax)
  reply_arp->pro_len = 4;
80109983:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109986:	c6 40 05 04          	movb   $0x4,0x5(%eax)
  reply_arp->op = ARP_OPS_REPLY;
8010998a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010998d:	66 c7 40 06 00 02    	movw   $0x200,0x6(%eax)
  memmove(reply_arp->dst_mac,arp_recv->src_mac,6);
80109993:	8b 45 08             	mov    0x8(%ebp),%eax
80109996:	8d 50 08             	lea    0x8(%eax),%edx
80109999:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010999c:	83 c0 12             	add    $0x12,%eax
8010999f:	83 ec 04             	sub    $0x4,%esp
801099a2:	6a 06                	push   $0x6
801099a4:	52                   	push   %edx
801099a5:	50                   	push   %eax
801099a6:	e8 f3 b7 ff ff       	call   8010519e <memmove>
801099ab:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->dst_ip,arp_recv->src_ip,4);
801099ae:	8b 45 08             	mov    0x8(%ebp),%eax
801099b1:	8d 50 0e             	lea    0xe(%eax),%edx
801099b4:	8b 45 f0             	mov    -0x10(%ebp),%eax
801099b7:	83 c0 18             	add    $0x18,%eax
801099ba:	83 ec 04             	sub    $0x4,%esp
801099bd:	6a 04                	push   $0x4
801099bf:	52                   	push   %edx
801099c0:	50                   	push   %eax
801099c1:	e8 d8 b7 ff ff       	call   8010519e <memmove>
801099c6:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_mac,mac_addr,6);
801099c9:	8b 45 f0             	mov    -0x10(%ebp),%eax
801099cc:	83 c0 08             	add    $0x8,%eax
801099cf:	83 ec 04             	sub    $0x4,%esp
801099d2:	6a 06                	push   $0x6
801099d4:	68 c0 9f 11 80       	push   $0x80119fc0
801099d9:	50                   	push   %eax
801099da:	e8 bf b7 ff ff       	call   8010519e <memmove>
801099df:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_ip,my_ip,4);
801099e2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801099e5:	83 c0 0e             	add    $0xe,%eax
801099e8:	83 ec 04             	sub    $0x4,%esp
801099eb:	6a 04                	push   $0x4
801099ed:	68 04 f5 10 80       	push   $0x8010f504
801099f2:	50                   	push   %eax
801099f3:	e8 a6 b7 ff ff       	call   8010519e <memmove>
801099f8:	83 c4 10             	add    $0x10,%esp
}
801099fb:	90                   	nop
801099fc:	c9                   	leave
801099fd:	c3                   	ret

801099fe <print_arp_info>:

void print_arp_info(struct arp_pkt* arp_p){
801099fe:	55                   	push   %ebp
801099ff:	89 e5                	mov    %esp,%ebp
80109a01:	83 ec 08             	sub    $0x8,%esp
  cprintf("--------Source-------\n");
80109a04:	83 ec 0c             	sub    $0xc,%esp
80109a07:	68 62 c6 10 80       	push   $0x8010c662
80109a0c:	e8 e3 69 ff ff       	call   801003f4 <cprintf>
80109a11:	83 c4 10             	add    $0x10,%esp
  print_ipv4(arp_p->src_ip);
80109a14:	8b 45 08             	mov    0x8(%ebp),%eax
80109a17:	83 c0 0e             	add    $0xe,%eax
80109a1a:	83 ec 0c             	sub    $0xc,%esp
80109a1d:	50                   	push   %eax
80109a1e:	e8 e8 00 00 00       	call   80109b0b <print_ipv4>
80109a23:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109a26:	83 ec 0c             	sub    $0xc,%esp
80109a29:	68 60 c6 10 80       	push   $0x8010c660
80109a2e:	e8 c1 69 ff ff       	call   801003f4 <cprintf>
80109a33:	83 c4 10             	add    $0x10,%esp
  print_mac(arp_p->src_mac);
80109a36:	8b 45 08             	mov    0x8(%ebp),%eax
80109a39:	83 c0 08             	add    $0x8,%eax
80109a3c:	83 ec 0c             	sub    $0xc,%esp
80109a3f:	50                   	push   %eax
80109a40:	e8 14 01 00 00       	call   80109b59 <print_mac>
80109a45:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109a48:	83 ec 0c             	sub    $0xc,%esp
80109a4b:	68 60 c6 10 80       	push   $0x8010c660
80109a50:	e8 9f 69 ff ff       	call   801003f4 <cprintf>
80109a55:	83 c4 10             	add    $0x10,%esp
  cprintf("-----Destination-----\n");
80109a58:	83 ec 0c             	sub    $0xc,%esp
80109a5b:	68 79 c6 10 80       	push   $0x8010c679
80109a60:	e8 8f 69 ff ff       	call   801003f4 <cprintf>
80109a65:	83 c4 10             	add    $0x10,%esp
  print_ipv4(arp_p->dst_ip);
80109a68:	8b 45 08             	mov    0x8(%ebp),%eax
80109a6b:	83 c0 18             	add    $0x18,%eax
80109a6e:	83 ec 0c             	sub    $0xc,%esp
80109a71:	50                   	push   %eax
80109a72:	e8 94 00 00 00       	call   80109b0b <print_ipv4>
80109a77:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109a7a:	83 ec 0c             	sub    $0xc,%esp
80109a7d:	68 60 c6 10 80       	push   $0x8010c660
80109a82:	e8 6d 69 ff ff       	call   801003f4 <cprintf>
80109a87:	83 c4 10             	add    $0x10,%esp
  print_mac(arp_p->dst_mac);
80109a8a:	8b 45 08             	mov    0x8(%ebp),%eax
80109a8d:	83 c0 12             	add    $0x12,%eax
80109a90:	83 ec 0c             	sub    $0xc,%esp
80109a93:	50                   	push   %eax
80109a94:	e8 c0 00 00 00       	call   80109b59 <print_mac>
80109a99:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109a9c:	83 ec 0c             	sub    $0xc,%esp
80109a9f:	68 60 c6 10 80       	push   $0x8010c660
80109aa4:	e8 4b 69 ff ff       	call   801003f4 <cprintf>
80109aa9:	83 c4 10             	add    $0x10,%esp
  cprintf("Operation: ");
80109aac:	83 ec 0c             	sub    $0xc,%esp
80109aaf:	68 90 c6 10 80       	push   $0x8010c690
80109ab4:	e8 3b 69 ff ff       	call   801003f4 <cprintf>
80109ab9:	83 c4 10             	add    $0x10,%esp
  if(arp_p->op == ARP_OPS_REQUEST) cprintf("Request\n");
80109abc:	8b 45 08             	mov    0x8(%ebp),%eax
80109abf:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109ac3:	66 3d 00 01          	cmp    $0x100,%ax
80109ac7:	75 12                	jne    80109adb <print_arp_info+0xdd>
80109ac9:	83 ec 0c             	sub    $0xc,%esp
80109acc:	68 9c c6 10 80       	push   $0x8010c69c
80109ad1:	e8 1e 69 ff ff       	call   801003f4 <cprintf>
80109ad6:	83 c4 10             	add    $0x10,%esp
80109ad9:	eb 1d                	jmp    80109af8 <print_arp_info+0xfa>
  else if(arp_p->op == ARP_OPS_REPLY) {
80109adb:	8b 45 08             	mov    0x8(%ebp),%eax
80109ade:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109ae2:	66 3d 00 02          	cmp    $0x200,%ax
80109ae6:	75 10                	jne    80109af8 <print_arp_info+0xfa>
    cprintf("Reply\n");
80109ae8:	83 ec 0c             	sub    $0xc,%esp
80109aeb:	68 a5 c6 10 80       	push   $0x8010c6a5
80109af0:	e8 ff 68 ff ff       	call   801003f4 <cprintf>
80109af5:	83 c4 10             	add    $0x10,%esp
  }
  cprintf("\n");
80109af8:	83 ec 0c             	sub    $0xc,%esp
80109afb:	68 60 c6 10 80       	push   $0x8010c660
80109b00:	e8 ef 68 ff ff       	call   801003f4 <cprintf>
80109b05:	83 c4 10             	add    $0x10,%esp
}
80109b08:	90                   	nop
80109b09:	c9                   	leave
80109b0a:	c3                   	ret

80109b0b <print_ipv4>:

void print_ipv4(uchar *ip){
80109b0b:	55                   	push   %ebp
80109b0c:	89 e5                	mov    %esp,%ebp
80109b0e:	53                   	push   %ebx
80109b0f:	83 ec 04             	sub    $0x4,%esp
  cprintf("IP address: %d.%d.%d.%d",ip[0],ip[1],ip[2],ip[3]);
80109b12:	8b 45 08             	mov    0x8(%ebp),%eax
80109b15:	83 c0 03             	add    $0x3,%eax
80109b18:	0f b6 00             	movzbl (%eax),%eax
80109b1b:	0f b6 d8             	movzbl %al,%ebx
80109b1e:	8b 45 08             	mov    0x8(%ebp),%eax
80109b21:	83 c0 02             	add    $0x2,%eax
80109b24:	0f b6 00             	movzbl (%eax),%eax
80109b27:	0f b6 c8             	movzbl %al,%ecx
80109b2a:	8b 45 08             	mov    0x8(%ebp),%eax
80109b2d:	83 c0 01             	add    $0x1,%eax
80109b30:	0f b6 00             	movzbl (%eax),%eax
80109b33:	0f b6 d0             	movzbl %al,%edx
80109b36:	8b 45 08             	mov    0x8(%ebp),%eax
80109b39:	0f b6 00             	movzbl (%eax),%eax
80109b3c:	0f b6 c0             	movzbl %al,%eax
80109b3f:	83 ec 0c             	sub    $0xc,%esp
80109b42:	53                   	push   %ebx
80109b43:	51                   	push   %ecx
80109b44:	52                   	push   %edx
80109b45:	50                   	push   %eax
80109b46:	68 ac c6 10 80       	push   $0x8010c6ac
80109b4b:	e8 a4 68 ff ff       	call   801003f4 <cprintf>
80109b50:	83 c4 20             	add    $0x20,%esp
}
80109b53:	90                   	nop
80109b54:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80109b57:	c9                   	leave
80109b58:	c3                   	ret

80109b59 <print_mac>:

void print_mac(uchar *mac){
80109b59:	55                   	push   %ebp
80109b5a:	89 e5                	mov    %esp,%ebp
80109b5c:	57                   	push   %edi
80109b5d:	56                   	push   %esi
80109b5e:	53                   	push   %ebx
80109b5f:	83 ec 0c             	sub    $0xc,%esp
  cprintf("MAC address: %x:%x:%x:%x:%x:%x",mac[0],mac[1],mac[2],mac[3],mac[4],mac[5]);
80109b62:	8b 45 08             	mov    0x8(%ebp),%eax
80109b65:	83 c0 05             	add    $0x5,%eax
80109b68:	0f b6 00             	movzbl (%eax),%eax
80109b6b:	0f b6 f8             	movzbl %al,%edi
80109b6e:	8b 45 08             	mov    0x8(%ebp),%eax
80109b71:	83 c0 04             	add    $0x4,%eax
80109b74:	0f b6 00             	movzbl (%eax),%eax
80109b77:	0f b6 f0             	movzbl %al,%esi
80109b7a:	8b 45 08             	mov    0x8(%ebp),%eax
80109b7d:	83 c0 03             	add    $0x3,%eax
80109b80:	0f b6 00             	movzbl (%eax),%eax
80109b83:	0f b6 d8             	movzbl %al,%ebx
80109b86:	8b 45 08             	mov    0x8(%ebp),%eax
80109b89:	83 c0 02             	add    $0x2,%eax
80109b8c:	0f b6 00             	movzbl (%eax),%eax
80109b8f:	0f b6 c8             	movzbl %al,%ecx
80109b92:	8b 45 08             	mov    0x8(%ebp),%eax
80109b95:	83 c0 01             	add    $0x1,%eax
80109b98:	0f b6 00             	movzbl (%eax),%eax
80109b9b:	0f b6 d0             	movzbl %al,%edx
80109b9e:	8b 45 08             	mov    0x8(%ebp),%eax
80109ba1:	0f b6 00             	movzbl (%eax),%eax
80109ba4:	0f b6 c0             	movzbl %al,%eax
80109ba7:	83 ec 04             	sub    $0x4,%esp
80109baa:	57                   	push   %edi
80109bab:	56                   	push   %esi
80109bac:	53                   	push   %ebx
80109bad:	51                   	push   %ecx
80109bae:	52                   	push   %edx
80109baf:	50                   	push   %eax
80109bb0:	68 c4 c6 10 80       	push   $0x8010c6c4
80109bb5:	e8 3a 68 ff ff       	call   801003f4 <cprintf>
80109bba:	83 c4 20             	add    $0x20,%esp
}
80109bbd:	90                   	nop
80109bbe:	8d 65 f4             	lea    -0xc(%ebp),%esp
80109bc1:	5b                   	pop    %ebx
80109bc2:	5e                   	pop    %esi
80109bc3:	5f                   	pop    %edi
80109bc4:	5d                   	pop    %ebp
80109bc5:	c3                   	ret

80109bc6 <eth_proc>:
#include "arp.h"
#include "types.h"
#include "eth.h"
#include "defs.h"
#include "ipv4.h"
void eth_proc(uint buffer_addr){
80109bc6:	55                   	push   %ebp
80109bc7:	89 e5                	mov    %esp,%ebp
80109bc9:	83 ec 18             	sub    $0x18,%esp
  struct eth_pkt *eth_pkt = (struct eth_pkt *)buffer_addr;
80109bcc:	8b 45 08             	mov    0x8(%ebp),%eax
80109bcf:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint pkt_addr = buffer_addr+sizeof(struct eth_pkt);
80109bd2:	8b 45 08             	mov    0x8(%ebp),%eax
80109bd5:	83 c0 0e             	add    $0xe,%eax
80109bd8:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x06){
80109bdb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109bde:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80109be2:	3c 08                	cmp    $0x8,%al
80109be4:	75 1b                	jne    80109c01 <eth_proc+0x3b>
80109be6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109be9:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109bed:	3c 06                	cmp    $0x6,%al
80109bef:	75 10                	jne    80109c01 <eth_proc+0x3b>
    arp_proc(pkt_addr);
80109bf1:	83 ec 0c             	sub    $0xc,%esp
80109bf4:	ff 75 f0             	push   -0x10(%ebp)
80109bf7:	e8 01 f8 ff ff       	call   801093fd <arp_proc>
80109bfc:	83 c4 10             	add    $0x10,%esp
  }else if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x00){
    ipv4_proc(buffer_addr);
  }else{
  }
}
80109bff:	eb 24                	jmp    80109c25 <eth_proc+0x5f>
  }else if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x00){
80109c01:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109c04:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80109c08:	3c 08                	cmp    $0x8,%al
80109c0a:	75 19                	jne    80109c25 <eth_proc+0x5f>
80109c0c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109c0f:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109c13:	84 c0                	test   %al,%al
80109c15:	75 0e                	jne    80109c25 <eth_proc+0x5f>
    ipv4_proc(buffer_addr);
80109c17:	83 ec 0c             	sub    $0xc,%esp
80109c1a:	ff 75 08             	push   0x8(%ebp)
80109c1d:	e8 8d 00 00 00       	call   80109caf <ipv4_proc>
80109c22:	83 c4 10             	add    $0x10,%esp
}
80109c25:	90                   	nop
80109c26:	c9                   	leave
80109c27:	c3                   	ret

80109c28 <N2H_ushort>:

ushort N2H_ushort(ushort value){
80109c28:	55                   	push   %ebp
80109c29:	89 e5                	mov    %esp,%ebp
80109c2b:	83 ec 04             	sub    $0x4,%esp
80109c2e:	8b 45 08             	mov    0x8(%ebp),%eax
80109c31:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  return (((value)&0xFF)<<8)+(value>>8);
80109c35:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80109c39:	66 c1 c0 08          	rol    $0x8,%ax
}
80109c3d:	c9                   	leave
80109c3e:	c3                   	ret

80109c3f <H2N_ushort>:

ushort H2N_ushort(ushort value){
80109c3f:	55                   	push   %ebp
80109c40:	89 e5                	mov    %esp,%ebp
80109c42:	83 ec 04             	sub    $0x4,%esp
80109c45:	8b 45 08             	mov    0x8(%ebp),%eax
80109c48:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  return (((value)&0xFF)<<8)+(value>>8);
80109c4c:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80109c50:	66 c1 c0 08          	rol    $0x8,%ax
}
80109c54:	c9                   	leave
80109c55:	c3                   	ret

80109c56 <H2N_uint>:

uint H2N_uint(uint value){
80109c56:	55                   	push   %ebp
80109c57:	89 e5                	mov    %esp,%ebp
  return ((value&0xF)<<24)+((value&0xF0)<<8)+((value&0xF00)>>8)+((value&0xF000)>>24);
80109c59:	8b 45 08             	mov    0x8(%ebp),%eax
80109c5c:	c1 e0 18             	shl    $0x18,%eax
80109c5f:	25 00 00 00 0f       	and    $0xf000000,%eax
80109c64:	89 c2                	mov    %eax,%edx
80109c66:	8b 45 08             	mov    0x8(%ebp),%eax
80109c69:	c1 e0 08             	shl    $0x8,%eax
80109c6c:	25 00 f0 00 00       	and    $0xf000,%eax
80109c71:	09 c2                	or     %eax,%edx
80109c73:	8b 45 08             	mov    0x8(%ebp),%eax
80109c76:	c1 e8 08             	shr    $0x8,%eax
80109c79:	83 e0 0f             	and    $0xf,%eax
80109c7c:	01 d0                	add    %edx,%eax
}
80109c7e:	5d                   	pop    %ebp
80109c7f:	c3                   	ret

80109c80 <N2H_uint>:

uint N2H_uint(uint value){
80109c80:	55                   	push   %ebp
80109c81:	89 e5                	mov    %esp,%ebp
  return ((value&0xFF)<<24)+((value&0xFF00)<<8)+((value&0xFF0000)>>8)+((value&0xFF000000)>>24);
80109c83:	8b 45 08             	mov    0x8(%ebp),%eax
80109c86:	c1 e0 18             	shl    $0x18,%eax
80109c89:	89 c2                	mov    %eax,%edx
80109c8b:	8b 45 08             	mov    0x8(%ebp),%eax
80109c8e:	c1 e0 08             	shl    $0x8,%eax
80109c91:	25 00 00 ff 00       	and    $0xff0000,%eax
80109c96:	01 c2                	add    %eax,%edx
80109c98:	8b 45 08             	mov    0x8(%ebp),%eax
80109c9b:	c1 e8 08             	shr    $0x8,%eax
80109c9e:	25 00 ff 00 00       	and    $0xff00,%eax
80109ca3:	01 c2                	add    %eax,%edx
80109ca5:	8b 45 08             	mov    0x8(%ebp),%eax
80109ca8:	c1 e8 18             	shr    $0x18,%eax
80109cab:	01 d0                	add    %edx,%eax
}
80109cad:	5d                   	pop    %ebp
80109cae:	c3                   	ret

80109caf <ipv4_proc>:
extern uchar mac_addr[6];
extern uchar my_ip[4];

int ip_id = -1;
ushort send_id = 0;
void ipv4_proc(uint buffer_addr){
80109caf:	55                   	push   %ebp
80109cb0:	89 e5                	mov    %esp,%ebp
80109cb2:	83 ec 18             	sub    $0x18,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr+14);
80109cb5:	8b 45 08             	mov    0x8(%ebp),%eax
80109cb8:	83 c0 0e             	add    $0xe,%eax
80109cbb:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(ip_id != ipv4_p->id && memcmp(my_ip,ipv4_p->src_ip,4) != 0){
80109cbe:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109cc1:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109cc5:	0f b7 d0             	movzwl %ax,%edx
80109cc8:	a1 08 f5 10 80       	mov    0x8010f508,%eax
80109ccd:	39 c2                	cmp    %eax,%edx
80109ccf:	74 60                	je     80109d31 <ipv4_proc+0x82>
80109cd1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109cd4:	83 c0 0c             	add    $0xc,%eax
80109cd7:	83 ec 04             	sub    $0x4,%esp
80109cda:	6a 04                	push   $0x4
80109cdc:	50                   	push   %eax
80109cdd:	68 04 f5 10 80       	push   $0x8010f504
80109ce2:	e8 5f b4 ff ff       	call   80105146 <memcmp>
80109ce7:	83 c4 10             	add    $0x10,%esp
80109cea:	85 c0                	test   %eax,%eax
80109cec:	74 43                	je     80109d31 <ipv4_proc+0x82>
    ip_id = ipv4_p->id;
80109cee:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109cf1:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109cf5:	0f b7 c0             	movzwl %ax,%eax
80109cf8:	a3 08 f5 10 80       	mov    %eax,0x8010f508
      if(ipv4_p->protocol == IPV4_TYPE_ICMP){
80109cfd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d00:	0f b6 40 09          	movzbl 0x9(%eax),%eax
80109d04:	3c 01                	cmp    $0x1,%al
80109d06:	75 10                	jne    80109d18 <ipv4_proc+0x69>
        icmp_proc(buffer_addr);
80109d08:	83 ec 0c             	sub    $0xc,%esp
80109d0b:	ff 75 08             	push   0x8(%ebp)
80109d0e:	e8 a3 00 00 00       	call   80109db6 <icmp_proc>
80109d13:	83 c4 10             	add    $0x10,%esp
      }else if(ipv4_p->protocol == IPV4_TYPE_TCP){
        tcp_proc(buffer_addr);
      }
  }
}
80109d16:	eb 19                	jmp    80109d31 <ipv4_proc+0x82>
      }else if(ipv4_p->protocol == IPV4_TYPE_TCP){
80109d18:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d1b:	0f b6 40 09          	movzbl 0x9(%eax),%eax
80109d1f:	3c 06                	cmp    $0x6,%al
80109d21:	75 0e                	jne    80109d31 <ipv4_proc+0x82>
        tcp_proc(buffer_addr);
80109d23:	83 ec 0c             	sub    $0xc,%esp
80109d26:	ff 75 08             	push   0x8(%ebp)
80109d29:	e8 b3 03 00 00       	call   8010a0e1 <tcp_proc>
80109d2e:	83 c4 10             	add    $0x10,%esp
}
80109d31:	90                   	nop
80109d32:	c9                   	leave
80109d33:	c3                   	ret

80109d34 <ipv4_chksum>:

ushort ipv4_chksum(uint ipv4_addr){
80109d34:	55                   	push   %ebp
80109d35:	89 e5                	mov    %esp,%ebp
80109d37:	83 ec 10             	sub    $0x10,%esp
  uchar* bin = (uchar *)ipv4_addr;
80109d3a:	8b 45 08             	mov    0x8(%ebp),%eax
80109d3d:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uchar len = (bin[0]&0xF)*2;
80109d40:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d43:	0f b6 00             	movzbl (%eax),%eax
80109d46:	83 e0 0f             	and    $0xf,%eax
80109d49:	01 c0                	add    %eax,%eax
80109d4b:	88 45 f3             	mov    %al,-0xd(%ebp)
  uint chk_sum = 0;
80109d4e:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  for(int i=0;i<len;i++){
80109d55:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80109d5c:	eb 48                	jmp    80109da6 <ipv4_chksum+0x72>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
80109d5e:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109d61:	01 c0                	add    %eax,%eax
80109d63:	89 c2                	mov    %eax,%edx
80109d65:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d68:	01 d0                	add    %edx,%eax
80109d6a:	0f b6 00             	movzbl (%eax),%eax
80109d6d:	0f b6 c0             	movzbl %al,%eax
80109d70:	c1 e0 08             	shl    $0x8,%eax
80109d73:	89 c2                	mov    %eax,%edx
80109d75:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109d78:	01 c0                	add    %eax,%eax
80109d7a:	8d 48 01             	lea    0x1(%eax),%ecx
80109d7d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d80:	01 c8                	add    %ecx,%eax
80109d82:	0f b6 00             	movzbl (%eax),%eax
80109d85:	0f b6 c0             	movzbl %al,%eax
80109d88:	01 d0                	add    %edx,%eax
80109d8a:	01 45 fc             	add    %eax,-0x4(%ebp)
    if(chk_sum > 0xFFFF){
80109d8d:	81 7d fc ff ff 00 00 	cmpl   $0xffff,-0x4(%ebp)
80109d94:	76 0c                	jbe    80109da2 <ipv4_chksum+0x6e>
      chk_sum = (chk_sum&0xFFFF)+1;
80109d96:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109d99:	0f b7 c0             	movzwl %ax,%eax
80109d9c:	83 c0 01             	add    $0x1,%eax
80109d9f:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(int i=0;i<len;i++){
80109da2:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80109da6:	0f b6 45 f3          	movzbl -0xd(%ebp),%eax
80109daa:	39 45 f8             	cmp    %eax,-0x8(%ebp)
80109dad:	7c af                	jl     80109d5e <ipv4_chksum+0x2a>
    }
  }
  return ~(chk_sum);
80109daf:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109db2:	f7 d0                	not    %eax
}
80109db4:	c9                   	leave
80109db5:	c3                   	ret

80109db6 <icmp_proc>:
#include "eth.h"

extern uchar mac_addr[6];
extern uchar my_ip[4];
extern ushort send_id;
void icmp_proc(uint buffer_addr){
80109db6:	55                   	push   %ebp
80109db7:	89 e5                	mov    %esp,%ebp
80109db9:	83 ec 18             	sub    $0x18,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr+sizeof(struct eth_pkt));
80109dbc:	8b 45 08             	mov    0x8(%ebp),%eax
80109dbf:	83 c0 0e             	add    $0xe,%eax
80109dc2:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct icmp_echo_pkt *icmp_p = (struct icmp_echo_pkt *)((uint)ipv4_p + (ipv4_p->ver&0xF)*4);
80109dc5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109dc8:	0f b6 00             	movzbl (%eax),%eax
80109dcb:	0f b6 c0             	movzbl %al,%eax
80109dce:	83 e0 0f             	and    $0xf,%eax
80109dd1:	c1 e0 02             	shl    $0x2,%eax
80109dd4:	89 c2                	mov    %eax,%edx
80109dd6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109dd9:	01 d0                	add    %edx,%eax
80109ddb:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(icmp_p->code == 0){
80109dde:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109de1:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80109de5:	84 c0                	test   %al,%al
80109de7:	75 4f                	jne    80109e38 <icmp_proc+0x82>
    if(icmp_p->type == ICMP_TYPE_ECHO_REQUEST){
80109de9:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109dec:	0f b6 00             	movzbl (%eax),%eax
80109def:	3c 08                	cmp    $0x8,%al
80109df1:	75 45                	jne    80109e38 <icmp_proc+0x82>
      uint send_addr = (uint)kalloc();
80109df3:	e8 92 8e ff ff       	call   80102c8a <kalloc>
80109df8:	89 45 ec             	mov    %eax,-0x14(%ebp)
      uint send_size = 0;
80109dfb:	c7 45 e8 00 00 00 00 	movl   $0x0,-0x18(%ebp)
      icmp_reply_pkt_create(buffer_addr,send_addr,&send_size);
80109e02:	83 ec 04             	sub    $0x4,%esp
80109e05:	8d 45 e8             	lea    -0x18(%ebp),%eax
80109e08:	50                   	push   %eax
80109e09:	ff 75 ec             	push   -0x14(%ebp)
80109e0c:	ff 75 08             	push   0x8(%ebp)
80109e0f:	e8 78 00 00 00       	call   80109e8c <icmp_reply_pkt_create>
80109e14:	83 c4 10             	add    $0x10,%esp
      i8254_send(send_addr,send_size);
80109e17:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109e1a:	83 ec 08             	sub    $0x8,%esp
80109e1d:	50                   	push   %eax
80109e1e:	ff 75 ec             	push   -0x14(%ebp)
80109e21:	e8 ad f4 ff ff       	call   801092d3 <i8254_send>
80109e26:	83 c4 10             	add    $0x10,%esp
      kfree((char *)send_addr);
80109e29:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109e2c:	83 ec 0c             	sub    $0xc,%esp
80109e2f:	50                   	push   %eax
80109e30:	e8 bb 8d ff ff       	call   80102bf0 <kfree>
80109e35:	83 c4 10             	add    $0x10,%esp
    }
  }
}
80109e38:	90                   	nop
80109e39:	c9                   	leave
80109e3a:	c3                   	ret

80109e3b <icmp_proc_req>:

void icmp_proc_req(struct icmp_echo_pkt * icmp_p){
80109e3b:	55                   	push   %ebp
80109e3c:	89 e5                	mov    %esp,%ebp
80109e3e:	53                   	push   %ebx
80109e3f:	83 ec 04             	sub    $0x4,%esp
  cprintf("ICMP ID:0x%x SEQ NUM:0x%x\n",N2H_ushort(icmp_p->id),N2H_ushort(icmp_p->seq_num));
80109e42:	8b 45 08             	mov    0x8(%ebp),%eax
80109e45:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109e49:	0f b7 c0             	movzwl %ax,%eax
80109e4c:	83 ec 0c             	sub    $0xc,%esp
80109e4f:	50                   	push   %eax
80109e50:	e8 d3 fd ff ff       	call   80109c28 <N2H_ushort>
80109e55:	83 c4 10             	add    $0x10,%esp
80109e58:	0f b7 d8             	movzwl %ax,%ebx
80109e5b:	8b 45 08             	mov    0x8(%ebp),%eax
80109e5e:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109e62:	0f b7 c0             	movzwl %ax,%eax
80109e65:	83 ec 0c             	sub    $0xc,%esp
80109e68:	50                   	push   %eax
80109e69:	e8 ba fd ff ff       	call   80109c28 <N2H_ushort>
80109e6e:	83 c4 10             	add    $0x10,%esp
80109e71:	0f b7 c0             	movzwl %ax,%eax
80109e74:	83 ec 04             	sub    $0x4,%esp
80109e77:	53                   	push   %ebx
80109e78:	50                   	push   %eax
80109e79:	68 e3 c6 10 80       	push   $0x8010c6e3
80109e7e:	e8 71 65 ff ff       	call   801003f4 <cprintf>
80109e83:	83 c4 10             	add    $0x10,%esp
}
80109e86:	90                   	nop
80109e87:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80109e8a:	c9                   	leave
80109e8b:	c3                   	ret

80109e8c <icmp_reply_pkt_create>:

void icmp_reply_pkt_create(uint recv_addr,uint send_addr,uint *send_size){
80109e8c:	55                   	push   %ebp
80109e8d:	89 e5                	mov    %esp,%ebp
80109e8f:	83 ec 28             	sub    $0x28,%esp
  struct eth_pkt *eth_recv = (struct eth_pkt *)(recv_addr);
80109e92:	8b 45 08             	mov    0x8(%ebp),%eax
80109e95:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct ipv4_pkt *ipv4_recv = (struct ipv4_pkt *)(recv_addr+sizeof(struct eth_pkt));
80109e98:	8b 45 08             	mov    0x8(%ebp),%eax
80109e9b:	83 c0 0e             	add    $0xe,%eax
80109e9e:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct icmp_echo_pkt *icmp_recv = (struct icmp_echo_pkt *)((uint)ipv4_recv+(ipv4_recv->ver&0xF)*4);
80109ea1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109ea4:	0f b6 00             	movzbl (%eax),%eax
80109ea7:	0f b6 c0             	movzbl %al,%eax
80109eaa:	83 e0 0f             	and    $0xf,%eax
80109ead:	c1 e0 02             	shl    $0x2,%eax
80109eb0:	89 c2                	mov    %eax,%edx
80109eb2:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109eb5:	01 d0                	add    %edx,%eax
80109eb7:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct eth_pkt *eth_send = (struct eth_pkt *)(send_addr);
80109eba:	8b 45 0c             	mov    0xc(%ebp),%eax
80109ebd:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct ipv4_pkt *ipv4_send = (struct ipv4_pkt *)(send_addr+sizeof(struct eth_pkt));
80109ec0:	8b 45 0c             	mov    0xc(%ebp),%eax
80109ec3:	83 c0 0e             	add    $0xe,%eax
80109ec6:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct icmp_echo_pkt *icmp_send = (struct icmp_echo_pkt *)((uint)ipv4_send+sizeof(struct ipv4_pkt));
80109ec9:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109ecc:	83 c0 14             	add    $0x14,%eax
80109ecf:	89 45 e0             	mov    %eax,-0x20(%ebp)
  
  *send_size = sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct icmp_echo_pkt);
80109ed2:	8b 45 10             	mov    0x10(%ebp),%eax
80109ed5:	c7 00 62 00 00 00    	movl   $0x62,(%eax)
  memmove(eth_send->dst_mac,eth_recv->src_mac,6);
80109edb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109ede:	8d 50 06             	lea    0x6(%eax),%edx
80109ee1:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109ee4:	83 ec 04             	sub    $0x4,%esp
80109ee7:	6a 06                	push   $0x6
80109ee9:	52                   	push   %edx
80109eea:	50                   	push   %eax
80109eeb:	e8 ae b2 ff ff       	call   8010519e <memmove>
80109ef0:	83 c4 10             	add    $0x10,%esp
  memmove(eth_send->src_mac,mac_addr,6);
80109ef3:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109ef6:	83 c0 06             	add    $0x6,%eax
80109ef9:	83 ec 04             	sub    $0x4,%esp
80109efc:	6a 06                	push   $0x6
80109efe:	68 c0 9f 11 80       	push   $0x80119fc0
80109f03:	50                   	push   %eax
80109f04:	e8 95 b2 ff ff       	call   8010519e <memmove>
80109f09:	83 c4 10             	add    $0x10,%esp
  eth_send->type[0] = 0x08;
80109f0c:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109f0f:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  eth_send->type[1] = 0x00;
80109f13:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109f16:	c6 40 0d 00          	movb   $0x0,0xd(%eax)

  ipv4_send->ver = ((0x4)<<4)+((sizeof(struct ipv4_pkt)/4)&0xF);
80109f1a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f1d:	c6 00 45             	movb   $0x45,(%eax)
  ipv4_send->srv_type = 0;
80109f20:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f23:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  ipv4_send->total_len = H2N_ushort(sizeof(struct ipv4_pkt) + sizeof(struct icmp_echo_pkt));
80109f27:	83 ec 0c             	sub    $0xc,%esp
80109f2a:	6a 54                	push   $0x54
80109f2c:	e8 0e fd ff ff       	call   80109c3f <H2N_ushort>
80109f31:	83 c4 10             	add    $0x10,%esp
80109f34:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109f37:	66 89 42 02          	mov    %ax,0x2(%edx)
  ipv4_send->id = send_id;
80109f3b:	0f b7 15 a0 a2 11 80 	movzwl 0x8011a2a0,%edx
80109f42:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f45:	66 89 50 04          	mov    %dx,0x4(%eax)
  send_id++;
80109f49:	0f b7 05 a0 a2 11 80 	movzwl 0x8011a2a0,%eax
80109f50:	83 c0 01             	add    $0x1,%eax
80109f53:	66 a3 a0 a2 11 80    	mov    %ax,0x8011a2a0
  ipv4_send->fragment = H2N_ushort(0x4000);
80109f59:	83 ec 0c             	sub    $0xc,%esp
80109f5c:	68 00 40 00 00       	push   $0x4000
80109f61:	e8 d9 fc ff ff       	call   80109c3f <H2N_ushort>
80109f66:	83 c4 10             	add    $0x10,%esp
80109f69:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109f6c:	66 89 42 06          	mov    %ax,0x6(%edx)
  ipv4_send->ttl = 255;
80109f70:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f73:	c6 40 08 ff          	movb   $0xff,0x8(%eax)
  ipv4_send->protocol = 0x1;
80109f77:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f7a:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  memmove(ipv4_send->src_ip,my_ip,4);
80109f7e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109f81:	83 c0 0c             	add    $0xc,%eax
80109f84:	83 ec 04             	sub    $0x4,%esp
80109f87:	6a 04                	push   $0x4
80109f89:	68 04 f5 10 80       	push   $0x8010f504
80109f8e:	50                   	push   %eax
80109f8f:	e8 0a b2 ff ff       	call   8010519e <memmove>
80109f94:	83 c4 10             	add    $0x10,%esp
  memmove(ipv4_send->dst_ip,ipv4_recv->src_ip,4);
80109f97:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109f9a:	8d 50 0c             	lea    0xc(%eax),%edx
80109f9d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109fa0:	83 c0 10             	add    $0x10,%eax
80109fa3:	83 ec 04             	sub    $0x4,%esp
80109fa6:	6a 04                	push   $0x4
80109fa8:	52                   	push   %edx
80109fa9:	50                   	push   %eax
80109faa:	e8 ef b1 ff ff       	call   8010519e <memmove>
80109faf:	83 c4 10             	add    $0x10,%esp
  ipv4_send->chk_sum = 0;
80109fb2:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109fb5:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
  ipv4_send->chk_sum = H2N_ushort(ipv4_chksum((uint)ipv4_send));
80109fbb:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109fbe:	83 ec 0c             	sub    $0xc,%esp
80109fc1:	50                   	push   %eax
80109fc2:	e8 6d fd ff ff       	call   80109d34 <ipv4_chksum>
80109fc7:	83 c4 10             	add    $0x10,%esp
80109fca:	0f b7 c0             	movzwl %ax,%eax
80109fcd:	83 ec 0c             	sub    $0xc,%esp
80109fd0:	50                   	push   %eax
80109fd1:	e8 69 fc ff ff       	call   80109c3f <H2N_ushort>
80109fd6:	83 c4 10             	add    $0x10,%esp
80109fd9:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109fdc:	66 89 42 0a          	mov    %ax,0xa(%edx)

  icmp_send->type = ICMP_TYPE_ECHO_REPLY;
80109fe0:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fe3:	c6 00 00             	movb   $0x0,(%eax)
  icmp_send->code = 0;
80109fe6:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109fe9:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  icmp_send->id = icmp_recv->id;
80109fed:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109ff0:	0f b7 50 04          	movzwl 0x4(%eax),%edx
80109ff4:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109ff7:	66 89 50 04          	mov    %dx,0x4(%eax)
  icmp_send->seq_num = icmp_recv->seq_num;
80109ffb:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109ffe:	0f b7 50 06          	movzwl 0x6(%eax),%edx
8010a002:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a005:	66 89 50 06          	mov    %dx,0x6(%eax)
  memmove(icmp_send->time_stamp,icmp_recv->time_stamp,8);
8010a009:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a00c:	8d 50 08             	lea    0x8(%eax),%edx
8010a00f:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a012:	83 c0 08             	add    $0x8,%eax
8010a015:	83 ec 04             	sub    $0x4,%esp
8010a018:	6a 08                	push   $0x8
8010a01a:	52                   	push   %edx
8010a01b:	50                   	push   %eax
8010a01c:	e8 7d b1 ff ff       	call   8010519e <memmove>
8010a021:	83 c4 10             	add    $0x10,%esp
  memmove(icmp_send->data,icmp_recv->data,48);
8010a024:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a027:	8d 50 10             	lea    0x10(%eax),%edx
8010a02a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a02d:	83 c0 10             	add    $0x10,%eax
8010a030:	83 ec 04             	sub    $0x4,%esp
8010a033:	6a 30                	push   $0x30
8010a035:	52                   	push   %edx
8010a036:	50                   	push   %eax
8010a037:	e8 62 b1 ff ff       	call   8010519e <memmove>
8010a03c:	83 c4 10             	add    $0x10,%esp
  icmp_send->chk_sum = 0;
8010a03f:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a042:	66 c7 40 02 00 00    	movw   $0x0,0x2(%eax)
  icmp_send->chk_sum = H2N_ushort(icmp_chksum((uint)icmp_send));
8010a048:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a04b:	83 ec 0c             	sub    $0xc,%esp
8010a04e:	50                   	push   %eax
8010a04f:	e8 1c 00 00 00       	call   8010a070 <icmp_chksum>
8010a054:	83 c4 10             	add    $0x10,%esp
8010a057:	0f b7 c0             	movzwl %ax,%eax
8010a05a:	83 ec 0c             	sub    $0xc,%esp
8010a05d:	50                   	push   %eax
8010a05e:	e8 dc fb ff ff       	call   80109c3f <H2N_ushort>
8010a063:	83 c4 10             	add    $0x10,%esp
8010a066:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a069:	66 89 42 02          	mov    %ax,0x2(%edx)
}
8010a06d:	90                   	nop
8010a06e:	c9                   	leave
8010a06f:	c3                   	ret

8010a070 <icmp_chksum>:

ushort icmp_chksum(uint icmp_addr){
8010a070:	55                   	push   %ebp
8010a071:	89 e5                	mov    %esp,%ebp
8010a073:	83 ec 10             	sub    $0x10,%esp
  uchar* bin = (uchar *)icmp_addr;
8010a076:	8b 45 08             	mov    0x8(%ebp),%eax
8010a079:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint chk_sum = 0;
8010a07c:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  for(int i=0;i<32;i++){
8010a083:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
8010a08a:	eb 48                	jmp    8010a0d4 <icmp_chksum+0x64>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a08c:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010a08f:	01 c0                	add    %eax,%eax
8010a091:	89 c2                	mov    %eax,%edx
8010a093:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a096:	01 d0                	add    %edx,%eax
8010a098:	0f b6 00             	movzbl (%eax),%eax
8010a09b:	0f b6 c0             	movzbl %al,%eax
8010a09e:	c1 e0 08             	shl    $0x8,%eax
8010a0a1:	89 c2                	mov    %eax,%edx
8010a0a3:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010a0a6:	01 c0                	add    %eax,%eax
8010a0a8:	8d 48 01             	lea    0x1(%eax),%ecx
8010a0ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a0ae:	01 c8                	add    %ecx,%eax
8010a0b0:	0f b6 00             	movzbl (%eax),%eax
8010a0b3:	0f b6 c0             	movzbl %al,%eax
8010a0b6:	01 d0                	add    %edx,%eax
8010a0b8:	01 45 fc             	add    %eax,-0x4(%ebp)
    if(chk_sum > 0xFFFF){
8010a0bb:	81 7d fc ff ff 00 00 	cmpl   $0xffff,-0x4(%ebp)
8010a0c2:	76 0c                	jbe    8010a0d0 <icmp_chksum+0x60>
      chk_sum = (chk_sum&0xFFFF)+1;
8010a0c4:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010a0c7:	0f b7 c0             	movzwl %ax,%eax
8010a0ca:	83 c0 01             	add    $0x1,%eax
8010a0cd:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(int i=0;i<32;i++){
8010a0d0:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
8010a0d4:	83 7d f8 1f          	cmpl   $0x1f,-0x8(%ebp)
8010a0d8:	7e b2                	jle    8010a08c <icmp_chksum+0x1c>
    }
  }
  return ~(chk_sum);
8010a0da:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010a0dd:	f7 d0                	not    %eax
}
8010a0df:	c9                   	leave
8010a0e0:	c3                   	ret

8010a0e1 <tcp_proc>:
extern ushort send_id;
extern uchar mac_addr[6];
extern uchar my_ip[4];
int fin_flag = 0;

void tcp_proc(uint buffer_addr){
8010a0e1:	55                   	push   %ebp
8010a0e2:	89 e5                	mov    %esp,%ebp
8010a0e4:	83 ec 38             	sub    $0x38,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr + sizeof(struct eth_pkt));
8010a0e7:	8b 45 08             	mov    0x8(%ebp),%eax
8010a0ea:	83 c0 0e             	add    $0xe,%eax
8010a0ed:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct tcp_pkt *tcp_p = (struct tcp_pkt *)((uint)ipv4_p + (ipv4_p->ver&0xF)*4);
8010a0f0:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a0f3:	0f b6 00             	movzbl (%eax),%eax
8010a0f6:	0f b6 c0             	movzbl %al,%eax
8010a0f9:	83 e0 0f             	and    $0xf,%eax
8010a0fc:	c1 e0 02             	shl    $0x2,%eax
8010a0ff:	89 c2                	mov    %eax,%edx
8010a101:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a104:	01 d0                	add    %edx,%eax
8010a106:	89 45 f0             	mov    %eax,-0x10(%ebp)
  char *payload = (char *)((uint)tcp_p + 20);
8010a109:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a10c:	83 c0 14             	add    $0x14,%eax
8010a10f:	89 45 ec             	mov    %eax,-0x14(%ebp)
  uint send_addr = (uint)kalloc();
8010a112:	e8 73 8b ff ff       	call   80102c8a <kalloc>
8010a117:	89 45 e8             	mov    %eax,-0x18(%ebp)
  uint send_size = 0;
8010a11a:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
  if(tcp_p->code_bits[1]&TCP_CODEBITS_SYN){
8010a121:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a124:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010a128:	0f b6 c0             	movzbl %al,%eax
8010a12b:	83 e0 02             	and    $0x2,%eax
8010a12e:	85 c0                	test   %eax,%eax
8010a130:	74 3d                	je     8010a16f <tcp_proc+0x8e>
    tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK | TCP_CODEBITS_SYN,0);
8010a132:	83 ec 0c             	sub    $0xc,%esp
8010a135:	6a 00                	push   $0x0
8010a137:	6a 12                	push   $0x12
8010a139:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a13c:	50                   	push   %eax
8010a13d:	ff 75 e8             	push   -0x18(%ebp)
8010a140:	ff 75 08             	push   0x8(%ebp)
8010a143:	e8 a2 01 00 00       	call   8010a2ea <tcp_pkt_create>
8010a148:	83 c4 20             	add    $0x20,%esp
    i8254_send(send_addr,send_size);
8010a14b:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a14e:	83 ec 08             	sub    $0x8,%esp
8010a151:	50                   	push   %eax
8010a152:	ff 75 e8             	push   -0x18(%ebp)
8010a155:	e8 79 f1 ff ff       	call   801092d3 <i8254_send>
8010a15a:	83 c4 10             	add    $0x10,%esp
    seq_num++;
8010a15d:	a1 a4 a2 11 80       	mov    0x8011a2a4,%eax
8010a162:	83 c0 01             	add    $0x1,%eax
8010a165:	a3 a4 a2 11 80       	mov    %eax,0x8011a2a4
8010a16a:	e9 69 01 00 00       	jmp    8010a2d8 <tcp_proc+0x1f7>
  }else if(tcp_p->code_bits[1] == (TCP_CODEBITS_PSH | TCP_CODEBITS_ACK)){
8010a16f:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a172:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010a176:	3c 18                	cmp    $0x18,%al
8010a178:	0f 85 10 01 00 00    	jne    8010a28e <tcp_proc+0x1ad>
    if(memcmp(payload,"GET",3)){
8010a17e:	83 ec 04             	sub    $0x4,%esp
8010a181:	6a 03                	push   $0x3
8010a183:	68 fe c6 10 80       	push   $0x8010c6fe
8010a188:	ff 75 ec             	push   -0x14(%ebp)
8010a18b:	e8 b6 af ff ff       	call   80105146 <memcmp>
8010a190:	83 c4 10             	add    $0x10,%esp
8010a193:	85 c0                	test   %eax,%eax
8010a195:	74 74                	je     8010a20b <tcp_proc+0x12a>
      cprintf("ACK PSH\n");
8010a197:	83 ec 0c             	sub    $0xc,%esp
8010a19a:	68 02 c7 10 80       	push   $0x8010c702
8010a19f:	e8 50 62 ff ff       	call   801003f4 <cprintf>
8010a1a4:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK,0);
8010a1a7:	83 ec 0c             	sub    $0xc,%esp
8010a1aa:	6a 00                	push   $0x0
8010a1ac:	6a 10                	push   $0x10
8010a1ae:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a1b1:	50                   	push   %eax
8010a1b2:	ff 75 e8             	push   -0x18(%ebp)
8010a1b5:	ff 75 08             	push   0x8(%ebp)
8010a1b8:	e8 2d 01 00 00       	call   8010a2ea <tcp_pkt_create>
8010a1bd:	83 c4 20             	add    $0x20,%esp
      i8254_send(send_addr,send_size);
8010a1c0:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a1c3:	83 ec 08             	sub    $0x8,%esp
8010a1c6:	50                   	push   %eax
8010a1c7:	ff 75 e8             	push   -0x18(%ebp)
8010a1ca:	e8 04 f1 ff ff       	call   801092d3 <i8254_send>
8010a1cf:	83 c4 10             	add    $0x10,%esp
      uint send_payload = (send_addr + sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt));
8010a1d2:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a1d5:	83 c0 36             	add    $0x36,%eax
8010a1d8:	89 45 e0             	mov    %eax,-0x20(%ebp)
      uint payload_size;
      http_proc(0,0,send_payload,&payload_size);
8010a1db:	8d 45 d8             	lea    -0x28(%ebp),%eax
8010a1de:	50                   	push   %eax
8010a1df:	ff 75 e0             	push   -0x20(%ebp)
8010a1e2:	6a 00                	push   $0x0
8010a1e4:	6a 00                	push   $0x0
8010a1e6:	e8 5a 04 00 00       	call   8010a645 <http_proc>
8010a1eb:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,(TCP_CODEBITS_ACK|TCP_CODEBITS_PSH),payload_size);
8010a1ee:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010a1f1:	83 ec 0c             	sub    $0xc,%esp
8010a1f4:	50                   	push   %eax
8010a1f5:	6a 18                	push   $0x18
8010a1f7:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a1fa:	50                   	push   %eax
8010a1fb:	ff 75 e8             	push   -0x18(%ebp)
8010a1fe:	ff 75 08             	push   0x8(%ebp)
8010a201:	e8 e4 00 00 00       	call   8010a2ea <tcp_pkt_create>
8010a206:	83 c4 20             	add    $0x20,%esp
8010a209:	eb 62                	jmp    8010a26d <tcp_proc+0x18c>
    }else{
     tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK,0);
8010a20b:	83 ec 0c             	sub    $0xc,%esp
8010a20e:	6a 00                	push   $0x0
8010a210:	6a 10                	push   $0x10
8010a212:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a215:	50                   	push   %eax
8010a216:	ff 75 e8             	push   -0x18(%ebp)
8010a219:	ff 75 08             	push   0x8(%ebp)
8010a21c:	e8 c9 00 00 00       	call   8010a2ea <tcp_pkt_create>
8010a221:	83 c4 20             	add    $0x20,%esp
     i8254_send(send_addr,send_size);
8010a224:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a227:	83 ec 08             	sub    $0x8,%esp
8010a22a:	50                   	push   %eax
8010a22b:	ff 75 e8             	push   -0x18(%ebp)
8010a22e:	e8 a0 f0 ff ff       	call   801092d3 <i8254_send>
8010a233:	83 c4 10             	add    $0x10,%esp
      uint send_payload = (send_addr + sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt));
8010a236:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a239:	83 c0 36             	add    $0x36,%eax
8010a23c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
      uint payload_size;
      http_proc(0,0,send_payload,&payload_size);
8010a23f:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a242:	50                   	push   %eax
8010a243:	ff 75 e4             	push   -0x1c(%ebp)
8010a246:	6a 00                	push   $0x0
8010a248:	6a 00                	push   $0x0
8010a24a:	e8 f6 03 00 00       	call   8010a645 <http_proc>
8010a24f:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,(TCP_CODEBITS_ACK|TCP_CODEBITS_PSH),payload_size);
8010a252:	8b 45 d4             	mov    -0x2c(%ebp),%eax
8010a255:	83 ec 0c             	sub    $0xc,%esp
8010a258:	50                   	push   %eax
8010a259:	6a 18                	push   $0x18
8010a25b:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a25e:	50                   	push   %eax
8010a25f:	ff 75 e8             	push   -0x18(%ebp)
8010a262:	ff 75 08             	push   0x8(%ebp)
8010a265:	e8 80 00 00 00       	call   8010a2ea <tcp_pkt_create>
8010a26a:	83 c4 20             	add    $0x20,%esp
    }
    i8254_send(send_addr,send_size);
8010a26d:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a270:	83 ec 08             	sub    $0x8,%esp
8010a273:	50                   	push   %eax
8010a274:	ff 75 e8             	push   -0x18(%ebp)
8010a277:	e8 57 f0 ff ff       	call   801092d3 <i8254_send>
8010a27c:	83 c4 10             	add    $0x10,%esp
    seq_num++;
8010a27f:	a1 a4 a2 11 80       	mov    0x8011a2a4,%eax
8010a284:	83 c0 01             	add    $0x1,%eax
8010a287:	a3 a4 a2 11 80       	mov    %eax,0x8011a2a4
8010a28c:	eb 4a                	jmp    8010a2d8 <tcp_proc+0x1f7>
  }else if(tcp_p->code_bits[1] == TCP_CODEBITS_ACK){
8010a28e:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a291:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010a295:	3c 10                	cmp    $0x10,%al
8010a297:	75 3f                	jne    8010a2d8 <tcp_proc+0x1f7>
    if(fin_flag == 1){
8010a299:	a1 a8 a2 11 80       	mov    0x8011a2a8,%eax
8010a29e:	83 f8 01             	cmp    $0x1,%eax
8010a2a1:	75 35                	jne    8010a2d8 <tcp_proc+0x1f7>
      tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_FIN,0);
8010a2a3:	83 ec 0c             	sub    $0xc,%esp
8010a2a6:	6a 00                	push   $0x0
8010a2a8:	6a 01                	push   $0x1
8010a2aa:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010a2ad:	50                   	push   %eax
8010a2ae:	ff 75 e8             	push   -0x18(%ebp)
8010a2b1:	ff 75 08             	push   0x8(%ebp)
8010a2b4:	e8 31 00 00 00       	call   8010a2ea <tcp_pkt_create>
8010a2b9:	83 c4 20             	add    $0x20,%esp
      i8254_send(send_addr,send_size);
8010a2bc:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010a2bf:	83 ec 08             	sub    $0x8,%esp
8010a2c2:	50                   	push   %eax
8010a2c3:	ff 75 e8             	push   -0x18(%ebp)
8010a2c6:	e8 08 f0 ff ff       	call   801092d3 <i8254_send>
8010a2cb:	83 c4 10             	add    $0x10,%esp
      fin_flag = 0;
8010a2ce:	c7 05 a8 a2 11 80 00 	movl   $0x0,0x8011a2a8
8010a2d5:	00 00 00 
    }
  }
  kfree((char *)send_addr);
8010a2d8:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a2db:	83 ec 0c             	sub    $0xc,%esp
8010a2de:	50                   	push   %eax
8010a2df:	e8 0c 89 ff ff       	call   80102bf0 <kfree>
8010a2e4:	83 c4 10             	add    $0x10,%esp
}
8010a2e7:	90                   	nop
8010a2e8:	c9                   	leave
8010a2e9:	c3                   	ret

8010a2ea <tcp_pkt_create>:

void tcp_pkt_create(uint recv_addr,uint send_addr,uint *send_size,uint pkt_type,uint payload_size){
8010a2ea:	55                   	push   %ebp
8010a2eb:	89 e5                	mov    %esp,%ebp
8010a2ed:	83 ec 28             	sub    $0x28,%esp
  struct eth_pkt *eth_recv = (struct eth_pkt *)(recv_addr);
8010a2f0:	8b 45 08             	mov    0x8(%ebp),%eax
8010a2f3:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct ipv4_pkt *ipv4_recv = (struct ipv4_pkt *)(recv_addr+sizeof(struct eth_pkt));
8010a2f6:	8b 45 08             	mov    0x8(%ebp),%eax
8010a2f9:	83 c0 0e             	add    $0xe,%eax
8010a2fc:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct tcp_pkt *tcp_recv = (struct tcp_pkt *)((uint)ipv4_recv + (ipv4_recv->ver&0xF)*4);
8010a2ff:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a302:	0f b6 00             	movzbl (%eax),%eax
8010a305:	0f b6 c0             	movzbl %al,%eax
8010a308:	83 e0 0f             	and    $0xf,%eax
8010a30b:	c1 e0 02             	shl    $0x2,%eax
8010a30e:	89 c2                	mov    %eax,%edx
8010a310:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a313:	01 d0                	add    %edx,%eax
8010a315:	89 45 ec             	mov    %eax,-0x14(%ebp)

  struct eth_pkt *eth_send = (struct eth_pkt *)(send_addr);
8010a318:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a31b:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct ipv4_pkt *ipv4_send = (struct ipv4_pkt *)(send_addr + sizeof(struct eth_pkt));
8010a31e:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a321:	83 c0 0e             	add    $0xe,%eax
8010a324:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct tcp_pkt *tcp_send = (struct tcp_pkt *)((uint)ipv4_send + sizeof(struct ipv4_pkt));
8010a327:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a32a:	83 c0 14             	add    $0x14,%eax
8010a32d:	89 45 e0             	mov    %eax,-0x20(%ebp)

  *send_size = sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt) + payload_size;
8010a330:	8b 45 18             	mov    0x18(%ebp),%eax
8010a333:	8d 50 36             	lea    0x36(%eax),%edx
8010a336:	8b 45 10             	mov    0x10(%ebp),%eax
8010a339:	89 10                	mov    %edx,(%eax)

  memmove(eth_send->dst_mac,eth_recv->src_mac,6);
8010a33b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a33e:	8d 50 06             	lea    0x6(%eax),%edx
8010a341:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a344:	83 ec 04             	sub    $0x4,%esp
8010a347:	6a 06                	push   $0x6
8010a349:	52                   	push   %edx
8010a34a:	50                   	push   %eax
8010a34b:	e8 4e ae ff ff       	call   8010519e <memmove>
8010a350:	83 c4 10             	add    $0x10,%esp
  memmove(eth_send->src_mac,mac_addr,6);
8010a353:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a356:	83 c0 06             	add    $0x6,%eax
8010a359:	83 ec 04             	sub    $0x4,%esp
8010a35c:	6a 06                	push   $0x6
8010a35e:	68 c0 9f 11 80       	push   $0x80119fc0
8010a363:	50                   	push   %eax
8010a364:	e8 35 ae ff ff       	call   8010519e <memmove>
8010a369:	83 c4 10             	add    $0x10,%esp
  eth_send->type[0] = 0x08;
8010a36c:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a36f:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  eth_send->type[1] = 0x00;
8010a373:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a376:	c6 40 0d 00          	movb   $0x0,0xd(%eax)

  ipv4_send->ver = ((0x4)<<4)+((sizeof(struct ipv4_pkt)/4)&0xF);
8010a37a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a37d:	c6 00 45             	movb   $0x45,(%eax)
  ipv4_send->srv_type = 0;
8010a380:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a383:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  ipv4_send->total_len = H2N_ushort(sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt) + payload_size);
8010a387:	8b 45 18             	mov    0x18(%ebp),%eax
8010a38a:	83 c0 28             	add    $0x28,%eax
8010a38d:	0f b7 c0             	movzwl %ax,%eax
8010a390:	83 ec 0c             	sub    $0xc,%esp
8010a393:	50                   	push   %eax
8010a394:	e8 a6 f8 ff ff       	call   80109c3f <H2N_ushort>
8010a399:	83 c4 10             	add    $0x10,%esp
8010a39c:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a39f:	66 89 42 02          	mov    %ax,0x2(%edx)
  ipv4_send->id = send_id;
8010a3a3:	0f b7 15 a0 a2 11 80 	movzwl 0x8011a2a0,%edx
8010a3aa:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3ad:	66 89 50 04          	mov    %dx,0x4(%eax)
  send_id++;
8010a3b1:	0f b7 05 a0 a2 11 80 	movzwl 0x8011a2a0,%eax
8010a3b8:	83 c0 01             	add    $0x1,%eax
8010a3bb:	66 a3 a0 a2 11 80    	mov    %ax,0x8011a2a0
  ipv4_send->fragment = H2N_ushort(0x0000);
8010a3c1:	83 ec 0c             	sub    $0xc,%esp
8010a3c4:	6a 00                	push   $0x0
8010a3c6:	e8 74 f8 ff ff       	call   80109c3f <H2N_ushort>
8010a3cb:	83 c4 10             	add    $0x10,%esp
8010a3ce:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a3d1:	66 89 42 06          	mov    %ax,0x6(%edx)
  ipv4_send->ttl = 255;
8010a3d5:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3d8:	c6 40 08 ff          	movb   $0xff,0x8(%eax)
  ipv4_send->protocol = IPV4_TYPE_TCP;
8010a3dc:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3df:	c6 40 09 06          	movb   $0x6,0x9(%eax)
  memmove(ipv4_send->src_ip,my_ip,4);
8010a3e3:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a3e6:	83 c0 0c             	add    $0xc,%eax
8010a3e9:	83 ec 04             	sub    $0x4,%esp
8010a3ec:	6a 04                	push   $0x4
8010a3ee:	68 04 f5 10 80       	push   $0x8010f504
8010a3f3:	50                   	push   %eax
8010a3f4:	e8 a5 ad ff ff       	call   8010519e <memmove>
8010a3f9:	83 c4 10             	add    $0x10,%esp
  memmove(ipv4_send->dst_ip,ipv4_recv->src_ip,4);
8010a3fc:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a3ff:	8d 50 0c             	lea    0xc(%eax),%edx
8010a402:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a405:	83 c0 10             	add    $0x10,%eax
8010a408:	83 ec 04             	sub    $0x4,%esp
8010a40b:	6a 04                	push   $0x4
8010a40d:	52                   	push   %edx
8010a40e:	50                   	push   %eax
8010a40f:	e8 8a ad ff ff       	call   8010519e <memmove>
8010a414:	83 c4 10             	add    $0x10,%esp
  ipv4_send->chk_sum = 0;
8010a417:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a41a:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
  ipv4_send->chk_sum = H2N_ushort(ipv4_chksum((uint)ipv4_send));
8010a420:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a423:	83 ec 0c             	sub    $0xc,%esp
8010a426:	50                   	push   %eax
8010a427:	e8 08 f9 ff ff       	call   80109d34 <ipv4_chksum>
8010a42c:	83 c4 10             	add    $0x10,%esp
8010a42f:	0f b7 c0             	movzwl %ax,%eax
8010a432:	83 ec 0c             	sub    $0xc,%esp
8010a435:	50                   	push   %eax
8010a436:	e8 04 f8 ff ff       	call   80109c3f <H2N_ushort>
8010a43b:	83 c4 10             	add    $0x10,%esp
8010a43e:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a441:	66 89 42 0a          	mov    %ax,0xa(%edx)
  

  tcp_send->src_port = tcp_recv->dst_port;
8010a445:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a448:	0f b7 50 02          	movzwl 0x2(%eax),%edx
8010a44c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a44f:	66 89 10             	mov    %dx,(%eax)
  tcp_send->dst_port = tcp_recv->src_port;
8010a452:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a455:	0f b7 10             	movzwl (%eax),%edx
8010a458:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a45b:	66 89 50 02          	mov    %dx,0x2(%eax)
  tcp_send->seq_num = H2N_uint(seq_num);
8010a45f:	a1 a4 a2 11 80       	mov    0x8011a2a4,%eax
8010a464:	83 ec 0c             	sub    $0xc,%esp
8010a467:	50                   	push   %eax
8010a468:	e8 e9 f7 ff ff       	call   80109c56 <H2N_uint>
8010a46d:	83 c4 10             	add    $0x10,%esp
8010a470:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a473:	89 42 04             	mov    %eax,0x4(%edx)
  tcp_send->ack_num = tcp_recv->seq_num + (1<<(8*3));
8010a476:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a479:	8b 40 04             	mov    0x4(%eax),%eax
8010a47c:	8d 90 00 00 00 01    	lea    0x1000000(%eax),%edx
8010a482:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a485:	89 50 08             	mov    %edx,0x8(%eax)

  tcp_send->code_bits[0] = 0;
8010a488:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a48b:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
  tcp_send->code_bits[1] = 0;
8010a48f:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a492:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
  tcp_send->code_bits[0] = 5<<4;
8010a496:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a499:	c6 40 0c 50          	movb   $0x50,0xc(%eax)
  tcp_send->code_bits[1] = pkt_type;
8010a49d:	8b 45 14             	mov    0x14(%ebp),%eax
8010a4a0:	89 c2                	mov    %eax,%edx
8010a4a2:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a4a5:	88 50 0d             	mov    %dl,0xd(%eax)

  tcp_send->window = H2N_ushort(14480);
8010a4a8:	83 ec 0c             	sub    $0xc,%esp
8010a4ab:	68 90 38 00 00       	push   $0x3890
8010a4b0:	e8 8a f7 ff ff       	call   80109c3f <H2N_ushort>
8010a4b5:	83 c4 10             	add    $0x10,%esp
8010a4b8:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a4bb:	66 89 42 0e          	mov    %ax,0xe(%edx)
  tcp_send->urgent_ptr = 0;
8010a4bf:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a4c2:	66 c7 40 12 00 00    	movw   $0x0,0x12(%eax)
  tcp_send->chk_sum = 0;
8010a4c8:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a4cb:	66 c7 40 10 00 00    	movw   $0x0,0x10(%eax)

  tcp_send->chk_sum = H2N_ushort(tcp_chksum((uint)(ipv4_send))+8);
8010a4d1:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a4d4:	83 ec 0c             	sub    $0xc,%esp
8010a4d7:	50                   	push   %eax
8010a4d8:	e8 1f 00 00 00       	call   8010a4fc <tcp_chksum>
8010a4dd:	83 c4 10             	add    $0x10,%esp
8010a4e0:	83 c0 08             	add    $0x8,%eax
8010a4e3:	0f b7 c0             	movzwl %ax,%eax
8010a4e6:	83 ec 0c             	sub    $0xc,%esp
8010a4e9:	50                   	push   %eax
8010a4ea:	e8 50 f7 ff ff       	call   80109c3f <H2N_ushort>
8010a4ef:	83 c4 10             	add    $0x10,%esp
8010a4f2:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a4f5:	66 89 42 10          	mov    %ax,0x10(%edx)


}
8010a4f9:	90                   	nop
8010a4fa:	c9                   	leave
8010a4fb:	c3                   	ret

8010a4fc <tcp_chksum>:

ushort tcp_chksum(uint tcp_addr){
8010a4fc:	55                   	push   %ebp
8010a4fd:	89 e5                	mov    %esp,%ebp
8010a4ff:	83 ec 38             	sub    $0x38,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(tcp_addr);
8010a502:	8b 45 08             	mov    0x8(%ebp),%eax
8010a505:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct tcp_pkt *tcp_p = (struct tcp_pkt *)((uint)ipv4_p + sizeof(struct ipv4_pkt));
8010a508:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a50b:	83 c0 14             	add    $0x14,%eax
8010a50e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct tcp_dummy tcp_dummy;
  
  memmove(tcp_dummy.src_ip,my_ip,4);
8010a511:	83 ec 04             	sub    $0x4,%esp
8010a514:	6a 04                	push   $0x4
8010a516:	68 04 f5 10 80       	push   $0x8010f504
8010a51b:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a51e:	50                   	push   %eax
8010a51f:	e8 7a ac ff ff       	call   8010519e <memmove>
8010a524:	83 c4 10             	add    $0x10,%esp
  memmove(tcp_dummy.dst_ip,ipv4_p->src_ip,4);
8010a527:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a52a:	83 c0 0c             	add    $0xc,%eax
8010a52d:	83 ec 04             	sub    $0x4,%esp
8010a530:	6a 04                	push   $0x4
8010a532:	50                   	push   %eax
8010a533:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a536:	83 c0 04             	add    $0x4,%eax
8010a539:	50                   	push   %eax
8010a53a:	e8 5f ac ff ff       	call   8010519e <memmove>
8010a53f:	83 c4 10             	add    $0x10,%esp
  tcp_dummy.padding = 0;
8010a542:	c6 45 dc 00          	movb   $0x0,-0x24(%ebp)
  tcp_dummy.protocol = IPV4_TYPE_TCP;
8010a546:	c6 45 dd 06          	movb   $0x6,-0x23(%ebp)
  tcp_dummy.tcp_len = H2N_ushort(N2H_ushort(ipv4_p->total_len) - sizeof(struct ipv4_pkt));
8010a54a:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a54d:	0f b7 40 02          	movzwl 0x2(%eax),%eax
8010a551:	0f b7 c0             	movzwl %ax,%eax
8010a554:	83 ec 0c             	sub    $0xc,%esp
8010a557:	50                   	push   %eax
8010a558:	e8 cb f6 ff ff       	call   80109c28 <N2H_ushort>
8010a55d:	83 c4 10             	add    $0x10,%esp
8010a560:	83 e8 14             	sub    $0x14,%eax
8010a563:	0f b7 c0             	movzwl %ax,%eax
8010a566:	83 ec 0c             	sub    $0xc,%esp
8010a569:	50                   	push   %eax
8010a56a:	e8 d0 f6 ff ff       	call   80109c3f <H2N_ushort>
8010a56f:	83 c4 10             	add    $0x10,%esp
8010a572:	66 89 45 de          	mov    %ax,-0x22(%ebp)
  uint chk_sum = 0;
8010a576:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  uchar *bin = (uchar *)(&tcp_dummy);
8010a57d:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a580:	89 45 e0             	mov    %eax,-0x20(%ebp)
  for(int i=0;i<6;i++){
8010a583:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
8010a58a:	eb 33                	jmp    8010a5bf <tcp_chksum+0xc3>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a58c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a58f:	01 c0                	add    %eax,%eax
8010a591:	89 c2                	mov    %eax,%edx
8010a593:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a596:	01 d0                	add    %edx,%eax
8010a598:	0f b6 00             	movzbl (%eax),%eax
8010a59b:	0f b6 c0             	movzbl %al,%eax
8010a59e:	c1 e0 08             	shl    $0x8,%eax
8010a5a1:	89 c2                	mov    %eax,%edx
8010a5a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a5a6:	01 c0                	add    %eax,%eax
8010a5a8:	8d 48 01             	lea    0x1(%eax),%ecx
8010a5ab:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a5ae:	01 c8                	add    %ecx,%eax
8010a5b0:	0f b6 00             	movzbl (%eax),%eax
8010a5b3:	0f b6 c0             	movzbl %al,%eax
8010a5b6:	01 d0                	add    %edx,%eax
8010a5b8:	01 45 f4             	add    %eax,-0xc(%ebp)
  for(int i=0;i<6;i++){
8010a5bb:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
8010a5bf:	83 7d f0 05          	cmpl   $0x5,-0x10(%ebp)
8010a5c3:	7e c7                	jle    8010a58c <tcp_chksum+0x90>
  }

  bin = (uchar *)(tcp_p);
8010a5c5:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a5c8:	89 45 e0             	mov    %eax,-0x20(%ebp)
  for(int i=0;i<(N2H_ushort(tcp_dummy.tcp_len)/2);i++){
8010a5cb:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
8010a5d2:	eb 33                	jmp    8010a607 <tcp_chksum+0x10b>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a5d4:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a5d7:	01 c0                	add    %eax,%eax
8010a5d9:	89 c2                	mov    %eax,%edx
8010a5db:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a5de:	01 d0                	add    %edx,%eax
8010a5e0:	0f b6 00             	movzbl (%eax),%eax
8010a5e3:	0f b6 c0             	movzbl %al,%eax
8010a5e6:	c1 e0 08             	shl    $0x8,%eax
8010a5e9:	89 c2                	mov    %eax,%edx
8010a5eb:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a5ee:	01 c0                	add    %eax,%eax
8010a5f0:	8d 48 01             	lea    0x1(%eax),%ecx
8010a5f3:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a5f6:	01 c8                	add    %ecx,%eax
8010a5f8:	0f b6 00             	movzbl (%eax),%eax
8010a5fb:	0f b6 c0             	movzbl %al,%eax
8010a5fe:	01 d0                	add    %edx,%eax
8010a600:	01 45 f4             	add    %eax,-0xc(%ebp)
  for(int i=0;i<(N2H_ushort(tcp_dummy.tcp_len)/2);i++){
8010a603:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
8010a607:	0f b7 45 de          	movzwl -0x22(%ebp),%eax
8010a60b:	0f b7 c0             	movzwl %ax,%eax
8010a60e:	83 ec 0c             	sub    $0xc,%esp
8010a611:	50                   	push   %eax
8010a612:	e8 11 f6 ff ff       	call   80109c28 <N2H_ushort>
8010a617:	83 c4 10             	add    $0x10,%esp
8010a61a:	66 d1 e8             	shr    $1,%ax
8010a61d:	0f b7 c0             	movzwl %ax,%eax
8010a620:	39 45 ec             	cmp    %eax,-0x14(%ebp)
8010a623:	7c af                	jl     8010a5d4 <tcp_chksum+0xd8>
  }
  chk_sum += (chk_sum>>8*2);
8010a625:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a628:	c1 e8 10             	shr    $0x10,%eax
8010a62b:	01 45 f4             	add    %eax,-0xc(%ebp)
  return ~(chk_sum);
8010a62e:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a631:	f7 d0                	not    %eax
}
8010a633:	c9                   	leave
8010a634:	c3                   	ret

8010a635 <tcp_fin>:

void tcp_fin(){
8010a635:	55                   	push   %ebp
8010a636:	89 e5                	mov    %esp,%ebp
  fin_flag =1;
8010a638:	c7 05 a8 a2 11 80 01 	movl   $0x1,0x8011a2a8
8010a63f:	00 00 00 
}
8010a642:	90                   	nop
8010a643:	5d                   	pop    %ebp
8010a644:	c3                   	ret

8010a645 <http_proc>:
#include "defs.h"
#include "types.h"
#include "tcp.h"


void http_proc(uint recv, uint recv_size, uint send, uint *send_size){
8010a645:	55                   	push   %ebp
8010a646:	89 e5                	mov    %esp,%ebp
8010a648:	83 ec 18             	sub    $0x18,%esp
  int len;
  len = http_strcpy((char *)send,"HTTP/1.0 200 OK \r\n",0);
8010a64b:	8b 45 10             	mov    0x10(%ebp),%eax
8010a64e:	83 ec 04             	sub    $0x4,%esp
8010a651:	6a 00                	push   $0x0
8010a653:	68 0b c7 10 80       	push   $0x8010c70b
8010a658:	50                   	push   %eax
8010a659:	e8 65 00 00 00       	call   8010a6c3 <http_strcpy>
8010a65e:	83 c4 10             	add    $0x10,%esp
8010a661:	89 45 f4             	mov    %eax,-0xc(%ebp)
  len += http_strcpy((char *)send,"Content-Type: text/html \r\n",len);
8010a664:	8b 45 10             	mov    0x10(%ebp),%eax
8010a667:	83 ec 04             	sub    $0x4,%esp
8010a66a:	ff 75 f4             	push   -0xc(%ebp)
8010a66d:	68 1e c7 10 80       	push   $0x8010c71e
8010a672:	50                   	push   %eax
8010a673:	e8 4b 00 00 00       	call   8010a6c3 <http_strcpy>
8010a678:	83 c4 10             	add    $0x10,%esp
8010a67b:	01 45 f4             	add    %eax,-0xc(%ebp)
  len += http_strcpy((char *)send,"\r\nHello World!\r\n",len);
8010a67e:	8b 45 10             	mov    0x10(%ebp),%eax
8010a681:	83 ec 04             	sub    $0x4,%esp
8010a684:	ff 75 f4             	push   -0xc(%ebp)
8010a687:	68 39 c7 10 80       	push   $0x8010c739
8010a68c:	50                   	push   %eax
8010a68d:	e8 31 00 00 00       	call   8010a6c3 <http_strcpy>
8010a692:	83 c4 10             	add    $0x10,%esp
8010a695:	01 45 f4             	add    %eax,-0xc(%ebp)
  if(len%2 != 0){
8010a698:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a69b:	83 e0 01             	and    $0x1,%eax
8010a69e:	85 c0                	test   %eax,%eax
8010a6a0:	74 11                	je     8010a6b3 <http_proc+0x6e>
    char *payload = (char *)send;
8010a6a2:	8b 45 10             	mov    0x10(%ebp),%eax
8010a6a5:	89 45 f0             	mov    %eax,-0x10(%ebp)
    payload[len] = 0;
8010a6a8:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010a6ab:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a6ae:	01 d0                	add    %edx,%eax
8010a6b0:	c6 00 00             	movb   $0x0,(%eax)
  }
  *send_size = len;
8010a6b3:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010a6b6:	8b 45 14             	mov    0x14(%ebp),%eax
8010a6b9:	89 10                	mov    %edx,(%eax)
  tcp_fin();
8010a6bb:	e8 75 ff ff ff       	call   8010a635 <tcp_fin>
}
8010a6c0:	90                   	nop
8010a6c1:	c9                   	leave
8010a6c2:	c3                   	ret

8010a6c3 <http_strcpy>:

int http_strcpy(char *dst,const char *src,int start_index){
8010a6c3:	55                   	push   %ebp
8010a6c4:	89 e5                	mov    %esp,%ebp
8010a6c6:	83 ec 10             	sub    $0x10,%esp
  int i = 0;
8010a6c9:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while(src[i]){
8010a6d0:	eb 20                	jmp    8010a6f2 <http_strcpy+0x2f>
    dst[start_index+i] = src[i];
8010a6d2:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a6d5:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a6d8:	01 d0                	add    %edx,%eax
8010a6da:	8b 4d 10             	mov    0x10(%ebp),%ecx
8010a6dd:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a6e0:	01 ca                	add    %ecx,%edx
8010a6e2:	89 d1                	mov    %edx,%ecx
8010a6e4:	8b 55 08             	mov    0x8(%ebp),%edx
8010a6e7:	01 ca                	add    %ecx,%edx
8010a6e9:	0f b6 00             	movzbl (%eax),%eax
8010a6ec:	88 02                	mov    %al,(%edx)
    i++;
8010a6ee:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  while(src[i]){
8010a6f2:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a6f5:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a6f8:	01 d0                	add    %edx,%eax
8010a6fa:	0f b6 00             	movzbl (%eax),%eax
8010a6fd:	84 c0                	test   %al,%al
8010a6ff:	75 d1                	jne    8010a6d2 <http_strcpy+0xf>
  }
  return i;
8010a701:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010a704:	c9                   	leave
8010a705:	c3                   	ret
