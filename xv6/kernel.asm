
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
8010005a:	bc b0 b0 11 80       	mov    $0x8011b0b0,%esp
  # Jump to main(), and switch to executing at
  # high addresses. The indirect call is needed because
  # the assembler produces a PC-relative instruction
  # for a direct jump.
#  jz .waiting_main
  movl $main, %edx
8010005f:	ba 2b 38 10 80       	mov    $0x8010382b,%edx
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
8010006f:	68 c0 a3 10 80       	push   $0x8010a3c0
80100074:	68 00 00 11 80       	push   $0x80110000
80100079:	e8 22 4b 00 00       	call   80104ba0 <initlock>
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
801000bd:	68 c7 a3 10 80       	push   $0x8010a3c7
801000c2:	50                   	push   %eax
801000c3:	e8 7b 49 00 00       	call   80104a43 <initsleeplock>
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
80100101:	e8 bc 4a 00 00       	call   80104bc2 <acquire>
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
80100140:	e8 eb 4a 00 00       	call   80104c30 <release>
80100145:	83 c4 10             	add    $0x10,%esp
      acquiresleep(&b->lock);
80100148:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010014b:	83 c0 0c             	add    $0xc,%eax
8010014e:	83 ec 0c             	sub    $0xc,%esp
80100151:	50                   	push   %eax
80100152:	e8 28 49 00 00       	call   80104a7f <acquiresleep>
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
801001c1:	e8 6a 4a 00 00       	call   80104c30 <release>
801001c6:	83 c4 10             	add    $0x10,%esp
      acquiresleep(&b->lock);
801001c9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001cc:	83 c0 0c             	add    $0xc,%eax
801001cf:	83 ec 0c             	sub    $0xc,%esp
801001d2:	50                   	push   %eax
801001d3:	e8 a7 48 00 00       	call   80104a7f <acquiresleep>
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
801001f5:	68 ce a3 10 80       	push   $0x8010a3ce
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
8010024a:	e8 e2 48 00 00       	call   80104b31 <holdingsleep>
8010024f:	83 c4 10             	add    $0x10,%esp
80100252:	85 c0                	test   %eax,%eax
80100254:	75 0d                	jne    80100263 <bwrite+0x29>
    panic("bwrite");
80100256:	83 ec 0c             	sub    $0xc,%esp
80100259:	68 df a3 10 80       	push   $0x8010a3df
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
80100293:	e8 99 48 00 00       	call   80104b31 <holdingsleep>
80100298:	83 c4 10             	add    $0x10,%esp
8010029b:	85 c0                	test   %eax,%eax
8010029d:	75 0d                	jne    801002ac <brelse+0x29>
    panic("brelse");
8010029f:	83 ec 0c             	sub    $0xc,%esp
801002a2:	68 e6 a3 10 80       	push   $0x8010a3e6
801002a7:	e8 fd 02 00 00       	call   801005a9 <panic>

  releasesleep(&b->lock);
801002ac:	8b 45 08             	mov    0x8(%ebp),%eax
801002af:	83 c0 0c             	add    $0xc,%eax
801002b2:	83 ec 0c             	sub    $0xc,%esp
801002b5:	50                   	push   %eax
801002b6:	e8 28 48 00 00       	call   80104ae3 <releasesleep>
801002bb:	83 c4 10             	add    $0x10,%esp

  acquire(&bcache.lock);
801002be:	83 ec 0c             	sub    $0xc,%esp
801002c1:	68 00 00 11 80       	push   $0x80110000
801002c6:	e8 f7 48 00 00       	call   80104bc2 <acquire>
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
80100336:	e8 f5 48 00 00       	call   80104c30 <release>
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
80100410:	e8 ad 47 00 00       	call   80104bc2 <acquire>
80100415:	83 c4 10             	add    $0x10,%esp

  if (fmt == 0)
80100418:	8b 45 08             	mov    0x8(%ebp),%eax
8010041b:	85 c0                	test   %eax,%eax
8010041d:	75 0d                	jne    8010042c <cprintf+0x38>
    panic("null fmt");
8010041f:	83 ec 0c             	sub    $0xc,%esp
80100422:	68 ed a3 10 80       	push   $0x8010a3ed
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
80100510:	c7 45 ec f6 a3 10 80 	movl   $0x8010a3f6,-0x14(%ebp)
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
8010059e:	e8 8d 46 00 00       	call   80104c30 <release>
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
801005be:	e8 fd 29 00 00       	call   80102fc0 <lapicid>
801005c3:	83 ec 08             	sub    $0x8,%esp
801005c6:	50                   	push   %eax
801005c7:	68 fd a3 10 80       	push   $0x8010a3fd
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
801005e6:	68 11 a4 10 80       	push   $0x8010a411
801005eb:	e8 04 fe ff ff       	call   801003f4 <cprintf>
801005f0:	83 c4 10             	add    $0x10,%esp
  getcallerpcs(&s, pcs);
801005f3:	83 ec 08             	sub    $0x8,%esp
801005f6:	8d 45 cc             	lea    -0x34(%ebp),%eax
801005f9:	50                   	push   %eax
801005fa:	8d 45 08             	lea    0x8(%ebp),%eax
801005fd:	50                   	push   %eax
801005fe:	e8 7f 46 00 00       	call   80104c82 <getcallerpcs>
80100603:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
80100606:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010060d:	eb 1c                	jmp    8010062b <panic+0x82>
    cprintf(" %p", pcs[i]);
8010060f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100612:	8b 44 85 cc          	mov    -0x34(%ebp,%eax,4),%eax
80100616:	83 ec 08             	sub    $0x8,%esp
80100619:	50                   	push   %eax
8010061a:	68 13 a4 10 80       	push   $0x8010a413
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
801006a1:	e8 8f 7c 00 00       	call   80108335 <graphic_scroll_up>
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
801006f4:	e8 3c 7c 00 00       	call   80108335 <graphic_scroll_up>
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
80100756:	e8 47 7c 00 00       	call   801083a2 <font_render>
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
80100793:	e8 16 60 00 00       	call   801067ae <uartputc>
80100798:	83 c4 10             	add    $0x10,%esp
8010079b:	83 ec 0c             	sub    $0xc,%esp
8010079e:	6a 20                	push   $0x20
801007a0:	e8 09 60 00 00       	call   801067ae <uartputc>
801007a5:	83 c4 10             	add    $0x10,%esp
801007a8:	83 ec 0c             	sub    $0xc,%esp
801007ab:	6a 08                	push   $0x8
801007ad:	e8 fc 5f 00 00       	call   801067ae <uartputc>
801007b2:	83 c4 10             	add    $0x10,%esp
801007b5:	eb 0e                	jmp    801007c5 <consputc+0x57>
  } else {
    uartputc(c);
801007b7:	83 ec 0c             	sub    $0xc,%esp
801007ba:	ff 75 08             	push   0x8(%ebp)
801007bd:	e8 ec 5f 00 00       	call   801067ae <uartputc>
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
801007eb:	e8 d2 43 00 00       	call   80104bc2 <acquire>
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
8010093f:	e8 40 3f 00 00       	call   80104884 <wakeup>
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
8010096a:	e8 c1 42 00 00       	call   80104c30 <release>
8010096f:	83 c4 10             	add    $0x10,%esp
  if(doprocdump) {
80100972:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80100976:	74 05                	je     8010097d <consoleintr+0x1a7>
    procdump();  // now call procdump() wo. cons.lock held
80100978:	e8 c2 3f 00 00       	call   8010493f <procdump>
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
801009a2:	e8 1b 42 00 00       	call   80104bc2 <acquire>
801009a7:	83 c4 10             	add    $0x10,%esp
  while(n > 0){
801009aa:	e9 ab 00 00 00       	jmp    80100a5a <consoleread+0xda>
    while(input.r == input.w){
      if(myproc()->killed){
801009af:	e8 40 35 00 00       	call   80103ef4 <myproc>
801009b4:	8b 40 24             	mov    0x24(%eax),%eax
801009b7:	85 c0                	test   %eax,%eax
801009b9:	74 28                	je     801009e3 <consoleread+0x63>
        release(&cons.lock);
801009bb:	83 ec 0c             	sub    $0xc,%esp
801009be:	68 00 4a 11 80       	push   $0x80114a00
801009c3:	e8 68 42 00 00       	call   80104c30 <release>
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
801009f0:	e8 a8 3d 00 00       	call   8010479d <sleep>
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
80100a6e:	e8 bd 41 00 00       	call   80104c30 <release>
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
80100aac:	e8 11 41 00 00       	call   80104bc2 <acquire>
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
80100aee:	e8 3d 41 00 00       	call   80104c30 <release>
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
80100b1c:	68 17 a4 10 80       	push   $0x8010a417
80100b21:	68 00 4a 11 80       	push   $0x80114a00
80100b26:	e8 75 40 00 00       	call   80104ba0 <initlock>
80100b2b:	83 c4 10             	add    $0x10,%esp

  devsw[CONSOLE].write = consolewrite;
80100b2e:	c7 05 4c 4a 11 80 90 	movl   $0x80100a90,0x80114a4c
80100b35:	0a 10 80 
  devsw[CONSOLE].read = consoleread;
80100b38:	c7 05 48 4a 11 80 80 	movl   $0x80100980,0x80114a48
80100b3f:	09 10 80 
  
  char *p;
  for(p="Starting XV6_UEFI...\n"; *p; p++)
80100b42:	c7 45 f4 1f a4 10 80 	movl   $0x8010a41f,-0xc(%ebp)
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
80100b7f:	e8 76 1f 00 00       	call   80102afa <ioapicenable>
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
80100b93:	e8 5c 33 00 00       	call   80103ef4 <myproc>
80100b98:	89 45 d0             	mov    %eax,-0x30(%ebp)

  begin_op();
80100b9b:	e8 62 29 00 00       	call   80103502 <begin_op>

  if((ip = namei(path)) == 0){
80100ba0:	83 ec 0c             	sub    $0xc,%esp
80100ba3:	ff 75 08             	push   0x8(%ebp)
80100ba6:	e8 7a 19 00 00       	call   80102525 <namei>
80100bab:	83 c4 10             	add    $0x10,%esp
80100bae:	89 45 d8             	mov    %eax,-0x28(%ebp)
80100bb1:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
80100bb5:	75 1f                	jne    80100bd6 <exec+0x4c>
    end_op();
80100bb7:	e8 d2 29 00 00       	call   8010358e <end_op>
    cprintf("exec: fail\n");
80100bbc:	83 ec 0c             	sub    $0xc,%esp
80100bbf:	68 35 a4 10 80       	push   $0x8010a435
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
80100c1b:	e8 8a 6b 00 00       	call   801077aa <setupkvm>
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
80100cc1:	e8 de 6e 00 00       	call   80107ba4 <allocuvm>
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
80100d07:	e8 cb 6d 00 00       	call   80107ad7 <loaduvm>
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
80100d48:	e8 41 28 00 00       	call   8010358e <end_op>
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
80100d76:	e8 29 6e 00 00       	call   80107ba4 <allocuvm>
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
80100d9a:	e8 67 70 00 00       	call   80107e06 <clearpteu>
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
80100dd3:	e8 ae 42 00 00       	call   80105086 <strlen>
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
80100e00:	e8 81 42 00 00       	call   80105086 <strlen>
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
80100e26:	e8 7a 71 00 00       	call   80107fa5 <copyout>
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
80100ec2:	e8 de 70 00 00       	call   80107fa5 <copyout>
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
80100f10:	e8 26 41 00 00       	call   8010503b <safestrcpy>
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
80100f53:	e8 70 69 00 00       	call   801078c8 <switchuvm>
80100f58:	83 c4 10             	add    $0x10,%esp
  freevm(oldpgdir);
80100f5b:	83 ec 0c             	sub    $0xc,%esp
80100f5e:	ff 75 cc             	push   -0x34(%ebp)
80100f61:	e8 07 6e 00 00       	call   80107d6d <freevm>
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
80100fa1:	e8 c7 6d 00 00       	call   80107d6d <freevm>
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
80100fbd:	e8 cc 25 00 00       	call   8010358e <end_op>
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
80100fd2:	68 41 a4 10 80       	push   $0x8010a441
80100fd7:	68 a0 4a 11 80       	push   $0x80114aa0
80100fdc:	e8 bf 3b 00 00       	call   80104ba0 <initlock>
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
80100ff5:	e8 c8 3b 00 00       	call   80104bc2 <acquire>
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
80101022:	e8 09 3c 00 00       	call   80104c30 <release>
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
80101045:	e8 e6 3b 00 00       	call   80104c30 <release>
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
80101062:	e8 5b 3b 00 00       	call   80104bc2 <acquire>
80101067:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
8010106a:	8b 45 08             	mov    0x8(%ebp),%eax
8010106d:	8b 40 04             	mov    0x4(%eax),%eax
80101070:	85 c0                	test   %eax,%eax
80101072:	7f 0d                	jg     80101081 <filedup+0x2d>
    panic("filedup");
80101074:	83 ec 0c             	sub    $0xc,%esp
80101077:	68 48 a4 10 80       	push   $0x8010a448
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
80101098:	e8 93 3b 00 00       	call   80104c30 <release>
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
801010b3:	e8 0a 3b 00 00       	call   80104bc2 <acquire>
801010b8:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
801010bb:	8b 45 08             	mov    0x8(%ebp),%eax
801010be:	8b 40 04             	mov    0x4(%eax),%eax
801010c1:	85 c0                	test   %eax,%eax
801010c3:	7f 0d                	jg     801010d2 <fileclose+0x2d>
    panic("fileclose");
801010c5:	83 ec 0c             	sub    $0xc,%esp
801010c8:	68 50 a4 10 80       	push   $0x8010a450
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
801010f3:	e8 38 3b 00 00       	call   80104c30 <release>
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
80101141:	e8 ea 3a 00 00       	call   80104c30 <release>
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
80101160:	e8 1e 2a 00 00       	call   80103b83 <pipeclose>
80101165:	83 c4 10             	add    $0x10,%esp
80101168:	eb 21                	jmp    8010118b <fileclose+0xe6>
  else if(ff.type == FD_INODE){
8010116a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010116d:	83 f8 02             	cmp    $0x2,%eax
80101170:	75 19                	jne    8010118b <fileclose+0xe6>
    begin_op();
80101172:	e8 8b 23 00 00       	call   80103502 <begin_op>
    iput(ff.ip);
80101177:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010117a:	83 ec 0c             	sub    $0xc,%esp
8010117d:	50                   	push   %eax
8010117e:	e8 d0 09 00 00       	call   80101b53 <iput>
80101183:	83 c4 10             	add    $0x10,%esp
    end_op();
80101186:	e8 03 24 00 00       	call   8010358e <end_op>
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
80101219:	e8 12 2b 00 00       	call   80103d30 <piperead>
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
80101290:	68 5a a4 10 80       	push   $0x8010a45a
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
801012d2:	e8 57 29 00 00       	call   80103c2e <pipewrite>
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
80101317:	e8 e6 21 00 00       	call   80103502 <begin_op>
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
8010137d:	e8 0c 22 00 00       	call   8010358e <end_op>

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
80101393:	68 63 a4 10 80       	push   $0x8010a463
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
801013c9:	68 73 a4 10 80       	push   $0x8010a473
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
80101401:	e8 f1 3a 00 00       	call   80104ef7 <memmove>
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
80101447:	e8 ec 39 00 00       	call   80104e38 <memset>
8010144c:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
8010144f:	83 ec 0c             	sub    $0xc,%esp
80101452:	ff 75 f4             	push   -0xc(%ebp)
80101455:	e8 e1 22 00 00       	call   8010373b <log_write>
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
80101521:	e8 15 22 00 00       	call   8010373b <log_write>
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
801015a5:	68 80 a4 10 80       	push   $0x8010a480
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
80101630:	68 96 a4 10 80       	push   $0x8010a496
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
80101668:	e8 ce 20 00 00       	call   8010373b <log_write>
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
80101694:	68 a9 a4 10 80       	push   $0x8010a4a9
80101699:	68 60 54 11 80       	push   $0x80115460
8010169e:	e8 fd 34 00 00       	call   80104ba0 <initlock>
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
801016ca:	68 b0 a4 10 80       	push   $0x8010a4b0
801016cf:	50                   	push   %eax
801016d0:	e8 6e 33 00 00       	call   80104a43 <initsleeplock>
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
80101729:	68 b8 a4 10 80       	push   $0x8010a4b8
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
801017a2:	e8 91 36 00 00       	call   80104e38 <memset>
801017a7:	83 c4 10             	add    $0x10,%esp
      dip->type = type;
801017aa:	8b 45 ec             	mov    -0x14(%ebp),%eax
801017ad:	0f b7 55 e4          	movzwl -0x1c(%ebp),%edx
801017b1:	66 89 10             	mov    %dx,(%eax)
      log_write(bp);   // mark it allocated on the disk
801017b4:	83 ec 0c             	sub    $0xc,%esp
801017b7:	ff 75 f0             	push   -0x10(%ebp)
801017ba:	e8 7c 1f 00 00       	call   8010373b <log_write>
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
80101809:	68 0b a5 10 80       	push   $0x8010a50b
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
801018af:	e8 43 36 00 00       	call   80104ef7 <memmove>
801018b4:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
801018b7:	83 ec 0c             	sub    $0xc,%esp
801018ba:	ff 75 f4             	push   -0xc(%ebp)
801018bd:	e8 79 1e 00 00       	call   8010373b <log_write>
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
801018e4:	e8 d9 32 00 00       	call   80104bc2 <acquire>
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
80101932:	e8 f9 32 00 00       	call   80104c30 <release>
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
8010196e:	68 1d a5 10 80       	push   $0x8010a51d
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
801019ab:	e8 80 32 00 00       	call   80104c30 <release>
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
801019c6:	e8 f7 31 00 00       	call   80104bc2 <acquire>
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
801019e5:	e8 46 32 00 00       	call   80104c30 <release>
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
80101a0b:	68 2d a5 10 80       	push   $0x8010a52d
80101a10:	e8 94 eb ff ff       	call   801005a9 <panic>

  acquiresleep(&ip->lock);
80101a15:	8b 45 08             	mov    0x8(%ebp),%eax
80101a18:	83 c0 0c             	add    $0xc,%eax
80101a1b:	83 ec 0c             	sub    $0xc,%esp
80101a1e:	50                   	push   %eax
80101a1f:	e8 5b 30 00 00       	call   80104a7f <acquiresleep>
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
80101ac9:	e8 29 34 00 00       	call   80104ef7 <memmove>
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
80101af8:	68 33 a5 10 80       	push   $0x8010a533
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
80101b1b:	e8 11 30 00 00       	call   80104b31 <holdingsleep>
80101b20:	83 c4 10             	add    $0x10,%esp
80101b23:	85 c0                	test   %eax,%eax
80101b25:	74 0a                	je     80101b31 <iunlock+0x2c>
80101b27:	8b 45 08             	mov    0x8(%ebp),%eax
80101b2a:	8b 40 08             	mov    0x8(%eax),%eax
80101b2d:	85 c0                	test   %eax,%eax
80101b2f:	7f 0d                	jg     80101b3e <iunlock+0x39>
    panic("iunlock");
80101b31:	83 ec 0c             	sub    $0xc,%esp
80101b34:	68 42 a5 10 80       	push   $0x8010a542
80101b39:	e8 6b ea ff ff       	call   801005a9 <panic>

  releasesleep(&ip->lock);
80101b3e:	8b 45 08             	mov    0x8(%ebp),%eax
80101b41:	83 c0 0c             	add    $0xc,%eax
80101b44:	83 ec 0c             	sub    $0xc,%esp
80101b47:	50                   	push   %eax
80101b48:	e8 96 2f 00 00       	call   80104ae3 <releasesleep>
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
80101b63:	e8 17 2f 00 00       	call   80104a7f <acquiresleep>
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
80101b89:	e8 34 30 00 00       	call   80104bc2 <acquire>
80101b8e:	83 c4 10             	add    $0x10,%esp
    int r = ip->ref;
80101b91:	8b 45 08             	mov    0x8(%ebp),%eax
80101b94:	8b 40 08             	mov    0x8(%eax),%eax
80101b97:	89 45 f4             	mov    %eax,-0xc(%ebp)
    release(&icache.lock);
80101b9a:	83 ec 0c             	sub    $0xc,%esp
80101b9d:	68 60 54 11 80       	push   $0x80115460
80101ba2:	e8 89 30 00 00       	call   80104c30 <release>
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
80101be9:	e8 f5 2e 00 00       	call   80104ae3 <releasesleep>
80101bee:	83 c4 10             	add    $0x10,%esp

  acquire(&icache.lock);
80101bf1:	83 ec 0c             	sub    $0xc,%esp
80101bf4:	68 60 54 11 80       	push   $0x80115460
80101bf9:	e8 c4 2f 00 00       	call   80104bc2 <acquire>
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
80101c18:	e8 13 30 00 00       	call   80104c30 <release>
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
80101d3e:	e8 f8 19 00 00       	call   8010373b <log_write>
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
80101d5c:	68 4a a5 10 80       	push   $0x8010a54a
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
80101ffa:	e8 f8 2e 00 00       	call   80104ef7 <memmove>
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
8010214a:	e8 a8 2d 00 00       	call   80104ef7 <memmove>
8010214f:	83 c4 10             	add    $0x10,%esp
    log_write(bp);
80102152:	83 ec 0c             	sub    $0xc,%esp
80102155:	ff 75 f0             	push   -0x10(%ebp)
80102158:	e8 de 15 00 00       	call   8010373b <log_write>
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
801021ca:	e8 be 2d 00 00       	call   80104f8d <strncmp>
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
801021ea:	68 5d a5 10 80       	push   $0x8010a55d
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
80102219:	68 6f a5 10 80       	push   $0x8010a56f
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
801022ee:	68 7e a5 10 80       	push   $0x8010a57e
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
80102329:	e8 b5 2c 00 00       	call   80104fe3 <strncpy>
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
80102355:	68 8b a5 10 80       	push   $0x8010a58b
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
801023c7:	e8 2b 2b 00 00       	call   80104ef7 <memmove>
801023cc:	83 c4 10             	add    $0x10,%esp
801023cf:	eb 26                	jmp    801023f7 <skipelem+0x91>
  else {
    memmove(name, s, len);
801023d1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801023d4:	83 ec 04             	sub    $0x4,%esp
801023d7:	50                   	push   %eax
801023d8:	ff 75 f4             	push   -0xc(%ebp)
801023db:	ff 75 0c             	push   0xc(%ebp)
801023de:	e8 14 2b 00 00       	call   80104ef7 <memmove>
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
8010242d:	e8 c2 1a 00 00       	call   80103ef4 <myproc>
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
80102632:	68 93 a5 10 80       	push   $0x8010a593
80102637:	68 c0 70 11 80       	push   $0x801170c0
8010263c:	e8 5f 25 00 00       	call   80104ba0 <initlock>
80102641:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_IDE, ncpu - 1);
80102644:	a1 80 9d 11 80       	mov    0x80119d80,%eax
80102649:	83 e8 01             	sub    $0x1,%eax
8010264c:	83 ec 08             	sub    $0x8,%esp
8010264f:	50                   	push   %eax
80102650:	6a 0e                	push   $0xe
80102652:	e8 a3 04 00 00       	call   80102afa <ioapicenable>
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
801026d9:	68 97 a5 10 80       	push   $0x8010a597
801026de:	e8 c6 de ff ff       	call   801005a9 <panic>
  if(b->blockno >= FSSIZE)
801026e3:	8b 45 08             	mov    0x8(%ebp),%eax
801026e6:	8b 40 08             	mov    0x8(%eax),%eax
801026e9:	3d e7 03 00 00       	cmp    $0x3e7,%eax
801026ee:	76 0d                	jbe    801026fd <idestart+0x33>
    panic("incorrect blockno");
801026f0:	83 ec 0c             	sub    $0xc,%esp
801026f3:	68 a0 a5 10 80       	push   $0x8010a5a0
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
80102746:	68 97 a5 10 80       	push   $0x8010a597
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
8010286a:	e8 53 23 00 00       	call   80104bc2 <acquire>
8010286f:	83 c4 10             	add    $0x10,%esp

  if((b = idequeue) == 0){
80102872:	a1 f4 70 11 80       	mov    0x801170f4,%eax
80102877:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010287a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010287e:	75 15                	jne    80102895 <ideintr+0x39>
    release(&idelock);
80102880:	83 ec 0c             	sub    $0xc,%esp
80102883:	68 c0 70 11 80       	push   $0x801170c0
80102888:	e8 a3 23 00 00       	call   80104c30 <release>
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
801028fd:	e8 82 1f 00 00       	call   80104884 <wakeup>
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
80102927:	e8 04 23 00 00       	call   80104c30 <release>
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
  //cprintf("b->dev: %x havedisk1: %x\n",b->dev,havedisk1);
#endif
  if(!holdingsleep(&b->lock))
80102937:	8b 45 08             	mov    0x8(%ebp),%eax
8010293a:	83 c0 0c             	add    $0xc,%eax
8010293d:	83 ec 0c             	sub    $0xc,%esp
80102940:	50                   	push   %eax
80102941:	e8 eb 21 00 00       	call   80104b31 <holdingsleep>
80102946:	83 c4 10             	add    $0x10,%esp
80102949:	85 c0                	test   %eax,%eax
8010294b:	75 0d                	jne    8010295a <iderw+0x29>
    panic("iderw: buf not locked");
8010294d:	83 ec 0c             	sub    $0xc,%esp
80102950:	68 b2 a5 10 80       	push   $0x8010a5b2
80102955:	e8 4f dc ff ff       	call   801005a9 <panic>
  if((b->flags & (B_VALID|B_DIRTY)) == B_VALID)
8010295a:	8b 45 08             	mov    0x8(%ebp),%eax
8010295d:	8b 00                	mov    (%eax),%eax
8010295f:	83 e0 06             	and    $0x6,%eax
80102962:	83 f8 02             	cmp    $0x2,%eax
80102965:	75 0d                	jne    80102974 <iderw+0x43>
    panic("iderw: nothing to do");
80102967:	83 ec 0c             	sub    $0xc,%esp
8010296a:	68 c8 a5 10 80       	push   $0x8010a5c8
8010296f:	e8 35 dc ff ff       	call   801005a9 <panic>
  if(b->dev != 0 && !havedisk1)
80102974:	8b 45 08             	mov    0x8(%ebp),%eax
80102977:	8b 40 04             	mov    0x4(%eax),%eax
8010297a:	85 c0                	test   %eax,%eax
8010297c:	74 16                	je     80102994 <iderw+0x63>
8010297e:	a1 f8 70 11 80       	mov    0x801170f8,%eax
80102983:	85 c0                	test   %eax,%eax
80102985:	75 0d                	jne    80102994 <iderw+0x63>
    panic("iderw: ide disk 1 not present");
80102987:	83 ec 0c             	sub    $0xc,%esp
8010298a:	68 dd a5 10 80       	push   $0x8010a5dd
8010298f:	e8 15 dc ff ff       	call   801005a9 <panic>

  acquire(&idelock);  //DOC:acquire-lock
80102994:	83 ec 0c             	sub    $0xc,%esp
80102997:	68 c0 70 11 80       	push   $0x801170c0
8010299c:	e8 21 22 00 00       	call   80104bc2 <acquire>
801029a1:	83 c4 10             	add    $0x10,%esp

  // Append b to idequeue.
  b->qnext = 0;
801029a4:	8b 45 08             	mov    0x8(%ebp),%eax
801029a7:	c7 40 58 00 00 00 00 	movl   $0x0,0x58(%eax)
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
801029ae:	c7 45 f4 f4 70 11 80 	movl   $0x801170f4,-0xc(%ebp)
801029b5:	eb 0b                	jmp    801029c2 <iderw+0x91>
801029b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029ba:	8b 00                	mov    (%eax),%eax
801029bc:	83 c0 58             	add    $0x58,%eax
801029bf:	89 45 f4             	mov    %eax,-0xc(%ebp)
801029c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029c5:	8b 00                	mov    (%eax),%eax
801029c7:	85 c0                	test   %eax,%eax
801029c9:	75 ec                	jne    801029b7 <iderw+0x86>
    ;
  *pp = b;
801029cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029ce:	8b 55 08             	mov    0x8(%ebp),%edx
801029d1:	89 10                	mov    %edx,(%eax)

  // Start disk if necessary.
  if(idequeue == b)
801029d3:	a1 f4 70 11 80       	mov    0x801170f4,%eax
801029d8:	39 45 08             	cmp    %eax,0x8(%ebp)
801029db:	75 23                	jne    80102a00 <iderw+0xcf>
    idestart(b);
801029dd:	83 ec 0c             	sub    $0xc,%esp
801029e0:	ff 75 08             	push   0x8(%ebp)
801029e3:	e8 e2 fc ff ff       	call   801026ca <idestart>
801029e8:	83 c4 10             	add    $0x10,%esp

  // Wait for request to finish.
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
801029eb:	eb 13                	jmp    80102a00 <iderw+0xcf>
    sleep(b, &idelock);
801029ed:	83 ec 08             	sub    $0x8,%esp
801029f0:	68 c0 70 11 80       	push   $0x801170c0
801029f5:	ff 75 08             	push   0x8(%ebp)
801029f8:	e8 a0 1d 00 00       	call   8010479d <sleep>
801029fd:	83 c4 10             	add    $0x10,%esp
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
80102a00:	8b 45 08             	mov    0x8(%ebp),%eax
80102a03:	8b 00                	mov    (%eax),%eax
80102a05:	83 e0 06             	and    $0x6,%eax
80102a08:	83 f8 02             	cmp    $0x2,%eax
80102a0b:	75 e0                	jne    801029ed <iderw+0xbc>
  }


  release(&idelock);
80102a0d:	83 ec 0c             	sub    $0xc,%esp
80102a10:	68 c0 70 11 80       	push   $0x801170c0
80102a15:	e8 16 22 00 00       	call   80104c30 <release>
80102a1a:	83 c4 10             	add    $0x10,%esp
}
80102a1d:	90                   	nop
80102a1e:	c9                   	leave
80102a1f:	c3                   	ret

80102a20 <ioapicread>:
  uint data;
};

static uint
ioapicread(int reg)
{
80102a20:	55                   	push   %ebp
80102a21:	89 e5                	mov    %esp,%ebp
  ioapic->reg = reg;
80102a23:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a28:	8b 55 08             	mov    0x8(%ebp),%edx
80102a2b:	89 10                	mov    %edx,(%eax)
  return ioapic->data;
80102a2d:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a32:	8b 40 10             	mov    0x10(%eax),%eax
}
80102a35:	5d                   	pop    %ebp
80102a36:	c3                   	ret

80102a37 <ioapicwrite>:

static void
ioapicwrite(int reg, uint data)
{
80102a37:	55                   	push   %ebp
80102a38:	89 e5                	mov    %esp,%ebp
  ioapic->reg = reg;
80102a3a:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a3f:	8b 55 08             	mov    0x8(%ebp),%edx
80102a42:	89 10                	mov    %edx,(%eax)
  ioapic->data = data;
80102a44:	a1 fc 70 11 80       	mov    0x801170fc,%eax
80102a49:	8b 55 0c             	mov    0xc(%ebp),%edx
80102a4c:	89 50 10             	mov    %edx,0x10(%eax)
}
80102a4f:	90                   	nop
80102a50:	5d                   	pop    %ebp
80102a51:	c3                   	ret

80102a52 <ioapicinit>:

void
ioapicinit(void)
{
80102a52:	55                   	push   %ebp
80102a53:	89 e5                	mov    %esp,%ebp
80102a55:	83 ec 18             	sub    $0x18,%esp
  int i, id, maxintr;

  ioapic = (volatile struct ioapic*)IOAPIC;
80102a58:	c7 05 fc 70 11 80 00 	movl   $0xfec00000,0x801170fc
80102a5f:	00 c0 fe 
  maxintr = (ioapicread(REG_VER) >> 16) & 0xFF;
80102a62:	6a 01                	push   $0x1
80102a64:	e8 b7 ff ff ff       	call   80102a20 <ioapicread>
80102a69:	83 c4 04             	add    $0x4,%esp
80102a6c:	c1 e8 10             	shr    $0x10,%eax
80102a6f:	25 ff 00 00 00       	and    $0xff,%eax
80102a74:	89 45 f0             	mov    %eax,-0x10(%ebp)
  id = ioapicread(REG_ID) >> 24;
80102a77:	6a 00                	push   $0x0
80102a79:	e8 a2 ff ff ff       	call   80102a20 <ioapicread>
80102a7e:	83 c4 04             	add    $0x4,%esp
80102a81:	c1 e8 18             	shr    $0x18,%eax
80102a84:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if(id != ioapicid)
80102a87:	0f b6 05 84 9d 11 80 	movzbl 0x80119d84,%eax
80102a8e:	0f b6 c0             	movzbl %al,%eax
80102a91:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80102a94:	74 10                	je     80102aa6 <ioapicinit+0x54>
    cprintf("ioapicinit: id isn't equal to ioapicid; not a MP\n");
80102a96:	83 ec 0c             	sub    $0xc,%esp
80102a99:	68 fc a5 10 80       	push   $0x8010a5fc
80102a9e:	e8 51 d9 ff ff       	call   801003f4 <cprintf>
80102aa3:	83 c4 10             	add    $0x10,%esp

  // Mark all interrupts edge-triggered, active high, disabled,
  // and not routed to any CPUs.
  for(i = 0; i <= maxintr; i++){
80102aa6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80102aad:	eb 3f                	jmp    80102aee <ioapicinit+0x9c>
    ioapicwrite(REG_TABLE+2*i, INT_DISABLED | (T_IRQ0 + i));
80102aaf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102ab2:	83 c0 20             	add    $0x20,%eax
80102ab5:	0d 00 00 01 00       	or     $0x10000,%eax
80102aba:	89 c2                	mov    %eax,%edx
80102abc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102abf:	83 c0 08             	add    $0x8,%eax
80102ac2:	01 c0                	add    %eax,%eax
80102ac4:	83 ec 08             	sub    $0x8,%esp
80102ac7:	52                   	push   %edx
80102ac8:	50                   	push   %eax
80102ac9:	e8 69 ff ff ff       	call   80102a37 <ioapicwrite>
80102ace:	83 c4 10             	add    $0x10,%esp
    ioapicwrite(REG_TABLE+2*i+1, 0);
80102ad1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102ad4:	83 c0 08             	add    $0x8,%eax
80102ad7:	01 c0                	add    %eax,%eax
80102ad9:	83 c0 01             	add    $0x1,%eax
80102adc:	83 ec 08             	sub    $0x8,%esp
80102adf:	6a 00                	push   $0x0
80102ae1:	50                   	push   %eax
80102ae2:	e8 50 ff ff ff       	call   80102a37 <ioapicwrite>
80102ae7:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i <= maxintr; i++){
80102aea:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80102aee:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102af1:	3b 45 f0             	cmp    -0x10(%ebp),%eax
80102af4:	7e b9                	jle    80102aaf <ioapicinit+0x5d>
  }
}
80102af6:	90                   	nop
80102af7:	90                   	nop
80102af8:	c9                   	leave
80102af9:	c3                   	ret

80102afa <ioapicenable>:

void
ioapicenable(int irq, int cpunum)
{
80102afa:	55                   	push   %ebp
80102afb:	89 e5                	mov    %esp,%ebp
  // Mark interrupt edge-triggered, active high,
  // enabled, and routed to the given cpunum,
  // which happens to be that cpu's APIC ID.
  ioapicwrite(REG_TABLE+2*irq, T_IRQ0 + irq);
80102afd:	8b 45 08             	mov    0x8(%ebp),%eax
80102b00:	83 c0 20             	add    $0x20,%eax
80102b03:	89 c2                	mov    %eax,%edx
80102b05:	8b 45 08             	mov    0x8(%ebp),%eax
80102b08:	83 c0 08             	add    $0x8,%eax
80102b0b:	01 c0                	add    %eax,%eax
80102b0d:	52                   	push   %edx
80102b0e:	50                   	push   %eax
80102b0f:	e8 23 ff ff ff       	call   80102a37 <ioapicwrite>
80102b14:	83 c4 08             	add    $0x8,%esp
  ioapicwrite(REG_TABLE+2*irq+1, cpunum << 24);
80102b17:	8b 45 0c             	mov    0xc(%ebp),%eax
80102b1a:	c1 e0 18             	shl    $0x18,%eax
80102b1d:	89 c2                	mov    %eax,%edx
80102b1f:	8b 45 08             	mov    0x8(%ebp),%eax
80102b22:	83 c0 08             	add    $0x8,%eax
80102b25:	01 c0                	add    %eax,%eax
80102b27:	83 c0 01             	add    $0x1,%eax
80102b2a:	52                   	push   %edx
80102b2b:	50                   	push   %eax
80102b2c:	e8 06 ff ff ff       	call   80102a37 <ioapicwrite>
80102b31:	83 c4 08             	add    $0x8,%esp
}
80102b34:	90                   	nop
80102b35:	c9                   	leave
80102b36:	c3                   	ret

80102b37 <kinit1>:
// the pages mapped by entrypgdir on free list.
// 2. main() calls kinit2() with the rest of the physical pages
// after installing a full page table that maps them on all cores.
void
kinit1(void *vstart, void *vend)
{
80102b37:	55                   	push   %ebp
80102b38:	89 e5                	mov    %esp,%ebp
80102b3a:	83 ec 08             	sub    $0x8,%esp
  initlock(&kmem.lock, "kmem");
80102b3d:	83 ec 08             	sub    $0x8,%esp
80102b40:	68 2e a6 10 80       	push   $0x8010a62e
80102b45:	68 00 71 11 80       	push   $0x80117100
80102b4a:	e8 51 20 00 00       	call   80104ba0 <initlock>
80102b4f:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 0;
80102b52:	c7 05 34 71 11 80 00 	movl   $0x0,0x80117134
80102b59:	00 00 00 
  freerange(vstart, vend);
80102b5c:	83 ec 08             	sub    $0x8,%esp
80102b5f:	ff 75 0c             	push   0xc(%ebp)
80102b62:	ff 75 08             	push   0x8(%ebp)
80102b65:	e8 2a 00 00 00       	call   80102b94 <freerange>
80102b6a:	83 c4 10             	add    $0x10,%esp
}
80102b6d:	90                   	nop
80102b6e:	c9                   	leave
80102b6f:	c3                   	ret

80102b70 <kinit2>:

void
kinit2(void *vstart, void *vend)
{
80102b70:	55                   	push   %ebp
80102b71:	89 e5                	mov    %esp,%ebp
80102b73:	83 ec 08             	sub    $0x8,%esp
  freerange(vstart, vend);
80102b76:	83 ec 08             	sub    $0x8,%esp
80102b79:	ff 75 0c             	push   0xc(%ebp)
80102b7c:	ff 75 08             	push   0x8(%ebp)
80102b7f:	e8 10 00 00 00       	call   80102b94 <freerange>
80102b84:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 1;
80102b87:	c7 05 34 71 11 80 01 	movl   $0x1,0x80117134
80102b8e:	00 00 00 
}
80102b91:	90                   	nop
80102b92:	c9                   	leave
80102b93:	c3                   	ret

80102b94 <freerange>:

void
freerange(void *vstart, void *vend)
{
80102b94:	55                   	push   %ebp
80102b95:	89 e5                	mov    %esp,%ebp
80102b97:	83 ec 18             	sub    $0x18,%esp
  char *p;
  p = (char*)PGROUNDUP((uint)vstart);
80102b9a:	8b 45 08             	mov    0x8(%ebp),%eax
80102b9d:	05 ff 0f 00 00       	add    $0xfff,%eax
80102ba2:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80102ba7:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80102baa:	eb 15                	jmp    80102bc1 <freerange+0x2d>
    kfree(p);
80102bac:	83 ec 0c             	sub    $0xc,%esp
80102baf:	ff 75 f4             	push   -0xc(%ebp)
80102bb2:	e8 1b 00 00 00       	call   80102bd2 <kfree>
80102bb7:	83 c4 10             	add    $0x10,%esp
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80102bba:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80102bc1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102bc4:	05 00 10 00 00       	add    $0x1000,%eax
80102bc9:	39 45 0c             	cmp    %eax,0xc(%ebp)
80102bcc:	73 de                	jae    80102bac <freerange+0x18>
}
80102bce:	90                   	nop
80102bcf:	90                   	nop
80102bd0:	c9                   	leave
80102bd1:	c3                   	ret

80102bd2 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(char *v)
{
80102bd2:	55                   	push   %ebp
80102bd3:	89 e5                	mov    %esp,%ebp
80102bd5:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if((uint)v % PGSIZE || v < end || V2P(v) >= PHYSTOP)
80102bd8:	8b 45 08             	mov    0x8(%ebp),%eax
80102bdb:	25 ff 0f 00 00       	and    $0xfff,%eax
80102be0:	85 c0                	test   %eax,%eax
80102be2:	75 18                	jne    80102bfc <kfree+0x2a>
80102be4:	81 7d 08 00 c0 11 80 	cmpl   $0x8011c000,0x8(%ebp)
80102beb:	72 0f                	jb     80102bfc <kfree+0x2a>
80102bed:	8b 45 08             	mov    0x8(%ebp),%eax
80102bf0:	05 00 00 00 80       	add    $0x80000000,%eax
80102bf5:	3d ff ff ff 1f       	cmp    $0x1fffffff,%eax
80102bfa:	76 0d                	jbe    80102c09 <kfree+0x37>
    panic("kfree");
80102bfc:	83 ec 0c             	sub    $0xc,%esp
80102bff:	68 33 a6 10 80       	push   $0x8010a633
80102c04:	e8 a0 d9 ff ff       	call   801005a9 <panic>

  // Fill with junk to catch dangling refs.
  memset(v, 1, PGSIZE);
80102c09:	83 ec 04             	sub    $0x4,%esp
80102c0c:	68 00 10 00 00       	push   $0x1000
80102c11:	6a 01                	push   $0x1
80102c13:	ff 75 08             	push   0x8(%ebp)
80102c16:	e8 1d 22 00 00       	call   80104e38 <memset>
80102c1b:	83 c4 10             	add    $0x10,%esp

  if(kmem.use_lock)
80102c1e:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c23:	85 c0                	test   %eax,%eax
80102c25:	74 10                	je     80102c37 <kfree+0x65>
    acquire(&kmem.lock);
80102c27:	83 ec 0c             	sub    $0xc,%esp
80102c2a:	68 00 71 11 80       	push   $0x80117100
80102c2f:	e8 8e 1f 00 00       	call   80104bc2 <acquire>
80102c34:	83 c4 10             	add    $0x10,%esp
  r = (struct run*)v;
80102c37:	8b 45 08             	mov    0x8(%ebp),%eax
80102c3a:	89 45 f4             	mov    %eax,-0xc(%ebp)
  r->next = kmem.freelist;
80102c3d:	8b 15 38 71 11 80    	mov    0x80117138,%edx
80102c43:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102c46:	89 10                	mov    %edx,(%eax)
  kmem.freelist = r;
80102c48:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102c4b:	a3 38 71 11 80       	mov    %eax,0x80117138
  if(kmem.use_lock)
80102c50:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c55:	85 c0                	test   %eax,%eax
80102c57:	74 10                	je     80102c69 <kfree+0x97>
    release(&kmem.lock);
80102c59:	83 ec 0c             	sub    $0xc,%esp
80102c5c:	68 00 71 11 80       	push   $0x80117100
80102c61:	e8 ca 1f 00 00       	call   80104c30 <release>
80102c66:	83 c4 10             	add    $0x10,%esp
}
80102c69:	90                   	nop
80102c6a:	c9                   	leave
80102c6b:	c3                   	ret

80102c6c <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
char*
kalloc(void)
{
80102c6c:	55                   	push   %ebp
80102c6d:	89 e5                	mov    %esp,%ebp
80102c6f:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if(kmem.use_lock)
80102c72:	a1 34 71 11 80       	mov    0x80117134,%eax
80102c77:	85 c0                	test   %eax,%eax
80102c79:	74 10                	je     80102c8b <kalloc+0x1f>
    acquire(&kmem.lock);
80102c7b:	83 ec 0c             	sub    $0xc,%esp
80102c7e:	68 00 71 11 80       	push   $0x80117100
80102c83:	e8 3a 1f 00 00       	call   80104bc2 <acquire>
80102c88:	83 c4 10             	add    $0x10,%esp
  r = kmem.freelist;
80102c8b:	a1 38 71 11 80       	mov    0x80117138,%eax
80102c90:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(r)
80102c93:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80102c97:	74 0a                	je     80102ca3 <kalloc+0x37>
    kmem.freelist = r->next;
80102c99:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102c9c:	8b 00                	mov    (%eax),%eax
80102c9e:	a3 38 71 11 80       	mov    %eax,0x80117138
  if(kmem.use_lock)
80102ca3:	a1 34 71 11 80       	mov    0x80117134,%eax
80102ca8:	85 c0                	test   %eax,%eax
80102caa:	74 10                	je     80102cbc <kalloc+0x50>
    release(&kmem.lock);
80102cac:	83 ec 0c             	sub    $0xc,%esp
80102caf:	68 00 71 11 80       	push   $0x80117100
80102cb4:	e8 77 1f 00 00       	call   80104c30 <release>
80102cb9:	83 c4 10             	add    $0x10,%esp
  return (char*)r;
80102cbc:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80102cbf:	c9                   	leave
80102cc0:	c3                   	ret

80102cc1 <inb>:
{
80102cc1:	55                   	push   %ebp
80102cc2:	89 e5                	mov    %esp,%ebp
80102cc4:	83 ec 14             	sub    $0x14,%esp
80102cc7:	8b 45 08             	mov    0x8(%ebp),%eax
80102cca:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102cce:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102cd2:	89 c2                	mov    %eax,%edx
80102cd4:	ec                   	in     (%dx),%al
80102cd5:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102cd8:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102cdc:	c9                   	leave
80102cdd:	c3                   	ret

80102cde <kbdgetc>:
#include "defs.h"
#include "kbd.h"

int
kbdgetc(void)
{
80102cde:	55                   	push   %ebp
80102cdf:	89 e5                	mov    %esp,%ebp
80102ce1:	83 ec 10             	sub    $0x10,%esp
  static uchar *charcode[4] = {
    normalmap, shiftmap, ctlmap, ctlmap
  };
  uint st, data, c;

  st = inb(KBSTATP);
80102ce4:	6a 64                	push   $0x64
80102ce6:	e8 d6 ff ff ff       	call   80102cc1 <inb>
80102ceb:	83 c4 04             	add    $0x4,%esp
80102cee:	0f b6 c0             	movzbl %al,%eax
80102cf1:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((st & KBS_DIB) == 0)
80102cf4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102cf7:	83 e0 01             	and    $0x1,%eax
80102cfa:	85 c0                	test   %eax,%eax
80102cfc:	75 0a                	jne    80102d08 <kbdgetc+0x2a>
    return -1;
80102cfe:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102d03:	e9 23 01 00 00       	jmp    80102e2b <kbdgetc+0x14d>
  data = inb(KBDATAP);
80102d08:	6a 60                	push   $0x60
80102d0a:	e8 b2 ff ff ff       	call   80102cc1 <inb>
80102d0f:	83 c4 04             	add    $0x4,%esp
80102d12:	0f b6 c0             	movzbl %al,%eax
80102d15:	89 45 fc             	mov    %eax,-0x4(%ebp)

  if(data == 0xE0){
80102d18:	81 7d fc e0 00 00 00 	cmpl   $0xe0,-0x4(%ebp)
80102d1f:	75 17                	jne    80102d38 <kbdgetc+0x5a>
    shift |= E0ESC;
80102d21:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d26:	83 c8 40             	or     $0x40,%eax
80102d29:	a3 3c 71 11 80       	mov    %eax,0x8011713c
    return 0;
80102d2e:	b8 00 00 00 00       	mov    $0x0,%eax
80102d33:	e9 f3 00 00 00       	jmp    80102e2b <kbdgetc+0x14d>
  } else if(data & 0x80){
80102d38:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d3b:	25 80 00 00 00       	and    $0x80,%eax
80102d40:	85 c0                	test   %eax,%eax
80102d42:	74 45                	je     80102d89 <kbdgetc+0xab>
    // Key released
    data = (shift & E0ESC ? data : data & 0x7F);
80102d44:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d49:	83 e0 40             	and    $0x40,%eax
80102d4c:	85 c0                	test   %eax,%eax
80102d4e:	75 08                	jne    80102d58 <kbdgetc+0x7a>
80102d50:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d53:	83 e0 7f             	and    $0x7f,%eax
80102d56:	eb 03                	jmp    80102d5b <kbdgetc+0x7d>
80102d58:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d5b:	89 45 fc             	mov    %eax,-0x4(%ebp)
    shift &= ~(shiftcode[data] | E0ESC);
80102d5e:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102d61:	05 20 d0 10 80       	add    $0x8010d020,%eax
80102d66:	0f b6 00             	movzbl (%eax),%eax
80102d69:	83 c8 40             	or     $0x40,%eax
80102d6c:	0f b6 c0             	movzbl %al,%eax
80102d6f:	f7 d0                	not    %eax
80102d71:	89 c2                	mov    %eax,%edx
80102d73:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d78:	21 d0                	and    %edx,%eax
80102d7a:	a3 3c 71 11 80       	mov    %eax,0x8011713c
    return 0;
80102d7f:	b8 00 00 00 00       	mov    $0x0,%eax
80102d84:	e9 a2 00 00 00       	jmp    80102e2b <kbdgetc+0x14d>
  } else if(shift & E0ESC){
80102d89:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102d8e:	83 e0 40             	and    $0x40,%eax
80102d91:	85 c0                	test   %eax,%eax
80102d93:	74 14                	je     80102da9 <kbdgetc+0xcb>
    // Last character was an E0 escape; or with 0x80
    data |= 0x80;
80102d95:	81 4d fc 80 00 00 00 	orl    $0x80,-0x4(%ebp)
    shift &= ~E0ESC;
80102d9c:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102da1:	83 e0 bf             	and    $0xffffffbf,%eax
80102da4:	a3 3c 71 11 80       	mov    %eax,0x8011713c
  }

  shift |= shiftcode[data];
80102da9:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102dac:	05 20 d0 10 80       	add    $0x8010d020,%eax
80102db1:	0f b6 00             	movzbl (%eax),%eax
80102db4:	0f b6 d0             	movzbl %al,%edx
80102db7:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102dbc:	09 d0                	or     %edx,%eax
80102dbe:	a3 3c 71 11 80       	mov    %eax,0x8011713c
  shift ^= togglecode[data];
80102dc3:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102dc6:	05 20 d1 10 80       	add    $0x8010d120,%eax
80102dcb:	0f b6 00             	movzbl (%eax),%eax
80102dce:	0f b6 d0             	movzbl %al,%edx
80102dd1:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102dd6:	31 d0                	xor    %edx,%eax
80102dd8:	a3 3c 71 11 80       	mov    %eax,0x8011713c
  c = charcode[shift & (CTL | SHIFT)][data];
80102ddd:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102de2:	83 e0 03             	and    $0x3,%eax
80102de5:	8b 14 85 20 d5 10 80 	mov    -0x7fef2ae0(,%eax,4),%edx
80102dec:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102def:	01 d0                	add    %edx,%eax
80102df1:	0f b6 00             	movzbl (%eax),%eax
80102df4:	0f b6 c0             	movzbl %al,%eax
80102df7:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(shift & CAPSLOCK){
80102dfa:	a1 3c 71 11 80       	mov    0x8011713c,%eax
80102dff:	83 e0 08             	and    $0x8,%eax
80102e02:	85 c0                	test   %eax,%eax
80102e04:	74 22                	je     80102e28 <kbdgetc+0x14a>
    if('a' <= c && c <= 'z')
80102e06:	83 7d f8 60          	cmpl   $0x60,-0x8(%ebp)
80102e0a:	76 0c                	jbe    80102e18 <kbdgetc+0x13a>
80102e0c:	83 7d f8 7a          	cmpl   $0x7a,-0x8(%ebp)
80102e10:	77 06                	ja     80102e18 <kbdgetc+0x13a>
      c += 'A' - 'a';
80102e12:	83 6d f8 20          	subl   $0x20,-0x8(%ebp)
80102e16:	eb 10                	jmp    80102e28 <kbdgetc+0x14a>
    else if('A' <= c && c <= 'Z')
80102e18:	83 7d f8 40          	cmpl   $0x40,-0x8(%ebp)
80102e1c:	76 0a                	jbe    80102e28 <kbdgetc+0x14a>
80102e1e:	83 7d f8 5a          	cmpl   $0x5a,-0x8(%ebp)
80102e22:	77 04                	ja     80102e28 <kbdgetc+0x14a>
      c += 'a' - 'A';
80102e24:	83 45 f8 20          	addl   $0x20,-0x8(%ebp)
  }
  return c;
80102e28:	8b 45 f8             	mov    -0x8(%ebp),%eax
}
80102e2b:	c9                   	leave
80102e2c:	c3                   	ret

80102e2d <kbdintr>:

void
kbdintr(void)
{
80102e2d:	55                   	push   %ebp
80102e2e:	89 e5                	mov    %esp,%ebp
80102e30:	83 ec 08             	sub    $0x8,%esp
  consoleintr(kbdgetc);
80102e33:	83 ec 0c             	sub    $0xc,%esp
80102e36:	68 de 2c 10 80       	push   $0x80102cde
80102e3b:	e8 96 d9 ff ff       	call   801007d6 <consoleintr>
80102e40:	83 c4 10             	add    $0x10,%esp
}
80102e43:	90                   	nop
80102e44:	c9                   	leave
80102e45:	c3                   	ret

80102e46 <inb>:
{
80102e46:	55                   	push   %ebp
80102e47:	89 e5                	mov    %esp,%ebp
80102e49:	83 ec 14             	sub    $0x14,%esp
80102e4c:	8b 45 08             	mov    0x8(%ebp),%eax
80102e4f:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102e53:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102e57:	89 c2                	mov    %eax,%edx
80102e59:	ec                   	in     (%dx),%al
80102e5a:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102e5d:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102e61:	c9                   	leave
80102e62:	c3                   	ret

80102e63 <outb>:
{
80102e63:	55                   	push   %ebp
80102e64:	89 e5                	mov    %esp,%ebp
80102e66:	83 ec 08             	sub    $0x8,%esp
80102e69:	8b 55 08             	mov    0x8(%ebp),%edx
80102e6c:	8b 45 0c             	mov    0xc(%ebp),%eax
80102e6f:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
80102e73:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80102e76:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80102e7a:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80102e7e:	ee                   	out    %al,(%dx)
}
80102e7f:	90                   	nop
80102e80:	c9                   	leave
80102e81:	c3                   	ret

80102e82 <lapicw>:
volatile uint *lapic;  // Initialized in mp.c

//PAGEBREAK!
static void
lapicw(int index, int value)
{
80102e82:	55                   	push   %ebp
80102e83:	89 e5                	mov    %esp,%ebp
  lapic[index] = value;
80102e85:	a1 40 71 11 80       	mov    0x80117140,%eax
80102e8a:	8b 55 08             	mov    0x8(%ebp),%edx
80102e8d:	c1 e2 02             	shl    $0x2,%edx
80102e90:	01 c2                	add    %eax,%edx
80102e92:	8b 45 0c             	mov    0xc(%ebp),%eax
80102e95:	89 02                	mov    %eax,(%edx)
  lapic[ID];  // wait for write to finish, by reading
80102e97:	a1 40 71 11 80       	mov    0x80117140,%eax
80102e9c:	83 c0 20             	add    $0x20,%eax
80102e9f:	8b 00                	mov    (%eax),%eax
}
80102ea1:	90                   	nop
80102ea2:	5d                   	pop    %ebp
80102ea3:	c3                   	ret

80102ea4 <lapicinit>:

void
lapicinit(void)
{
80102ea4:	55                   	push   %ebp
80102ea5:	89 e5                	mov    %esp,%ebp
  if(!lapic)
80102ea7:	a1 40 71 11 80       	mov    0x80117140,%eax
80102eac:	85 c0                	test   %eax,%eax
80102eae:	0f 84 09 01 00 00    	je     80102fbd <lapicinit+0x119>
    return;

  // Enable local APIC; set spurious interrupt vector.
  lapicw(SVR, ENABLE | (T_IRQ0 + IRQ_SPURIOUS));
80102eb4:	68 3f 01 00 00       	push   $0x13f
80102eb9:	6a 3c                	push   $0x3c
80102ebb:	e8 c2 ff ff ff       	call   80102e82 <lapicw>
80102ec0:	83 c4 08             	add    $0x8,%esp

  // The timer repeatedly counts down at bus frequency
  // from lapic[TICR] and then issues an interrupt.
  // If xv6 cared more about precise timekeeping,
  // TICR would be calibrated using an external time source.
  lapicw(TDCR, X1);
80102ec3:	6a 0b                	push   $0xb
80102ec5:	68 f8 00 00 00       	push   $0xf8
80102eca:	e8 b3 ff ff ff       	call   80102e82 <lapicw>
80102ecf:	83 c4 08             	add    $0x8,%esp
  lapicw(TIMER, PERIODIC | (T_IRQ0 + IRQ_TIMER));
80102ed2:	68 20 00 02 00       	push   $0x20020
80102ed7:	68 c8 00 00 00       	push   $0xc8
80102edc:	e8 a1 ff ff ff       	call   80102e82 <lapicw>
80102ee1:	83 c4 08             	add    $0x8,%esp
  lapicw(TICR, 10000000);
80102ee4:	68 80 96 98 00       	push   $0x989680
80102ee9:	68 e0 00 00 00       	push   $0xe0
80102eee:	e8 8f ff ff ff       	call   80102e82 <lapicw>
80102ef3:	83 c4 08             	add    $0x8,%esp

  // Disable logical interrupt lines.
  lapicw(LINT0, MASKED);
80102ef6:	68 00 00 01 00       	push   $0x10000
80102efb:	68 d4 00 00 00       	push   $0xd4
80102f00:	e8 7d ff ff ff       	call   80102e82 <lapicw>
80102f05:	83 c4 08             	add    $0x8,%esp
  lapicw(LINT1, MASKED);
80102f08:	68 00 00 01 00       	push   $0x10000
80102f0d:	68 d8 00 00 00       	push   $0xd8
80102f12:	e8 6b ff ff ff       	call   80102e82 <lapicw>
80102f17:	83 c4 08             	add    $0x8,%esp

  // Disable performance counter overflow interrupts
  // on machines that provide that interrupt entry.
  if(((lapic[VER]>>16) & 0xFF) >= 4)
80102f1a:	a1 40 71 11 80       	mov    0x80117140,%eax
80102f1f:	83 c0 30             	add    $0x30,%eax
80102f22:	8b 00                	mov    (%eax),%eax
80102f24:	25 00 00 fc 00       	and    $0xfc0000,%eax
80102f29:	85 c0                	test   %eax,%eax
80102f2b:	74 12                	je     80102f3f <lapicinit+0x9b>
    lapicw(PCINT, MASKED);
80102f2d:	68 00 00 01 00       	push   $0x10000
80102f32:	68 d0 00 00 00       	push   $0xd0
80102f37:	e8 46 ff ff ff       	call   80102e82 <lapicw>
80102f3c:	83 c4 08             	add    $0x8,%esp

  // Map error interrupt to IRQ_ERROR.
  lapicw(ERROR, T_IRQ0 + IRQ_ERROR);
80102f3f:	6a 33                	push   $0x33
80102f41:	68 dc 00 00 00       	push   $0xdc
80102f46:	e8 37 ff ff ff       	call   80102e82 <lapicw>
80102f4b:	83 c4 08             	add    $0x8,%esp

  // Clear error status register (requires back-to-back writes).
  lapicw(ESR, 0);
80102f4e:	6a 00                	push   $0x0
80102f50:	68 a0 00 00 00       	push   $0xa0
80102f55:	e8 28 ff ff ff       	call   80102e82 <lapicw>
80102f5a:	83 c4 08             	add    $0x8,%esp
  lapicw(ESR, 0);
80102f5d:	6a 00                	push   $0x0
80102f5f:	68 a0 00 00 00       	push   $0xa0
80102f64:	e8 19 ff ff ff       	call   80102e82 <lapicw>
80102f69:	83 c4 08             	add    $0x8,%esp

  // Ack any outstanding interrupts.
  lapicw(EOI, 0);
80102f6c:	6a 00                	push   $0x0
80102f6e:	6a 2c                	push   $0x2c
80102f70:	e8 0d ff ff ff       	call   80102e82 <lapicw>
80102f75:	83 c4 08             	add    $0x8,%esp

  // Send an Init Level De-Assert to synchronise arbitration ID's.
  lapicw(ICRHI, 0);
80102f78:	6a 00                	push   $0x0
80102f7a:	68 c4 00 00 00       	push   $0xc4
80102f7f:	e8 fe fe ff ff       	call   80102e82 <lapicw>
80102f84:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, BCAST | INIT | LEVEL);
80102f87:	68 00 85 08 00       	push   $0x88500
80102f8c:	68 c0 00 00 00       	push   $0xc0
80102f91:	e8 ec fe ff ff       	call   80102e82 <lapicw>
80102f96:	83 c4 08             	add    $0x8,%esp
  while(lapic[ICRLO] & DELIVS)
80102f99:	90                   	nop
80102f9a:	a1 40 71 11 80       	mov    0x80117140,%eax
80102f9f:	05 00 03 00 00       	add    $0x300,%eax
80102fa4:	8b 00                	mov    (%eax),%eax
80102fa6:	25 00 10 00 00       	and    $0x1000,%eax
80102fab:	85 c0                	test   %eax,%eax
80102fad:	75 eb                	jne    80102f9a <lapicinit+0xf6>
    ;

  // Enable interrupts on the APIC (but not on the processor).
  lapicw(TPR, 0);
80102faf:	6a 00                	push   $0x0
80102fb1:	6a 20                	push   $0x20
80102fb3:	e8 ca fe ff ff       	call   80102e82 <lapicw>
80102fb8:	83 c4 08             	add    $0x8,%esp
80102fbb:	eb 01                	jmp    80102fbe <lapicinit+0x11a>
    return;
80102fbd:	90                   	nop
}
80102fbe:	c9                   	leave
80102fbf:	c3                   	ret

80102fc0 <lapicid>:

int
lapicid(void)
{
80102fc0:	55                   	push   %ebp
80102fc1:	89 e5                	mov    %esp,%ebp

  if (!lapic){
80102fc3:	a1 40 71 11 80       	mov    0x80117140,%eax
80102fc8:	85 c0                	test   %eax,%eax
80102fca:	75 07                	jne    80102fd3 <lapicid+0x13>
    return 0;
80102fcc:	b8 00 00 00 00       	mov    $0x0,%eax
80102fd1:	eb 0d                	jmp    80102fe0 <lapicid+0x20>
  }
  return lapic[ID] >> 24;
80102fd3:	a1 40 71 11 80       	mov    0x80117140,%eax
80102fd8:	83 c0 20             	add    $0x20,%eax
80102fdb:	8b 00                	mov    (%eax),%eax
80102fdd:	c1 e8 18             	shr    $0x18,%eax
}
80102fe0:	5d                   	pop    %ebp
80102fe1:	c3                   	ret

80102fe2 <lapiceoi>:

// Acknowledge interrupt.
void
lapiceoi(void)
{
80102fe2:	55                   	push   %ebp
80102fe3:	89 e5                	mov    %esp,%ebp
  if(lapic)
80102fe5:	a1 40 71 11 80       	mov    0x80117140,%eax
80102fea:	85 c0                	test   %eax,%eax
80102fec:	74 0c                	je     80102ffa <lapiceoi+0x18>
    lapicw(EOI, 0);
80102fee:	6a 00                	push   $0x0
80102ff0:	6a 2c                	push   $0x2c
80102ff2:	e8 8b fe ff ff       	call   80102e82 <lapicw>
80102ff7:	83 c4 08             	add    $0x8,%esp
}
80102ffa:	90                   	nop
80102ffb:	c9                   	leave
80102ffc:	c3                   	ret

80102ffd <microdelay>:

// Spin for a given number of microseconds.
// On real hardware would want to tune this dynamically.
void
microdelay(int us)
{
80102ffd:	55                   	push   %ebp
80102ffe:	89 e5                	mov    %esp,%ebp
}
80103000:	90                   	nop
80103001:	5d                   	pop    %ebp
80103002:	c3                   	ret

80103003 <lapicstartap>:

// Start additional processor running entry code at addr.
// See Appendix B of MultiProcessor Specification.
void
lapicstartap(uchar apicid, uint addr)
{
80103003:	55                   	push   %ebp
80103004:	89 e5                	mov    %esp,%ebp
80103006:	83 ec 14             	sub    $0x14,%esp
80103009:	8b 45 08             	mov    0x8(%ebp),%eax
8010300c:	88 45 ec             	mov    %al,-0x14(%ebp)
  ushort *wrv;

  // "The BSP must initialize CMOS shutdown code to 0AH
  // and the warm reset vector (DWORD based at 40:67) to point at
  // the AP startup code prior to the [universal startup algorithm]."
  outb(CMOS_PORT, 0xF);  // offset 0xF is shutdown code
8010300f:	6a 0f                	push   $0xf
80103011:	6a 70                	push   $0x70
80103013:	e8 4b fe ff ff       	call   80102e63 <outb>
80103018:	83 c4 08             	add    $0x8,%esp
  outb(CMOS_PORT+1, 0x0A);
8010301b:	6a 0a                	push   $0xa
8010301d:	6a 71                	push   $0x71
8010301f:	e8 3f fe ff ff       	call   80102e63 <outb>
80103024:	83 c4 08             	add    $0x8,%esp
  wrv = (ushort*)P2V((0x40<<4 | 0x67));  // Warm reset vector
80103027:	c7 45 f8 67 04 00 80 	movl   $0x80000467,-0x8(%ebp)
  wrv[0] = 0;
8010302e:	8b 45 f8             	mov    -0x8(%ebp),%eax
80103031:	66 c7 00 00 00       	movw   $0x0,(%eax)
  wrv[1] = addr >> 4;
80103036:	8b 45 0c             	mov    0xc(%ebp),%eax
80103039:	c1 e8 04             	shr    $0x4,%eax
8010303c:	89 c2                	mov    %eax,%edx
8010303e:	8b 45 f8             	mov    -0x8(%ebp),%eax
80103041:	83 c0 02             	add    $0x2,%eax
80103044:	66 89 10             	mov    %dx,(%eax)

  // "Universal startup algorithm."
  // Send INIT (level-triggered) interrupt to reset other CPU.
  lapicw(ICRHI, apicid<<24);
80103047:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
8010304b:	c1 e0 18             	shl    $0x18,%eax
8010304e:	50                   	push   %eax
8010304f:	68 c4 00 00 00       	push   $0xc4
80103054:	e8 29 fe ff ff       	call   80102e82 <lapicw>
80103059:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, INIT | LEVEL | ASSERT);
8010305c:	68 00 c5 00 00       	push   $0xc500
80103061:	68 c0 00 00 00       	push   $0xc0
80103066:	e8 17 fe ff ff       	call   80102e82 <lapicw>
8010306b:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
8010306e:	68 c8 00 00 00       	push   $0xc8
80103073:	e8 85 ff ff ff       	call   80102ffd <microdelay>
80103078:	83 c4 04             	add    $0x4,%esp
  lapicw(ICRLO, INIT | LEVEL);
8010307b:	68 00 85 00 00       	push   $0x8500
80103080:	68 c0 00 00 00       	push   $0xc0
80103085:	e8 f8 fd ff ff       	call   80102e82 <lapicw>
8010308a:	83 c4 08             	add    $0x8,%esp
  microdelay(100);    // should be 10ms, but too slow in Bochs!
8010308d:	6a 64                	push   $0x64
8010308f:	e8 69 ff ff ff       	call   80102ffd <microdelay>
80103094:	83 c4 04             	add    $0x4,%esp
  // Send startup IPI (twice!) to enter code.
  // Regular hardware is supposed to only accept a STARTUP
  // when it is in the halted state due to an INIT.  So the second
  // should be ignored, but it is part of the official Intel algorithm.
  // Bochs complains about the second one.  Too bad for Bochs.
  for(i = 0; i < 2; i++){
80103097:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
8010309e:	eb 3d                	jmp    801030dd <lapicstartap+0xda>
    lapicw(ICRHI, apicid<<24);
801030a0:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
801030a4:	c1 e0 18             	shl    $0x18,%eax
801030a7:	50                   	push   %eax
801030a8:	68 c4 00 00 00       	push   $0xc4
801030ad:	e8 d0 fd ff ff       	call   80102e82 <lapicw>
801030b2:	83 c4 08             	add    $0x8,%esp
    lapicw(ICRLO, STARTUP | (addr>>12));
801030b5:	8b 45 0c             	mov    0xc(%ebp),%eax
801030b8:	c1 e8 0c             	shr    $0xc,%eax
801030bb:	80 cc 06             	or     $0x6,%ah
801030be:	50                   	push   %eax
801030bf:	68 c0 00 00 00       	push   $0xc0
801030c4:	e8 b9 fd ff ff       	call   80102e82 <lapicw>
801030c9:	83 c4 08             	add    $0x8,%esp
    microdelay(200);
801030cc:	68 c8 00 00 00       	push   $0xc8
801030d1:	e8 27 ff ff ff       	call   80102ffd <microdelay>
801030d6:	83 c4 04             	add    $0x4,%esp
  for(i = 0; i < 2; i++){
801030d9:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
801030dd:	83 7d fc 01          	cmpl   $0x1,-0x4(%ebp)
801030e1:	7e bd                	jle    801030a0 <lapicstartap+0x9d>
  }
}
801030e3:	90                   	nop
801030e4:	90                   	nop
801030e5:	c9                   	leave
801030e6:	c3                   	ret

801030e7 <cmos_read>:
#define DAY     0x07
#define MONTH   0x08
#define YEAR    0x09

static uint cmos_read(uint reg)
{
801030e7:	55                   	push   %ebp
801030e8:	89 e5                	mov    %esp,%ebp
  outb(CMOS_PORT,  reg);
801030ea:	8b 45 08             	mov    0x8(%ebp),%eax
801030ed:	0f b6 c0             	movzbl %al,%eax
801030f0:	50                   	push   %eax
801030f1:	6a 70                	push   $0x70
801030f3:	e8 6b fd ff ff       	call   80102e63 <outb>
801030f8:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
801030fb:	68 c8 00 00 00       	push   $0xc8
80103100:	e8 f8 fe ff ff       	call   80102ffd <microdelay>
80103105:	83 c4 04             	add    $0x4,%esp

  return inb(CMOS_RETURN);
80103108:	6a 71                	push   $0x71
8010310a:	e8 37 fd ff ff       	call   80102e46 <inb>
8010310f:	83 c4 04             	add    $0x4,%esp
80103112:	0f b6 c0             	movzbl %al,%eax
}
80103115:	c9                   	leave
80103116:	c3                   	ret

80103117 <fill_rtcdate>:

static void fill_rtcdate(struct rtcdate *r)
{
80103117:	55                   	push   %ebp
80103118:	89 e5                	mov    %esp,%ebp
  r->second = cmos_read(SECS);
8010311a:	6a 00                	push   $0x0
8010311c:	e8 c6 ff ff ff       	call   801030e7 <cmos_read>
80103121:	83 c4 04             	add    $0x4,%esp
80103124:	8b 55 08             	mov    0x8(%ebp),%edx
80103127:	89 02                	mov    %eax,(%edx)
  r->minute = cmos_read(MINS);
80103129:	6a 02                	push   $0x2
8010312b:	e8 b7 ff ff ff       	call   801030e7 <cmos_read>
80103130:	83 c4 04             	add    $0x4,%esp
80103133:	8b 55 08             	mov    0x8(%ebp),%edx
80103136:	89 42 04             	mov    %eax,0x4(%edx)
  r->hour   = cmos_read(HOURS);
80103139:	6a 04                	push   $0x4
8010313b:	e8 a7 ff ff ff       	call   801030e7 <cmos_read>
80103140:	83 c4 04             	add    $0x4,%esp
80103143:	8b 55 08             	mov    0x8(%ebp),%edx
80103146:	89 42 08             	mov    %eax,0x8(%edx)
  r->day    = cmos_read(DAY);
80103149:	6a 07                	push   $0x7
8010314b:	e8 97 ff ff ff       	call   801030e7 <cmos_read>
80103150:	83 c4 04             	add    $0x4,%esp
80103153:	8b 55 08             	mov    0x8(%ebp),%edx
80103156:	89 42 0c             	mov    %eax,0xc(%edx)
  r->month  = cmos_read(MONTH);
80103159:	6a 08                	push   $0x8
8010315b:	e8 87 ff ff ff       	call   801030e7 <cmos_read>
80103160:	83 c4 04             	add    $0x4,%esp
80103163:	8b 55 08             	mov    0x8(%ebp),%edx
80103166:	89 42 10             	mov    %eax,0x10(%edx)
  r->year   = cmos_read(YEAR);
80103169:	6a 09                	push   $0x9
8010316b:	e8 77 ff ff ff       	call   801030e7 <cmos_read>
80103170:	83 c4 04             	add    $0x4,%esp
80103173:	8b 55 08             	mov    0x8(%ebp),%edx
80103176:	89 42 14             	mov    %eax,0x14(%edx)
}
80103179:	90                   	nop
8010317a:	c9                   	leave
8010317b:	c3                   	ret

8010317c <cmostime>:

// qemu seems to use 24-hour GWT and the values are BCD encoded
void cmostime(struct rtcdate *r)
{
8010317c:	55                   	push   %ebp
8010317d:	89 e5                	mov    %esp,%ebp
8010317f:	83 ec 48             	sub    $0x48,%esp
  struct rtcdate t1, t2;
  int sb, bcd;

  sb = cmos_read(CMOS_STATB);
80103182:	6a 0b                	push   $0xb
80103184:	e8 5e ff ff ff       	call   801030e7 <cmos_read>
80103189:	83 c4 04             	add    $0x4,%esp
8010318c:	89 45 f4             	mov    %eax,-0xc(%ebp)

  bcd = (sb & (1 << 2)) == 0;
8010318f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103192:	83 e0 04             	and    $0x4,%eax
80103195:	85 c0                	test   %eax,%eax
80103197:	0f 94 c0             	sete   %al
8010319a:	0f b6 c0             	movzbl %al,%eax
8010319d:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // make sure CMOS doesn't modify time while we read it
  for(;;) {
    fill_rtcdate(&t1);
801031a0:	8d 45 d8             	lea    -0x28(%ebp),%eax
801031a3:	50                   	push   %eax
801031a4:	e8 6e ff ff ff       	call   80103117 <fill_rtcdate>
801031a9:	83 c4 04             	add    $0x4,%esp
    if(cmos_read(CMOS_STATA) & CMOS_UIP)
801031ac:	6a 0a                	push   $0xa
801031ae:	e8 34 ff ff ff       	call   801030e7 <cmos_read>
801031b3:	83 c4 04             	add    $0x4,%esp
801031b6:	25 80 00 00 00       	and    $0x80,%eax
801031bb:	85 c0                	test   %eax,%eax
801031bd:	75 27                	jne    801031e6 <cmostime+0x6a>
        continue;
    fill_rtcdate(&t2);
801031bf:	8d 45 c0             	lea    -0x40(%ebp),%eax
801031c2:	50                   	push   %eax
801031c3:	e8 4f ff ff ff       	call   80103117 <fill_rtcdate>
801031c8:	83 c4 04             	add    $0x4,%esp
    if(memcmp(&t1, &t2, sizeof(t1)) == 0)
801031cb:	83 ec 04             	sub    $0x4,%esp
801031ce:	6a 18                	push   $0x18
801031d0:	8d 45 c0             	lea    -0x40(%ebp),%eax
801031d3:	50                   	push   %eax
801031d4:	8d 45 d8             	lea    -0x28(%ebp),%eax
801031d7:	50                   	push   %eax
801031d8:	e8 c2 1c 00 00       	call   80104e9f <memcmp>
801031dd:	83 c4 10             	add    $0x10,%esp
801031e0:	85 c0                	test   %eax,%eax
801031e2:	74 05                	je     801031e9 <cmostime+0x6d>
801031e4:	eb ba                	jmp    801031a0 <cmostime+0x24>
        continue;
801031e6:	90                   	nop
    fill_rtcdate(&t1);
801031e7:	eb b7                	jmp    801031a0 <cmostime+0x24>
      break;
801031e9:	90                   	nop
  }

  // convert
  if(bcd) {
801031ea:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801031ee:	0f 84 b4 00 00 00    	je     801032a8 <cmostime+0x12c>
#define    CONV(x)     (t1.x = ((t1.x >> 4) * 10) + (t1.x & 0xf))
    CONV(second);
801031f4:	8b 45 d8             	mov    -0x28(%ebp),%eax
801031f7:	c1 e8 04             	shr    $0x4,%eax
801031fa:	89 c2                	mov    %eax,%edx
801031fc:	89 d0                	mov    %edx,%eax
801031fe:	c1 e0 02             	shl    $0x2,%eax
80103201:	01 d0                	add    %edx,%eax
80103203:	01 c0                	add    %eax,%eax
80103205:	89 c2                	mov    %eax,%edx
80103207:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010320a:	83 e0 0f             	and    $0xf,%eax
8010320d:	01 d0                	add    %edx,%eax
8010320f:	89 45 d8             	mov    %eax,-0x28(%ebp)
    CONV(minute);
80103212:	8b 45 dc             	mov    -0x24(%ebp),%eax
80103215:	c1 e8 04             	shr    $0x4,%eax
80103218:	89 c2                	mov    %eax,%edx
8010321a:	89 d0                	mov    %edx,%eax
8010321c:	c1 e0 02             	shl    $0x2,%eax
8010321f:	01 d0                	add    %edx,%eax
80103221:	01 c0                	add    %eax,%eax
80103223:	89 c2                	mov    %eax,%edx
80103225:	8b 45 dc             	mov    -0x24(%ebp),%eax
80103228:	83 e0 0f             	and    $0xf,%eax
8010322b:	01 d0                	add    %edx,%eax
8010322d:	89 45 dc             	mov    %eax,-0x24(%ebp)
    CONV(hour  );
80103230:	8b 45 e0             	mov    -0x20(%ebp),%eax
80103233:	c1 e8 04             	shr    $0x4,%eax
80103236:	89 c2                	mov    %eax,%edx
80103238:	89 d0                	mov    %edx,%eax
8010323a:	c1 e0 02             	shl    $0x2,%eax
8010323d:	01 d0                	add    %edx,%eax
8010323f:	01 c0                	add    %eax,%eax
80103241:	89 c2                	mov    %eax,%edx
80103243:	8b 45 e0             	mov    -0x20(%ebp),%eax
80103246:	83 e0 0f             	and    $0xf,%eax
80103249:	01 d0                	add    %edx,%eax
8010324b:	89 45 e0             	mov    %eax,-0x20(%ebp)
    CONV(day   );
8010324e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103251:	c1 e8 04             	shr    $0x4,%eax
80103254:	89 c2                	mov    %eax,%edx
80103256:	89 d0                	mov    %edx,%eax
80103258:	c1 e0 02             	shl    $0x2,%eax
8010325b:	01 d0                	add    %edx,%eax
8010325d:	01 c0                	add    %eax,%eax
8010325f:	89 c2                	mov    %eax,%edx
80103261:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103264:	83 e0 0f             	and    $0xf,%eax
80103267:	01 d0                	add    %edx,%eax
80103269:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    CONV(month );
8010326c:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010326f:	c1 e8 04             	shr    $0x4,%eax
80103272:	89 c2                	mov    %eax,%edx
80103274:	89 d0                	mov    %edx,%eax
80103276:	c1 e0 02             	shl    $0x2,%eax
80103279:	01 d0                	add    %edx,%eax
8010327b:	01 c0                	add    %eax,%eax
8010327d:	89 c2                	mov    %eax,%edx
8010327f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103282:	83 e0 0f             	and    $0xf,%eax
80103285:	01 d0                	add    %edx,%eax
80103287:	89 45 e8             	mov    %eax,-0x18(%ebp)
    CONV(year  );
8010328a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010328d:	c1 e8 04             	shr    $0x4,%eax
80103290:	89 c2                	mov    %eax,%edx
80103292:	89 d0                	mov    %edx,%eax
80103294:	c1 e0 02             	shl    $0x2,%eax
80103297:	01 d0                	add    %edx,%eax
80103299:	01 c0                	add    %eax,%eax
8010329b:	89 c2                	mov    %eax,%edx
8010329d:	8b 45 ec             	mov    -0x14(%ebp),%eax
801032a0:	83 e0 0f             	and    $0xf,%eax
801032a3:	01 d0                	add    %edx,%eax
801032a5:	89 45 ec             	mov    %eax,-0x14(%ebp)
#undef     CONV
  }

  *r = t1;
801032a8:	8b 45 08             	mov    0x8(%ebp),%eax
801032ab:	8b 55 d8             	mov    -0x28(%ebp),%edx
801032ae:	89 10                	mov    %edx,(%eax)
801032b0:	8b 55 dc             	mov    -0x24(%ebp),%edx
801032b3:	89 50 04             	mov    %edx,0x4(%eax)
801032b6:	8b 55 e0             	mov    -0x20(%ebp),%edx
801032b9:	89 50 08             	mov    %edx,0x8(%eax)
801032bc:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801032bf:	89 50 0c             	mov    %edx,0xc(%eax)
801032c2:	8b 55 e8             	mov    -0x18(%ebp),%edx
801032c5:	89 50 10             	mov    %edx,0x10(%eax)
801032c8:	8b 55 ec             	mov    -0x14(%ebp),%edx
801032cb:	89 50 14             	mov    %edx,0x14(%eax)
  r->year += 2000;
801032ce:	8b 45 08             	mov    0x8(%ebp),%eax
801032d1:	8b 40 14             	mov    0x14(%eax),%eax
801032d4:	8d 90 d0 07 00 00    	lea    0x7d0(%eax),%edx
801032da:	8b 45 08             	mov    0x8(%ebp),%eax
801032dd:	89 50 14             	mov    %edx,0x14(%eax)
}
801032e0:	90                   	nop
801032e1:	c9                   	leave
801032e2:	c3                   	ret

801032e3 <initlog>:
static void recover_from_log(void);
static void commit();

void
initlog(int dev)
{
801032e3:	55                   	push   %ebp
801032e4:	89 e5                	mov    %esp,%ebp
801032e6:	83 ec 28             	sub    $0x28,%esp
  if (sizeof(struct logheader) >= BSIZE)
    panic("initlog: too big logheader");

  struct superblock sb;
  initlock(&log.lock, "log");
801032e9:	83 ec 08             	sub    $0x8,%esp
801032ec:	68 39 a6 10 80       	push   $0x8010a639
801032f1:	68 60 71 11 80       	push   $0x80117160
801032f6:	e8 a5 18 00 00       	call   80104ba0 <initlock>
801032fb:	83 c4 10             	add    $0x10,%esp
  readsb(dev, &sb);
801032fe:	83 ec 08             	sub    $0x8,%esp
80103301:	8d 45 dc             	lea    -0x24(%ebp),%eax
80103304:	50                   	push   %eax
80103305:	ff 75 08             	push   0x8(%ebp)
80103308:	e8 cb e0 ff ff       	call   801013d8 <readsb>
8010330d:	83 c4 10             	add    $0x10,%esp
  log.start = sb.logstart;
80103310:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103313:	a3 94 71 11 80       	mov    %eax,0x80117194
  log.size = sb.nlog;
80103318:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010331b:	a3 98 71 11 80       	mov    %eax,0x80117198
  log.dev = dev;
80103320:	8b 45 08             	mov    0x8(%ebp),%eax
80103323:	a3 a4 71 11 80       	mov    %eax,0x801171a4
  recover_from_log();
80103328:	e8 b3 01 00 00       	call   801034e0 <recover_from_log>
}
8010332d:	90                   	nop
8010332e:	c9                   	leave
8010332f:	c3                   	ret

80103330 <install_trans>:

// Copy committed blocks from log to their home location
static void
install_trans(void)
{
80103330:	55                   	push   %ebp
80103331:	89 e5                	mov    %esp,%ebp
80103333:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
80103336:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010333d:	e9 95 00 00 00       	jmp    801033d7 <install_trans+0xa7>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
80103342:	8b 15 94 71 11 80    	mov    0x80117194,%edx
80103348:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010334b:	01 d0                	add    %edx,%eax
8010334d:	83 c0 01             	add    $0x1,%eax
80103350:	89 c2                	mov    %eax,%edx
80103352:	a1 a4 71 11 80       	mov    0x801171a4,%eax
80103357:	83 ec 08             	sub    $0x8,%esp
8010335a:	52                   	push   %edx
8010335b:	50                   	push   %eax
8010335c:	e8 a0 ce ff ff       	call   80100201 <bread>
80103361:	83 c4 10             	add    $0x10,%esp
80103364:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
80103367:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010336a:	83 c0 10             	add    $0x10,%eax
8010336d:	8b 04 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%eax
80103374:	89 c2                	mov    %eax,%edx
80103376:	a1 a4 71 11 80       	mov    0x801171a4,%eax
8010337b:	83 ec 08             	sub    $0x8,%esp
8010337e:	52                   	push   %edx
8010337f:	50                   	push   %eax
80103380:	e8 7c ce ff ff       	call   80100201 <bread>
80103385:	83 c4 10             	add    $0x10,%esp
80103388:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
8010338b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010338e:	8d 50 5c             	lea    0x5c(%eax),%edx
80103391:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103394:	83 c0 5c             	add    $0x5c,%eax
80103397:	83 ec 04             	sub    $0x4,%esp
8010339a:	68 00 02 00 00       	push   $0x200
8010339f:	52                   	push   %edx
801033a0:	50                   	push   %eax
801033a1:	e8 51 1b 00 00       	call   80104ef7 <memmove>
801033a6:	83 c4 10             	add    $0x10,%esp
    bwrite(dbuf);  // write dst to disk
801033a9:	83 ec 0c             	sub    $0xc,%esp
801033ac:	ff 75 ec             	push   -0x14(%ebp)
801033af:	e8 86 ce ff ff       	call   8010023a <bwrite>
801033b4:	83 c4 10             	add    $0x10,%esp
    brelse(lbuf);
801033b7:	83 ec 0c             	sub    $0xc,%esp
801033ba:	ff 75 f0             	push   -0x10(%ebp)
801033bd:	e8 c1 ce ff ff       	call   80100283 <brelse>
801033c2:	83 c4 10             	add    $0x10,%esp
    brelse(dbuf);
801033c5:	83 ec 0c             	sub    $0xc,%esp
801033c8:	ff 75 ec             	push   -0x14(%ebp)
801033cb:	e8 b3 ce ff ff       	call   80100283 <brelse>
801033d0:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
801033d3:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801033d7:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801033dc:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801033df:	0f 8c 5d ff ff ff    	jl     80103342 <install_trans+0x12>
  }
}
801033e5:	90                   	nop
801033e6:	90                   	nop
801033e7:	c9                   	leave
801033e8:	c3                   	ret

801033e9 <read_head>:

// Read the log header from disk into the in-memory log header
static void
read_head(void)
{
801033e9:	55                   	push   %ebp
801033ea:	89 e5                	mov    %esp,%ebp
801033ec:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
801033ef:	a1 94 71 11 80       	mov    0x80117194,%eax
801033f4:	89 c2                	mov    %eax,%edx
801033f6:	a1 a4 71 11 80       	mov    0x801171a4,%eax
801033fb:	83 ec 08             	sub    $0x8,%esp
801033fe:	52                   	push   %edx
801033ff:	50                   	push   %eax
80103400:	e8 fc cd ff ff       	call   80100201 <bread>
80103405:	83 c4 10             	add    $0x10,%esp
80103408:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *lh = (struct logheader *) (buf->data);
8010340b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010340e:	83 c0 5c             	add    $0x5c,%eax
80103411:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  log.lh.n = lh->n;
80103414:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103417:	8b 00                	mov    (%eax),%eax
80103419:	a3 a8 71 11 80       	mov    %eax,0x801171a8
  for (i = 0; i < log.lh.n; i++) {
8010341e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103425:	eb 1b                	jmp    80103442 <read_head+0x59>
    log.lh.block[i] = lh->block[i];
80103427:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010342a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010342d:	8b 44 90 04          	mov    0x4(%eax,%edx,4),%eax
80103431:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103434:	83 c2 10             	add    $0x10,%edx
80103437:	89 04 95 6c 71 11 80 	mov    %eax,-0x7fee8e94(,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
8010343e:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103442:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103447:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010344a:	7c db                	jl     80103427 <read_head+0x3e>
  }
  brelse(buf);
8010344c:	83 ec 0c             	sub    $0xc,%esp
8010344f:	ff 75 f0             	push   -0x10(%ebp)
80103452:	e8 2c ce ff ff       	call   80100283 <brelse>
80103457:	83 c4 10             	add    $0x10,%esp
}
8010345a:	90                   	nop
8010345b:	c9                   	leave
8010345c:	c3                   	ret

8010345d <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
8010345d:	55                   	push   %ebp
8010345e:	89 e5                	mov    %esp,%ebp
80103460:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
80103463:	a1 94 71 11 80       	mov    0x80117194,%eax
80103468:	89 c2                	mov    %eax,%edx
8010346a:	a1 a4 71 11 80       	mov    0x801171a4,%eax
8010346f:	83 ec 08             	sub    $0x8,%esp
80103472:	52                   	push   %edx
80103473:	50                   	push   %eax
80103474:	e8 88 cd ff ff       	call   80100201 <bread>
80103479:	83 c4 10             	add    $0x10,%esp
8010347c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *hb = (struct logheader *) (buf->data);
8010347f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103482:	83 c0 5c             	add    $0x5c,%eax
80103485:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  hb->n = log.lh.n;
80103488:	8b 15 a8 71 11 80    	mov    0x801171a8,%edx
8010348e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103491:	89 10                	mov    %edx,(%eax)
  for (i = 0; i < log.lh.n; i++) {
80103493:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010349a:	eb 1b                	jmp    801034b7 <write_head+0x5a>
    hb->block[i] = log.lh.block[i];
8010349c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010349f:	83 c0 10             	add    $0x10,%eax
801034a2:	8b 0c 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%ecx
801034a9:	8b 45 ec             	mov    -0x14(%ebp),%eax
801034ac:	8b 55 f4             	mov    -0xc(%ebp),%edx
801034af:	89 4c 90 04          	mov    %ecx,0x4(%eax,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
801034b3:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801034b7:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801034bc:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801034bf:	7c db                	jl     8010349c <write_head+0x3f>
  }
  bwrite(buf);
801034c1:	83 ec 0c             	sub    $0xc,%esp
801034c4:	ff 75 f0             	push   -0x10(%ebp)
801034c7:	e8 6e cd ff ff       	call   8010023a <bwrite>
801034cc:	83 c4 10             	add    $0x10,%esp
  brelse(buf);
801034cf:	83 ec 0c             	sub    $0xc,%esp
801034d2:	ff 75 f0             	push   -0x10(%ebp)
801034d5:	e8 a9 cd ff ff       	call   80100283 <brelse>
801034da:	83 c4 10             	add    $0x10,%esp
}
801034dd:	90                   	nop
801034de:	c9                   	leave
801034df:	c3                   	ret

801034e0 <recover_from_log>:

static void
recover_from_log(void)
{
801034e0:	55                   	push   %ebp
801034e1:	89 e5                	mov    %esp,%ebp
801034e3:	83 ec 08             	sub    $0x8,%esp
  read_head();
801034e6:	e8 fe fe ff ff       	call   801033e9 <read_head>
  install_trans(); // if committed, copy from log to disk
801034eb:	e8 40 fe ff ff       	call   80103330 <install_trans>
  log.lh.n = 0;
801034f0:	c7 05 a8 71 11 80 00 	movl   $0x0,0x801171a8
801034f7:	00 00 00 
  write_head(); // clear the log
801034fa:	e8 5e ff ff ff       	call   8010345d <write_head>
}
801034ff:	90                   	nop
80103500:	c9                   	leave
80103501:	c3                   	ret

80103502 <begin_op>:

// called at the start of each FS system call.
void
begin_op(void)
{
80103502:	55                   	push   %ebp
80103503:	89 e5                	mov    %esp,%ebp
80103505:	83 ec 08             	sub    $0x8,%esp
  acquire(&log.lock);
80103508:	83 ec 0c             	sub    $0xc,%esp
8010350b:	68 60 71 11 80       	push   $0x80117160
80103510:	e8 ad 16 00 00       	call   80104bc2 <acquire>
80103515:	83 c4 10             	add    $0x10,%esp
  while(1){
    if(log.committing){
80103518:	a1 a0 71 11 80       	mov    0x801171a0,%eax
8010351d:	85 c0                	test   %eax,%eax
8010351f:	74 17                	je     80103538 <begin_op+0x36>
      sleep(&log, &log.lock);
80103521:	83 ec 08             	sub    $0x8,%esp
80103524:	68 60 71 11 80       	push   $0x80117160
80103529:	68 60 71 11 80       	push   $0x80117160
8010352e:	e8 6a 12 00 00       	call   8010479d <sleep>
80103533:	83 c4 10             	add    $0x10,%esp
80103536:	eb e0                	jmp    80103518 <begin_op+0x16>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
80103538:	8b 0d a8 71 11 80    	mov    0x801171a8,%ecx
8010353e:	a1 9c 71 11 80       	mov    0x8011719c,%eax
80103543:	8d 50 01             	lea    0x1(%eax),%edx
80103546:	89 d0                	mov    %edx,%eax
80103548:	c1 e0 02             	shl    $0x2,%eax
8010354b:	01 d0                	add    %edx,%eax
8010354d:	01 c0                	add    %eax,%eax
8010354f:	01 c8                	add    %ecx,%eax
80103551:	83 f8 1e             	cmp    $0x1e,%eax
80103554:	7e 17                	jle    8010356d <begin_op+0x6b>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
80103556:	83 ec 08             	sub    $0x8,%esp
80103559:	68 60 71 11 80       	push   $0x80117160
8010355e:	68 60 71 11 80       	push   $0x80117160
80103563:	e8 35 12 00 00       	call   8010479d <sleep>
80103568:	83 c4 10             	add    $0x10,%esp
8010356b:	eb ab                	jmp    80103518 <begin_op+0x16>
    } else {
      log.outstanding += 1;
8010356d:	a1 9c 71 11 80       	mov    0x8011719c,%eax
80103572:	83 c0 01             	add    $0x1,%eax
80103575:	a3 9c 71 11 80       	mov    %eax,0x8011719c
      release(&log.lock);
8010357a:	83 ec 0c             	sub    $0xc,%esp
8010357d:	68 60 71 11 80       	push   $0x80117160
80103582:	e8 a9 16 00 00       	call   80104c30 <release>
80103587:	83 c4 10             	add    $0x10,%esp
      break;
8010358a:	90                   	nop
    }
  }
}
8010358b:	90                   	nop
8010358c:	c9                   	leave
8010358d:	c3                   	ret

8010358e <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
8010358e:	55                   	push   %ebp
8010358f:	89 e5                	mov    %esp,%ebp
80103591:	83 ec 18             	sub    $0x18,%esp
  int do_commit = 0;
80103594:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)

  acquire(&log.lock);
8010359b:	83 ec 0c             	sub    $0xc,%esp
8010359e:	68 60 71 11 80       	push   $0x80117160
801035a3:	e8 1a 16 00 00       	call   80104bc2 <acquire>
801035a8:	83 c4 10             	add    $0x10,%esp
  log.outstanding -= 1;
801035ab:	a1 9c 71 11 80       	mov    0x8011719c,%eax
801035b0:	83 e8 01             	sub    $0x1,%eax
801035b3:	a3 9c 71 11 80       	mov    %eax,0x8011719c
  if(log.committing)
801035b8:	a1 a0 71 11 80       	mov    0x801171a0,%eax
801035bd:	85 c0                	test   %eax,%eax
801035bf:	74 0d                	je     801035ce <end_op+0x40>
    panic("log.committing");
801035c1:	83 ec 0c             	sub    $0xc,%esp
801035c4:	68 3d a6 10 80       	push   $0x8010a63d
801035c9:	e8 db cf ff ff       	call   801005a9 <panic>
  if(log.outstanding == 0){
801035ce:	a1 9c 71 11 80       	mov    0x8011719c,%eax
801035d3:	85 c0                	test   %eax,%eax
801035d5:	75 13                	jne    801035ea <end_op+0x5c>
    do_commit = 1;
801035d7:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
    log.committing = 1;
801035de:	c7 05 a0 71 11 80 01 	movl   $0x1,0x801171a0
801035e5:	00 00 00 
801035e8:	eb 10                	jmp    801035fa <end_op+0x6c>
  } else {
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
801035ea:	83 ec 0c             	sub    $0xc,%esp
801035ed:	68 60 71 11 80       	push   $0x80117160
801035f2:	e8 8d 12 00 00       	call   80104884 <wakeup>
801035f7:	83 c4 10             	add    $0x10,%esp
  }
  release(&log.lock);
801035fa:	83 ec 0c             	sub    $0xc,%esp
801035fd:	68 60 71 11 80       	push   $0x80117160
80103602:	e8 29 16 00 00       	call   80104c30 <release>
80103607:	83 c4 10             	add    $0x10,%esp

  if(do_commit){
8010360a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010360e:	74 3f                	je     8010364f <end_op+0xc1>
    // call commit w/o holding locks, since not allowed
    // to sleep with locks.
    commit();
80103610:	e8 f6 00 00 00       	call   8010370b <commit>
    acquire(&log.lock);
80103615:	83 ec 0c             	sub    $0xc,%esp
80103618:	68 60 71 11 80       	push   $0x80117160
8010361d:	e8 a0 15 00 00       	call   80104bc2 <acquire>
80103622:	83 c4 10             	add    $0x10,%esp
    log.committing = 0;
80103625:	c7 05 a0 71 11 80 00 	movl   $0x0,0x801171a0
8010362c:	00 00 00 
    wakeup(&log);
8010362f:	83 ec 0c             	sub    $0xc,%esp
80103632:	68 60 71 11 80       	push   $0x80117160
80103637:	e8 48 12 00 00       	call   80104884 <wakeup>
8010363c:	83 c4 10             	add    $0x10,%esp
    release(&log.lock);
8010363f:	83 ec 0c             	sub    $0xc,%esp
80103642:	68 60 71 11 80       	push   $0x80117160
80103647:	e8 e4 15 00 00       	call   80104c30 <release>
8010364c:	83 c4 10             	add    $0x10,%esp
  }
}
8010364f:	90                   	nop
80103650:	c9                   	leave
80103651:	c3                   	ret

80103652 <write_log>:

// Copy modified blocks from cache to log.
static void
write_log(void)
{
80103652:	55                   	push   %ebp
80103653:	89 e5                	mov    %esp,%ebp
80103655:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
80103658:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010365f:	e9 95 00 00 00       	jmp    801036f9 <write_log+0xa7>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
80103664:	8b 15 94 71 11 80    	mov    0x80117194,%edx
8010366a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010366d:	01 d0                	add    %edx,%eax
8010366f:	83 c0 01             	add    $0x1,%eax
80103672:	89 c2                	mov    %eax,%edx
80103674:	a1 a4 71 11 80       	mov    0x801171a4,%eax
80103679:	83 ec 08             	sub    $0x8,%esp
8010367c:	52                   	push   %edx
8010367d:	50                   	push   %eax
8010367e:	e8 7e cb ff ff       	call   80100201 <bread>
80103683:	83 c4 10             	add    $0x10,%esp
80103686:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
80103689:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010368c:	83 c0 10             	add    $0x10,%eax
8010368f:	8b 04 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%eax
80103696:	89 c2                	mov    %eax,%edx
80103698:	a1 a4 71 11 80       	mov    0x801171a4,%eax
8010369d:	83 ec 08             	sub    $0x8,%esp
801036a0:	52                   	push   %edx
801036a1:	50                   	push   %eax
801036a2:	e8 5a cb ff ff       	call   80100201 <bread>
801036a7:	83 c4 10             	add    $0x10,%esp
801036aa:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(to->data, from->data, BSIZE);
801036ad:	8b 45 ec             	mov    -0x14(%ebp),%eax
801036b0:	8d 50 5c             	lea    0x5c(%eax),%edx
801036b3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801036b6:	83 c0 5c             	add    $0x5c,%eax
801036b9:	83 ec 04             	sub    $0x4,%esp
801036bc:	68 00 02 00 00       	push   $0x200
801036c1:	52                   	push   %edx
801036c2:	50                   	push   %eax
801036c3:	e8 2f 18 00 00       	call   80104ef7 <memmove>
801036c8:	83 c4 10             	add    $0x10,%esp
    bwrite(to);  // write the log
801036cb:	83 ec 0c             	sub    $0xc,%esp
801036ce:	ff 75 f0             	push   -0x10(%ebp)
801036d1:	e8 64 cb ff ff       	call   8010023a <bwrite>
801036d6:	83 c4 10             	add    $0x10,%esp
    brelse(from);
801036d9:	83 ec 0c             	sub    $0xc,%esp
801036dc:	ff 75 ec             	push   -0x14(%ebp)
801036df:	e8 9f cb ff ff       	call   80100283 <brelse>
801036e4:	83 c4 10             	add    $0x10,%esp
    brelse(to);
801036e7:	83 ec 0c             	sub    $0xc,%esp
801036ea:	ff 75 f0             	push   -0x10(%ebp)
801036ed:	e8 91 cb ff ff       	call   80100283 <brelse>
801036f2:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
801036f5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801036f9:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801036fe:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103701:	0f 8c 5d ff ff ff    	jl     80103664 <write_log+0x12>
  }
}
80103707:	90                   	nop
80103708:	90                   	nop
80103709:	c9                   	leave
8010370a:	c3                   	ret

8010370b <commit>:

static void
commit()
{
8010370b:	55                   	push   %ebp
8010370c:	89 e5                	mov    %esp,%ebp
8010370e:	83 ec 08             	sub    $0x8,%esp
  if (log.lh.n > 0) {
80103711:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103716:	85 c0                	test   %eax,%eax
80103718:	7e 1e                	jle    80103738 <commit+0x2d>
    write_log();     // Write modified blocks from cache to log
8010371a:	e8 33 ff ff ff       	call   80103652 <write_log>
    write_head();    // Write header to disk -- the real commit
8010371f:	e8 39 fd ff ff       	call   8010345d <write_head>
    install_trans(); // Now install writes to home locations
80103724:	e8 07 fc ff ff       	call   80103330 <install_trans>
    log.lh.n = 0;
80103729:	c7 05 a8 71 11 80 00 	movl   $0x0,0x801171a8
80103730:	00 00 00 
    write_head();    // Erase the transaction from the log
80103733:	e8 25 fd ff ff       	call   8010345d <write_head>
  }
}
80103738:	90                   	nop
80103739:	c9                   	leave
8010373a:	c3                   	ret

8010373b <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
8010373b:	55                   	push   %ebp
8010373c:	89 e5                	mov    %esp,%ebp
8010373e:	83 ec 18             	sub    $0x18,%esp
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
80103741:	a1 a8 71 11 80       	mov    0x801171a8,%eax
80103746:	83 f8 1d             	cmp    $0x1d,%eax
80103749:	7f 12                	jg     8010375d <log_write+0x22>
8010374b:	8b 15 a8 71 11 80    	mov    0x801171a8,%edx
80103751:	a1 98 71 11 80       	mov    0x80117198,%eax
80103756:	83 e8 01             	sub    $0x1,%eax
80103759:	39 c2                	cmp    %eax,%edx
8010375b:	7c 0d                	jl     8010376a <log_write+0x2f>
    panic("too big a transaction");
8010375d:	83 ec 0c             	sub    $0xc,%esp
80103760:	68 4c a6 10 80       	push   $0x8010a64c
80103765:	e8 3f ce ff ff       	call   801005a9 <panic>
  if (log.outstanding < 1)
8010376a:	a1 9c 71 11 80       	mov    0x8011719c,%eax
8010376f:	85 c0                	test   %eax,%eax
80103771:	7f 0d                	jg     80103780 <log_write+0x45>
    panic("log_write outside of trans");
80103773:	83 ec 0c             	sub    $0xc,%esp
80103776:	68 62 a6 10 80       	push   $0x8010a662
8010377b:	e8 29 ce ff ff       	call   801005a9 <panic>

  acquire(&log.lock);
80103780:	83 ec 0c             	sub    $0xc,%esp
80103783:	68 60 71 11 80       	push   $0x80117160
80103788:	e8 35 14 00 00       	call   80104bc2 <acquire>
8010378d:	83 c4 10             	add    $0x10,%esp
  for (i = 0; i < log.lh.n; i++) {
80103790:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103797:	eb 1d                	jmp    801037b6 <log_write+0x7b>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
80103799:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010379c:	83 c0 10             	add    $0x10,%eax
8010379f:	8b 04 85 6c 71 11 80 	mov    -0x7fee8e94(,%eax,4),%eax
801037a6:	89 c2                	mov    %eax,%edx
801037a8:	8b 45 08             	mov    0x8(%ebp),%eax
801037ab:	8b 40 08             	mov    0x8(%eax),%eax
801037ae:	39 c2                	cmp    %eax,%edx
801037b0:	74 10                	je     801037c2 <log_write+0x87>
  for (i = 0; i < log.lh.n; i++) {
801037b2:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801037b6:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801037bb:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801037be:	7c d9                	jl     80103799 <log_write+0x5e>
801037c0:	eb 01                	jmp    801037c3 <log_write+0x88>
      break;
801037c2:	90                   	nop
  }
  log.lh.block[i] = b->blockno;
801037c3:	8b 45 08             	mov    0x8(%ebp),%eax
801037c6:	8b 40 08             	mov    0x8(%eax),%eax
801037c9:	89 c2                	mov    %eax,%edx
801037cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801037ce:	83 c0 10             	add    $0x10,%eax
801037d1:	89 14 85 6c 71 11 80 	mov    %edx,-0x7fee8e94(,%eax,4)
  if (i == log.lh.n)
801037d8:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801037dd:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801037e0:	75 0d                	jne    801037ef <log_write+0xb4>
    log.lh.n++;
801037e2:	a1 a8 71 11 80       	mov    0x801171a8,%eax
801037e7:	83 c0 01             	add    $0x1,%eax
801037ea:	a3 a8 71 11 80       	mov    %eax,0x801171a8
  b->flags |= B_DIRTY; // prevent eviction
801037ef:	8b 45 08             	mov    0x8(%ebp),%eax
801037f2:	8b 00                	mov    (%eax),%eax
801037f4:	83 c8 04             	or     $0x4,%eax
801037f7:	89 c2                	mov    %eax,%edx
801037f9:	8b 45 08             	mov    0x8(%ebp),%eax
801037fc:	89 10                	mov    %edx,(%eax)
  release(&log.lock);
801037fe:	83 ec 0c             	sub    $0xc,%esp
80103801:	68 60 71 11 80       	push   $0x80117160
80103806:	e8 25 14 00 00       	call   80104c30 <release>
8010380b:	83 c4 10             	add    $0x10,%esp
}
8010380e:	90                   	nop
8010380f:	c9                   	leave
80103810:	c3                   	ret

80103811 <xchg>:
  asm volatile("sti");
}

static inline uint
xchg(volatile uint *addr, uint newval)
{
80103811:	55                   	push   %ebp
80103812:	89 e5                	mov    %esp,%ebp
80103814:	83 ec 10             	sub    $0x10,%esp
  uint result;

  // The + in "+m" denotes a read-modify-write operand.
  asm volatile("lock; xchgl %0, %1" :
80103817:	8b 55 08             	mov    0x8(%ebp),%edx
8010381a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010381d:	8b 4d 08             	mov    0x8(%ebp),%ecx
80103820:	f0 87 02             	lock xchg %eax,(%edx)
80103823:	89 45 fc             	mov    %eax,-0x4(%ebp)
               "+m" (*addr), "=a" (result) :
               "1" (newval) :
               "cc");
  return result;
80103826:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80103829:	c9                   	leave
8010382a:	c3                   	ret

8010382b <main>:
// Bootstrap processor starts running C code here.
// Allocate a real stack and switch to it, first
// doing some setup required for memory allocator to work.
int
main(void)
{
8010382b:	8d 4c 24 04          	lea    0x4(%esp),%ecx
8010382f:	83 e4 f0             	and    $0xfffffff0,%esp
80103832:	ff 71 fc             	push   -0x4(%ecx)
80103835:	55                   	push   %ebp
80103836:	89 e5                	mov    %esp,%ebp
80103838:	51                   	push   %ecx
80103839:	83 ec 04             	sub    $0x4,%esp
  graphic_init();
8010383c:	e8 39 4a 00 00       	call   8010827a <graphic_init>
  kinit1(end, P2V(4*1024*1024)); // phys page allocator
80103841:	83 ec 08             	sub    $0x8,%esp
80103844:	68 00 00 40 80       	push   $0x80400000
80103849:	68 00 c0 11 80       	push   $0x8011c000
8010384e:	e8 e4 f2 ff ff       	call   80102b37 <kinit1>
80103853:	83 c4 10             	add    $0x10,%esp
  kvmalloc();      // kernel page table
80103856:	e8 3c 40 00 00       	call   80107897 <kvmalloc>
  mpinit_uefi();
8010385b:	e8 e3 47 00 00       	call   80108043 <mpinit_uefi>
  lapicinit();     // interrupt controller
80103860:	e8 3f f6 ff ff       	call   80102ea4 <lapicinit>
  seginit();       // segment descriptors
80103865:	e8 c4 3a 00 00       	call   8010732e <seginit>
  picinit();    // disable pic
8010386a:	e8 9b 01 00 00       	call   80103a0a <picinit>
  ioapicinit();    // another interrupt controller
8010386f:	e8 de f1 ff ff       	call   80102a52 <ioapicinit>
  consoleinit();   // console hardware
80103874:	e8 90 d2 ff ff       	call   80100b09 <consoleinit>
  uartinit();      // serial port
80103879:	e8 49 2e 00 00       	call   801066c7 <uartinit>
  pinit();         // process table
8010387e:	e8 c0 05 00 00       	call   80103e43 <pinit>
  tvinit();        // trap vectors
80103883:	e8 c5 29 00 00       	call   8010624d <tvinit>
  binit();         // buffer cache
80103888:	e8 d9 c7 ff ff       	call   80100066 <binit>
  fileinit();      // file table
8010388d:	e8 37 d7 ff ff       	call   80100fc9 <fileinit>
  ideinit();       // disk 
80103892:	e8 92 ed ff ff       	call   80102629 <ideinit>
  startothers();   // start other processors
80103897:	e8 8a 00 00 00       	call   80103926 <startothers>
  kinit2(P2V(4*1024*1024), P2V(PHYSTOP)); // must come after startothers()
8010389c:	83 ec 08             	sub    $0x8,%esp
8010389f:	68 00 00 00 a0       	push   $0xa0000000
801038a4:	68 00 00 40 80       	push   $0x80400000
801038a9:	e8 c2 f2 ff ff       	call   80102b70 <kinit2>
801038ae:	83 c4 10             	add    $0x10,%esp
  pci_init();
801038b1:	e8 1f 4c 00 00       	call   801084d5 <pci_init>
  arp_scan();
801038b6:	e8 54 59 00 00       	call   8010920f <arp_scan>
  //i8254_recv();
  userinit();      // first user process
801038bb:	e8 61 07 00 00       	call   80104021 <userinit>

  mpmain();        // finish this processor's setup
801038c0:	e8 1a 00 00 00       	call   801038df <mpmain>

801038c5 <mpenter>:
}

// Other CPUs jump here from entryother.S.
static void
mpenter(void)
{
801038c5:	55                   	push   %ebp
801038c6:	89 e5                	mov    %esp,%ebp
801038c8:	83 ec 08             	sub    $0x8,%esp
  switchkvm();
801038cb:	e8 df 3f 00 00       	call   801078af <switchkvm>
  seginit();
801038d0:	e8 59 3a 00 00       	call   8010732e <seginit>
  lapicinit();
801038d5:	e8 ca f5 ff ff       	call   80102ea4 <lapicinit>
  mpmain();
801038da:	e8 00 00 00 00       	call   801038df <mpmain>

801038df <mpmain>:
}

// Common CPU setup code.
static void
mpmain(void)
{
801038df:	55                   	push   %ebp
801038e0:	89 e5                	mov    %esp,%ebp
801038e2:	53                   	push   %ebx
801038e3:	83 ec 04             	sub    $0x4,%esp
  cprintf("cpu%d: starting %d\n", cpuid(), cpuid());
801038e6:	e8 76 05 00 00       	call   80103e61 <cpuid>
801038eb:	89 c3                	mov    %eax,%ebx
801038ed:	e8 6f 05 00 00       	call   80103e61 <cpuid>
801038f2:	83 ec 04             	sub    $0x4,%esp
801038f5:	53                   	push   %ebx
801038f6:	50                   	push   %eax
801038f7:	68 7d a6 10 80       	push   $0x8010a67d
801038fc:	e8 f3 ca ff ff       	call   801003f4 <cprintf>
80103901:	83 c4 10             	add    $0x10,%esp
  idtinit();       // load idt register
80103904:	e8 ba 2a 00 00       	call   801063c3 <idtinit>
  xchg(&(mycpu()->started), 1); // tell startothers() we're up
80103909:	e8 6e 05 00 00       	call   80103e7c <mycpu>
8010390e:	05 a0 00 00 00       	add    $0xa0,%eax
80103913:	83 ec 08             	sub    $0x8,%esp
80103916:	6a 01                	push   $0x1
80103918:	50                   	push   %eax
80103919:	e8 f3 fe ff ff       	call   80103811 <xchg>
8010391e:	83 c4 10             	add    $0x10,%esp
  scheduler();     // start running processes
80103921:	e8 86 0c 00 00       	call   801045ac <scheduler>

80103926 <startothers>:
pde_t entrypgdir[];  // For entry.S

// Start the non-boot (AP) processors.
static void
startothers(void)
{
80103926:	55                   	push   %ebp
80103927:	89 e5                	mov    %esp,%ebp
80103929:	83 ec 18             	sub    $0x18,%esp
  char *stack;

  // Write entry code to unused memory at 0x7000.
  // The linker has placed the image of entryother.S in
  // _binary_entryother_start.
  code = P2V(0x7000);
8010392c:	c7 45 f0 00 70 00 80 	movl   $0x80007000,-0x10(%ebp)
  memmove(code, _binary_entryother_start, (uint)_binary_entryother_size);
80103933:	b8 8a 00 00 00       	mov    $0x8a,%eax
80103938:	83 ec 04             	sub    $0x4,%esp
8010393b:	50                   	push   %eax
8010393c:	68 18 f5 10 80       	push   $0x8010f518
80103941:	ff 75 f0             	push   -0x10(%ebp)
80103944:	e8 ae 15 00 00       	call   80104ef7 <memmove>
80103949:	83 c4 10             	add    $0x10,%esp

  for(c = cpus; c < cpus+ncpu; c++){
8010394c:	c7 45 f4 c0 9a 11 80 	movl   $0x80119ac0,-0xc(%ebp)
80103953:	eb 79                	jmp    801039ce <startothers+0xa8>
    if(c == mycpu()){  // We've started already.
80103955:	e8 22 05 00 00       	call   80103e7c <mycpu>
8010395a:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010395d:	74 67                	je     801039c6 <startothers+0xa0>
      continue;
    }
    // Tell entryother.S what stack to use, where to enter, and what
    // pgdir to use. We cannot use kpgdir yet, because the AP processor
    // is running in low  memory, so we use entrypgdir for the APs too.
    stack = kalloc();
8010395f:	e8 08 f3 ff ff       	call   80102c6c <kalloc>
80103964:	89 45 ec             	mov    %eax,-0x14(%ebp)
    *(void**)(code-4) = stack + KSTACKSIZE;
80103967:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010396a:	83 e8 04             	sub    $0x4,%eax
8010396d:	8b 55 ec             	mov    -0x14(%ebp),%edx
80103970:	81 c2 00 10 00 00    	add    $0x1000,%edx
80103976:	89 10                	mov    %edx,(%eax)
    *(void**)(code-8) = mpenter;
80103978:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010397b:	83 e8 08             	sub    $0x8,%eax
8010397e:	c7 00 c5 38 10 80    	movl   $0x801038c5,(%eax)
    *(int**)(code-12) = (void *) V2P(entrypgdir);
80103984:	b8 00 e0 10 80       	mov    $0x8010e000,%eax
80103989:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
8010398f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103992:	83 e8 0c             	sub    $0xc,%eax
80103995:	89 10                	mov    %edx,(%eax)

    lapicstartap(c->apicid, V2P(code));
80103997:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010399a:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
801039a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801039a3:	0f b6 00             	movzbl (%eax),%eax
801039a6:	0f b6 c0             	movzbl %al,%eax
801039a9:	83 ec 08             	sub    $0x8,%esp
801039ac:	52                   	push   %edx
801039ad:	50                   	push   %eax
801039ae:	e8 50 f6 ff ff       	call   80103003 <lapicstartap>
801039b3:	83 c4 10             	add    $0x10,%esp

    // wait for cpu to finish mpmain()
    while(c->started == 0)
801039b6:	90                   	nop
801039b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801039ba:	8b 80 a0 00 00 00    	mov    0xa0(%eax),%eax
801039c0:	85 c0                	test   %eax,%eax
801039c2:	74 f3                	je     801039b7 <startothers+0x91>
801039c4:	eb 01                	jmp    801039c7 <startothers+0xa1>
      continue;
801039c6:	90                   	nop
  for(c = cpus; c < cpus+ncpu; c++){
801039c7:	81 45 f4 b0 00 00 00 	addl   $0xb0,-0xc(%ebp)
801039ce:	a1 80 9d 11 80       	mov    0x80119d80,%eax
801039d3:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
801039d9:	05 c0 9a 11 80       	add    $0x80119ac0,%eax
801039de:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801039e1:	0f 82 6e ff ff ff    	jb     80103955 <startothers+0x2f>
      ;
  }
}
801039e7:	90                   	nop
801039e8:	90                   	nop
801039e9:	c9                   	leave
801039ea:	c3                   	ret

801039eb <outb>:
{
801039eb:	55                   	push   %ebp
801039ec:	89 e5                	mov    %esp,%ebp
801039ee:	83 ec 08             	sub    $0x8,%esp
801039f1:	8b 55 08             	mov    0x8(%ebp),%edx
801039f4:	8b 45 0c             	mov    0xc(%ebp),%eax
801039f7:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
801039fb:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801039fe:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80103a02:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80103a06:	ee                   	out    %al,(%dx)
}
80103a07:	90                   	nop
80103a08:	c9                   	leave
80103a09:	c3                   	ret

80103a0a <picinit>:
#define IO_PIC2         0xA0    // Slave (IRQs 8-15)

// Don't use the 8259A interrupt controllers.  Xv6 assumes SMP hardware.
void
picinit(void)
{
80103a0a:	55                   	push   %ebp
80103a0b:	89 e5                	mov    %esp,%ebp
  // mask all interrupts
  outb(IO_PIC1+1, 0xFF);
80103a0d:	68 ff 00 00 00       	push   $0xff
80103a12:	6a 21                	push   $0x21
80103a14:	e8 d2 ff ff ff       	call   801039eb <outb>
80103a19:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, 0xFF);
80103a1c:	68 ff 00 00 00       	push   $0xff
80103a21:	68 a1 00 00 00       	push   $0xa1
80103a26:	e8 c0 ff ff ff       	call   801039eb <outb>
80103a2b:	83 c4 08             	add    $0x8,%esp
}
80103a2e:	90                   	nop
80103a2f:	c9                   	leave
80103a30:	c3                   	ret

80103a31 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
80103a31:	55                   	push   %ebp
80103a32:	89 e5                	mov    %esp,%ebp
80103a34:	83 ec 18             	sub    $0x18,%esp
  struct pipe *p;

  p = 0;
80103a37:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  *f0 = *f1 = 0;
80103a3e:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a41:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
80103a47:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a4a:	8b 10                	mov    (%eax),%edx
80103a4c:	8b 45 08             	mov    0x8(%ebp),%eax
80103a4f:	89 10                	mov    %edx,(%eax)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
80103a51:	e8 91 d5 ff ff       	call   80100fe7 <filealloc>
80103a56:	8b 55 08             	mov    0x8(%ebp),%edx
80103a59:	89 02                	mov    %eax,(%edx)
80103a5b:	8b 45 08             	mov    0x8(%ebp),%eax
80103a5e:	8b 00                	mov    (%eax),%eax
80103a60:	85 c0                	test   %eax,%eax
80103a62:	0f 84 c8 00 00 00    	je     80103b30 <pipealloc+0xff>
80103a68:	e8 7a d5 ff ff       	call   80100fe7 <filealloc>
80103a6d:	8b 55 0c             	mov    0xc(%ebp),%edx
80103a70:	89 02                	mov    %eax,(%edx)
80103a72:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a75:	8b 00                	mov    (%eax),%eax
80103a77:	85 c0                	test   %eax,%eax
80103a79:	0f 84 b1 00 00 00    	je     80103b30 <pipealloc+0xff>
    goto bad;
  if((p = (struct pipe*)kalloc()) == 0)
80103a7f:	e8 e8 f1 ff ff       	call   80102c6c <kalloc>
80103a84:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103a87:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80103a8b:	0f 84 a2 00 00 00    	je     80103b33 <pipealloc+0x102>
    goto bad;
  p->readopen = 1;
80103a91:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103a94:	c7 80 3c 02 00 00 01 	movl   $0x1,0x23c(%eax)
80103a9b:	00 00 00 
  p->writeopen = 1;
80103a9e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103aa1:	c7 80 40 02 00 00 01 	movl   $0x1,0x240(%eax)
80103aa8:	00 00 00 
  p->nwrite = 0;
80103aab:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103aae:	c7 80 38 02 00 00 00 	movl   $0x0,0x238(%eax)
80103ab5:	00 00 00 
  p->nread = 0;
80103ab8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103abb:	c7 80 34 02 00 00 00 	movl   $0x0,0x234(%eax)
80103ac2:	00 00 00 
  initlock(&p->lock, "pipe");
80103ac5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ac8:	83 ec 08             	sub    $0x8,%esp
80103acb:	68 91 a6 10 80       	push   $0x8010a691
80103ad0:	50                   	push   %eax
80103ad1:	e8 ca 10 00 00       	call   80104ba0 <initlock>
80103ad6:	83 c4 10             	add    $0x10,%esp
  (*f0)->type = FD_PIPE;
80103ad9:	8b 45 08             	mov    0x8(%ebp),%eax
80103adc:	8b 00                	mov    (%eax),%eax
80103ade:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f0)->readable = 1;
80103ae4:	8b 45 08             	mov    0x8(%ebp),%eax
80103ae7:	8b 00                	mov    (%eax),%eax
80103ae9:	c6 40 08 01          	movb   $0x1,0x8(%eax)
  (*f0)->writable = 0;
80103aed:	8b 45 08             	mov    0x8(%ebp),%eax
80103af0:	8b 00                	mov    (%eax),%eax
80103af2:	c6 40 09 00          	movb   $0x0,0x9(%eax)
  (*f0)->pipe = p;
80103af6:	8b 45 08             	mov    0x8(%ebp),%eax
80103af9:	8b 00                	mov    (%eax),%eax
80103afb:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103afe:	89 50 0c             	mov    %edx,0xc(%eax)
  (*f1)->type = FD_PIPE;
80103b01:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b04:	8b 00                	mov    (%eax),%eax
80103b06:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f1)->readable = 0;
80103b0c:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b0f:	8b 00                	mov    (%eax),%eax
80103b11:	c6 40 08 00          	movb   $0x0,0x8(%eax)
  (*f1)->writable = 1;
80103b15:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b18:	8b 00                	mov    (%eax),%eax
80103b1a:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  (*f1)->pipe = p;
80103b1e:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b21:	8b 00                	mov    (%eax),%eax
80103b23:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103b26:	89 50 0c             	mov    %edx,0xc(%eax)
  return 0;
80103b29:	b8 00 00 00 00       	mov    $0x0,%eax
80103b2e:	eb 51                	jmp    80103b81 <pipealloc+0x150>
    goto bad;
80103b30:	90                   	nop
80103b31:	eb 01                	jmp    80103b34 <pipealloc+0x103>
    goto bad;
80103b33:	90                   	nop

//PAGEBREAK: 20
 bad:
  if(p)
80103b34:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80103b38:	74 0e                	je     80103b48 <pipealloc+0x117>
    kfree((char*)p);
80103b3a:	83 ec 0c             	sub    $0xc,%esp
80103b3d:	ff 75 f4             	push   -0xc(%ebp)
80103b40:	e8 8d f0 ff ff       	call   80102bd2 <kfree>
80103b45:	83 c4 10             	add    $0x10,%esp
  if(*f0)
80103b48:	8b 45 08             	mov    0x8(%ebp),%eax
80103b4b:	8b 00                	mov    (%eax),%eax
80103b4d:	85 c0                	test   %eax,%eax
80103b4f:	74 11                	je     80103b62 <pipealloc+0x131>
    fileclose(*f0);
80103b51:	8b 45 08             	mov    0x8(%ebp),%eax
80103b54:	8b 00                	mov    (%eax),%eax
80103b56:	83 ec 0c             	sub    $0xc,%esp
80103b59:	50                   	push   %eax
80103b5a:	e8 46 d5 ff ff       	call   801010a5 <fileclose>
80103b5f:	83 c4 10             	add    $0x10,%esp
  if(*f1)
80103b62:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b65:	8b 00                	mov    (%eax),%eax
80103b67:	85 c0                	test   %eax,%eax
80103b69:	74 11                	je     80103b7c <pipealloc+0x14b>
    fileclose(*f1);
80103b6b:	8b 45 0c             	mov    0xc(%ebp),%eax
80103b6e:	8b 00                	mov    (%eax),%eax
80103b70:	83 ec 0c             	sub    $0xc,%esp
80103b73:	50                   	push   %eax
80103b74:	e8 2c d5 ff ff       	call   801010a5 <fileclose>
80103b79:	83 c4 10             	add    $0x10,%esp
  return -1;
80103b7c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80103b81:	c9                   	leave
80103b82:	c3                   	ret

80103b83 <pipeclose>:

void
pipeclose(struct pipe *p, int writable)
{
80103b83:	55                   	push   %ebp
80103b84:	89 e5                	mov    %esp,%ebp
80103b86:	83 ec 08             	sub    $0x8,%esp
  acquire(&p->lock);
80103b89:	8b 45 08             	mov    0x8(%ebp),%eax
80103b8c:	83 ec 0c             	sub    $0xc,%esp
80103b8f:	50                   	push   %eax
80103b90:	e8 2d 10 00 00       	call   80104bc2 <acquire>
80103b95:	83 c4 10             	add    $0x10,%esp
  if(writable){
80103b98:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80103b9c:	74 23                	je     80103bc1 <pipeclose+0x3e>
    p->writeopen = 0;
80103b9e:	8b 45 08             	mov    0x8(%ebp),%eax
80103ba1:	c7 80 40 02 00 00 00 	movl   $0x0,0x240(%eax)
80103ba8:	00 00 00 
    wakeup(&p->nread);
80103bab:	8b 45 08             	mov    0x8(%ebp),%eax
80103bae:	05 34 02 00 00       	add    $0x234,%eax
80103bb3:	83 ec 0c             	sub    $0xc,%esp
80103bb6:	50                   	push   %eax
80103bb7:	e8 c8 0c 00 00       	call   80104884 <wakeup>
80103bbc:	83 c4 10             	add    $0x10,%esp
80103bbf:	eb 21                	jmp    80103be2 <pipeclose+0x5f>
  } else {
    p->readopen = 0;
80103bc1:	8b 45 08             	mov    0x8(%ebp),%eax
80103bc4:	c7 80 3c 02 00 00 00 	movl   $0x0,0x23c(%eax)
80103bcb:	00 00 00 
    wakeup(&p->nwrite);
80103bce:	8b 45 08             	mov    0x8(%ebp),%eax
80103bd1:	05 38 02 00 00       	add    $0x238,%eax
80103bd6:	83 ec 0c             	sub    $0xc,%esp
80103bd9:	50                   	push   %eax
80103bda:	e8 a5 0c 00 00       	call   80104884 <wakeup>
80103bdf:	83 c4 10             	add    $0x10,%esp
  }
  if(p->readopen == 0 && p->writeopen == 0){
80103be2:	8b 45 08             	mov    0x8(%ebp),%eax
80103be5:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
80103beb:	85 c0                	test   %eax,%eax
80103bed:	75 2c                	jne    80103c1b <pipeclose+0x98>
80103bef:	8b 45 08             	mov    0x8(%ebp),%eax
80103bf2:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
80103bf8:	85 c0                	test   %eax,%eax
80103bfa:	75 1f                	jne    80103c1b <pipeclose+0x98>
    release(&p->lock);
80103bfc:	8b 45 08             	mov    0x8(%ebp),%eax
80103bff:	83 ec 0c             	sub    $0xc,%esp
80103c02:	50                   	push   %eax
80103c03:	e8 28 10 00 00       	call   80104c30 <release>
80103c08:	83 c4 10             	add    $0x10,%esp
    kfree((char*)p);
80103c0b:	83 ec 0c             	sub    $0xc,%esp
80103c0e:	ff 75 08             	push   0x8(%ebp)
80103c11:	e8 bc ef ff ff       	call   80102bd2 <kfree>
80103c16:	83 c4 10             	add    $0x10,%esp
80103c19:	eb 10                	jmp    80103c2b <pipeclose+0xa8>
  } else
    release(&p->lock);
80103c1b:	8b 45 08             	mov    0x8(%ebp),%eax
80103c1e:	83 ec 0c             	sub    $0xc,%esp
80103c21:	50                   	push   %eax
80103c22:	e8 09 10 00 00       	call   80104c30 <release>
80103c27:	83 c4 10             	add    $0x10,%esp
}
80103c2a:	90                   	nop
80103c2b:	90                   	nop
80103c2c:	c9                   	leave
80103c2d:	c3                   	ret

80103c2e <pipewrite>:

//PAGEBREAK: 40
int
pipewrite(struct pipe *p, char *addr, int n)
{
80103c2e:	55                   	push   %ebp
80103c2f:	89 e5                	mov    %esp,%ebp
80103c31:	53                   	push   %ebx
80103c32:	83 ec 14             	sub    $0x14,%esp
  int i;

  acquire(&p->lock);
80103c35:	8b 45 08             	mov    0x8(%ebp),%eax
80103c38:	83 ec 0c             	sub    $0xc,%esp
80103c3b:	50                   	push   %eax
80103c3c:	e8 81 0f 00 00       	call   80104bc2 <acquire>
80103c41:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++){
80103c44:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103c4b:	e9 ad 00 00 00       	jmp    80103cfd <pipewrite+0xcf>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
      if(p->readopen == 0 || myproc()->killed){
80103c50:	8b 45 08             	mov    0x8(%ebp),%eax
80103c53:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
80103c59:	85 c0                	test   %eax,%eax
80103c5b:	74 0c                	je     80103c69 <pipewrite+0x3b>
80103c5d:	e8 92 02 00 00       	call   80103ef4 <myproc>
80103c62:	8b 40 24             	mov    0x24(%eax),%eax
80103c65:	85 c0                	test   %eax,%eax
80103c67:	74 19                	je     80103c82 <pipewrite+0x54>
        release(&p->lock);
80103c69:	8b 45 08             	mov    0x8(%ebp),%eax
80103c6c:	83 ec 0c             	sub    $0xc,%esp
80103c6f:	50                   	push   %eax
80103c70:	e8 bb 0f 00 00       	call   80104c30 <release>
80103c75:	83 c4 10             	add    $0x10,%esp
        return -1;
80103c78:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103c7d:	e9 a9 00 00 00       	jmp    80103d2b <pipewrite+0xfd>
      }
      wakeup(&p->nread);
80103c82:	8b 45 08             	mov    0x8(%ebp),%eax
80103c85:	05 34 02 00 00       	add    $0x234,%eax
80103c8a:	83 ec 0c             	sub    $0xc,%esp
80103c8d:	50                   	push   %eax
80103c8e:	e8 f1 0b 00 00       	call   80104884 <wakeup>
80103c93:	83 c4 10             	add    $0x10,%esp
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80103c96:	8b 45 08             	mov    0x8(%ebp),%eax
80103c99:	8b 55 08             	mov    0x8(%ebp),%edx
80103c9c:	81 c2 38 02 00 00    	add    $0x238,%edx
80103ca2:	83 ec 08             	sub    $0x8,%esp
80103ca5:	50                   	push   %eax
80103ca6:	52                   	push   %edx
80103ca7:	e8 f1 0a 00 00       	call   8010479d <sleep>
80103cac:	83 c4 10             	add    $0x10,%esp
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
80103caf:	8b 45 08             	mov    0x8(%ebp),%eax
80103cb2:	8b 90 38 02 00 00    	mov    0x238(%eax),%edx
80103cb8:	8b 45 08             	mov    0x8(%ebp),%eax
80103cbb:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
80103cc1:	05 00 02 00 00       	add    $0x200,%eax
80103cc6:	39 c2                	cmp    %eax,%edx
80103cc8:	74 86                	je     80103c50 <pipewrite+0x22>
    }
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
80103cca:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103ccd:	8b 45 0c             	mov    0xc(%ebp),%eax
80103cd0:	8d 1c 02             	lea    (%edx,%eax,1),%ebx
80103cd3:	8b 45 08             	mov    0x8(%ebp),%eax
80103cd6:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80103cdc:	8d 48 01             	lea    0x1(%eax),%ecx
80103cdf:	8b 55 08             	mov    0x8(%ebp),%edx
80103ce2:	89 8a 38 02 00 00    	mov    %ecx,0x238(%edx)
80103ce8:	25 ff 01 00 00       	and    $0x1ff,%eax
80103ced:	89 c1                	mov    %eax,%ecx
80103cef:	0f b6 13             	movzbl (%ebx),%edx
80103cf2:	8b 45 08             	mov    0x8(%ebp),%eax
80103cf5:	88 54 08 34          	mov    %dl,0x34(%eax,%ecx,1)
  for(i = 0; i < n; i++){
80103cf9:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103cfd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d00:	3b 45 10             	cmp    0x10(%ebp),%eax
80103d03:	7c aa                	jl     80103caf <pipewrite+0x81>
  }
  wakeup(&p->nread);  //DOC: pipewrite-wakeup1
80103d05:	8b 45 08             	mov    0x8(%ebp),%eax
80103d08:	05 34 02 00 00       	add    $0x234,%eax
80103d0d:	83 ec 0c             	sub    $0xc,%esp
80103d10:	50                   	push   %eax
80103d11:	e8 6e 0b 00 00       	call   80104884 <wakeup>
80103d16:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80103d19:	8b 45 08             	mov    0x8(%ebp),%eax
80103d1c:	83 ec 0c             	sub    $0xc,%esp
80103d1f:	50                   	push   %eax
80103d20:	e8 0b 0f 00 00       	call   80104c30 <release>
80103d25:	83 c4 10             	add    $0x10,%esp
  return n;
80103d28:	8b 45 10             	mov    0x10(%ebp),%eax
}
80103d2b:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80103d2e:	c9                   	leave
80103d2f:	c3                   	ret

80103d30 <piperead>:

int
piperead(struct pipe *p, char *addr, int n)
{
80103d30:	55                   	push   %ebp
80103d31:	89 e5                	mov    %esp,%ebp
80103d33:	83 ec 18             	sub    $0x18,%esp
  int i;

  acquire(&p->lock);
80103d36:	8b 45 08             	mov    0x8(%ebp),%eax
80103d39:	83 ec 0c             	sub    $0xc,%esp
80103d3c:	50                   	push   %eax
80103d3d:	e8 80 0e 00 00       	call   80104bc2 <acquire>
80103d42:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80103d45:	eb 3e                	jmp    80103d85 <piperead+0x55>
    if(myproc()->killed){
80103d47:	e8 a8 01 00 00       	call   80103ef4 <myproc>
80103d4c:	8b 40 24             	mov    0x24(%eax),%eax
80103d4f:	85 c0                	test   %eax,%eax
80103d51:	74 19                	je     80103d6c <piperead+0x3c>
      release(&p->lock);
80103d53:	8b 45 08             	mov    0x8(%ebp),%eax
80103d56:	83 ec 0c             	sub    $0xc,%esp
80103d59:	50                   	push   %eax
80103d5a:	e8 d1 0e 00 00       	call   80104c30 <release>
80103d5f:	83 c4 10             	add    $0x10,%esp
      return -1;
80103d62:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103d67:	e9 be 00 00 00       	jmp    80103e2a <piperead+0xfa>
    }
    sleep(&p->nread, &p->lock); //DOC: piperead-sleep
80103d6c:	8b 45 08             	mov    0x8(%ebp),%eax
80103d6f:	8b 55 08             	mov    0x8(%ebp),%edx
80103d72:	81 c2 34 02 00 00    	add    $0x234,%edx
80103d78:	83 ec 08             	sub    $0x8,%esp
80103d7b:	50                   	push   %eax
80103d7c:	52                   	push   %edx
80103d7d:	e8 1b 0a 00 00       	call   8010479d <sleep>
80103d82:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80103d85:	8b 45 08             	mov    0x8(%ebp),%eax
80103d88:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
80103d8e:	8b 45 08             	mov    0x8(%ebp),%eax
80103d91:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80103d97:	39 c2                	cmp    %eax,%edx
80103d99:	75 0d                	jne    80103da8 <piperead+0x78>
80103d9b:	8b 45 08             	mov    0x8(%ebp),%eax
80103d9e:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
80103da4:	85 c0                	test   %eax,%eax
80103da6:	75 9f                	jne    80103d47 <piperead+0x17>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
80103da8:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103daf:	eb 48                	jmp    80103df9 <piperead+0xc9>
    if(p->nread == p->nwrite)
80103db1:	8b 45 08             	mov    0x8(%ebp),%eax
80103db4:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
80103dba:	8b 45 08             	mov    0x8(%ebp),%eax
80103dbd:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80103dc3:	39 c2                	cmp    %eax,%edx
80103dc5:	74 3c                	je     80103e03 <piperead+0xd3>
      break;
    addr[i] = p->data[p->nread++ % PIPESIZE];
80103dc7:	8b 45 08             	mov    0x8(%ebp),%eax
80103dca:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
80103dd0:	8d 48 01             	lea    0x1(%eax),%ecx
80103dd3:	8b 55 08             	mov    0x8(%ebp),%edx
80103dd6:	89 8a 34 02 00 00    	mov    %ecx,0x234(%edx)
80103ddc:	25 ff 01 00 00       	and    $0x1ff,%eax
80103de1:	89 c1                	mov    %eax,%ecx
80103de3:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103de6:	8b 45 0c             	mov    0xc(%ebp),%eax
80103de9:	01 c2                	add    %eax,%edx
80103deb:	8b 45 08             	mov    0x8(%ebp),%eax
80103dee:	0f b6 44 08 34       	movzbl 0x34(%eax,%ecx,1),%eax
80103df3:	88 02                	mov    %al,(%edx)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
80103df5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103df9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103dfc:	3b 45 10             	cmp    0x10(%ebp),%eax
80103dff:	7c b0                	jl     80103db1 <piperead+0x81>
80103e01:	eb 01                	jmp    80103e04 <piperead+0xd4>
      break;
80103e03:	90                   	nop
  }
  wakeup(&p->nwrite);  //DOC: piperead-wakeup
80103e04:	8b 45 08             	mov    0x8(%ebp),%eax
80103e07:	05 38 02 00 00       	add    $0x238,%eax
80103e0c:	83 ec 0c             	sub    $0xc,%esp
80103e0f:	50                   	push   %eax
80103e10:	e8 6f 0a 00 00       	call   80104884 <wakeup>
80103e15:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80103e18:	8b 45 08             	mov    0x8(%ebp),%eax
80103e1b:	83 ec 0c             	sub    $0xc,%esp
80103e1e:	50                   	push   %eax
80103e1f:	e8 0c 0e 00 00       	call   80104c30 <release>
80103e24:	83 c4 10             	add    $0x10,%esp
  return i;
80103e27:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80103e2a:	c9                   	leave
80103e2b:	c3                   	ret

80103e2c <readeflags>:
{
80103e2c:	55                   	push   %ebp
80103e2d:	89 e5                	mov    %esp,%ebp
80103e2f:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80103e32:	9c                   	pushf
80103e33:	58                   	pop    %eax
80103e34:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80103e37:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80103e3a:	c9                   	leave
80103e3b:	c3                   	ret

80103e3c <sti>:
{
80103e3c:	55                   	push   %ebp
80103e3d:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80103e3f:	fb                   	sti
}
80103e40:	90                   	nop
80103e41:	5d                   	pop    %ebp
80103e42:	c3                   	ret

80103e43 <pinit>:

static void wakeup1(void *chan);

void
pinit(void)
{
80103e43:	55                   	push   %ebp
80103e44:	89 e5                	mov    %esp,%ebp
80103e46:	83 ec 08             	sub    $0x8,%esp
  initlock(&ptable.lock, "ptable");
80103e49:	83 ec 08             	sub    $0x8,%esp
80103e4c:	68 98 a6 10 80       	push   $0x8010a698
80103e51:	68 40 72 11 80       	push   $0x80117240
80103e56:	e8 45 0d 00 00       	call   80104ba0 <initlock>
80103e5b:	83 c4 10             	add    $0x10,%esp
}
80103e5e:	90                   	nop
80103e5f:	c9                   	leave
80103e60:	c3                   	ret

80103e61 <cpuid>:

// Must be called with interrupts disabled
int
cpuid() {
80103e61:	55                   	push   %ebp
80103e62:	89 e5                	mov    %esp,%ebp
80103e64:	83 ec 08             	sub    $0x8,%esp
  return mycpu()-cpus;
80103e67:	e8 10 00 00 00       	call   80103e7c <mycpu>
80103e6c:	2d c0 9a 11 80       	sub    $0x80119ac0,%eax
80103e71:	c1 f8 04             	sar    $0x4,%eax
80103e74:	69 c0 a3 8b 2e ba    	imul   $0xba2e8ba3,%eax,%eax
}
80103e7a:	c9                   	leave
80103e7b:	c3                   	ret

80103e7c <mycpu>:

// Must be called with interrupts disabled to avoid the caller being
// rescheduled between reading lapicid and running through the loop.
struct cpu*
mycpu(void)
{
80103e7c:	55                   	push   %ebp
80103e7d:	89 e5                	mov    %esp,%ebp
80103e7f:	83 ec 18             	sub    $0x18,%esp
  int apicid, i;
  
  if(readeflags()&FL_IF){
80103e82:	e8 a5 ff ff ff       	call   80103e2c <readeflags>
80103e87:	25 00 02 00 00       	and    $0x200,%eax
80103e8c:	85 c0                	test   %eax,%eax
80103e8e:	74 0d                	je     80103e9d <mycpu+0x21>
    panic("mycpu called with interrupts enabled\n");
80103e90:	83 ec 0c             	sub    $0xc,%esp
80103e93:	68 a0 a6 10 80       	push   $0x8010a6a0
80103e98:	e8 0c c7 ff ff       	call   801005a9 <panic>
  }

  apicid = lapicid();
80103e9d:	e8 1e f1 ff ff       	call   80102fc0 <lapicid>
80103ea2:	89 45 f0             	mov    %eax,-0x10(%ebp)
  // APIC IDs are not guaranteed to be contiguous. Maybe we should have
  // a reverse map, or reserve a register to store &cpus[i].
  for (i = 0; i < ncpu; ++i) {
80103ea5:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103eac:	eb 2d                	jmp    80103edb <mycpu+0x5f>
    if (cpus[i].apicid == apicid){
80103eae:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103eb1:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
80103eb7:	05 c0 9a 11 80       	add    $0x80119ac0,%eax
80103ebc:	0f b6 00             	movzbl (%eax),%eax
80103ebf:	0f b6 c0             	movzbl %al,%eax
80103ec2:	39 45 f0             	cmp    %eax,-0x10(%ebp)
80103ec5:	75 10                	jne    80103ed7 <mycpu+0x5b>
      return &cpus[i];
80103ec7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103eca:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
80103ed0:	05 c0 9a 11 80       	add    $0x80119ac0,%eax
80103ed5:	eb 1b                	jmp    80103ef2 <mycpu+0x76>
  for (i = 0; i < ncpu; ++i) {
80103ed7:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103edb:	a1 80 9d 11 80       	mov    0x80119d80,%eax
80103ee0:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103ee3:	7c c9                	jl     80103eae <mycpu+0x32>
    }
  }
  panic("unknown apicid\n");
80103ee5:	83 ec 0c             	sub    $0xc,%esp
80103ee8:	68 c6 a6 10 80       	push   $0x8010a6c6
80103eed:	e8 b7 c6 ff ff       	call   801005a9 <panic>
}
80103ef2:	c9                   	leave
80103ef3:	c3                   	ret

80103ef4 <myproc>:

// Disable interrupts so that we are not rescheduled
// while reading proc from the cpu structure
struct proc*
myproc(void) {
80103ef4:	55                   	push   %ebp
80103ef5:	89 e5                	mov    %esp,%ebp
80103ef7:	83 ec 18             	sub    $0x18,%esp
  struct cpu *c;
  struct proc *p;
  pushcli();
80103efa:	e8 2e 0e 00 00       	call   80104d2d <pushcli>
  c = mycpu();
80103eff:	e8 78 ff ff ff       	call   80103e7c <mycpu>
80103f04:	89 45 f4             	mov    %eax,-0xc(%ebp)
  p = c->proc;
80103f07:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f0a:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80103f10:	89 45 f0             	mov    %eax,-0x10(%ebp)
  popcli();
80103f13:	e8 62 0e 00 00       	call   80104d7a <popcli>
  return p;
80103f18:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80103f1b:	c9                   	leave
80103f1c:	c3                   	ret

80103f1d <allocproc>:
// If found, change state to EMBRYO and initialize
// state required to run in the kernel.
// Otherwise return 0.
static struct proc*
allocproc(void)
{
80103f1d:	55                   	push   %ebp
80103f1e:	89 e5                	mov    %esp,%ebp
80103f20:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  char *sp;

  acquire(&ptable.lock);
80103f23:	83 ec 0c             	sub    $0xc,%esp
80103f26:	68 40 72 11 80       	push   $0x80117240
80103f2b:	e8 92 0c 00 00       	call   80104bc2 <acquire>
80103f30:	83 c4 10             	add    $0x10,%esp

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80103f33:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
80103f3a:	eb 0e                	jmp    80103f4a <allocproc+0x2d>
    if(p->state == UNUSED){
80103f3c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f3f:	8b 40 0c             	mov    0xc(%eax),%eax
80103f42:	85 c0                	test   %eax,%eax
80103f44:	74 27                	je     80103f6d <allocproc+0x50>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80103f46:	83 6d f4 80          	subl   $0xffffff80,-0xc(%ebp)
80103f4a:	81 7d f4 74 92 11 80 	cmpl   $0x80119274,-0xc(%ebp)
80103f51:	72 e9                	jb     80103f3c <allocproc+0x1f>
      goto found;
    }

  release(&ptable.lock);
80103f53:	83 ec 0c             	sub    $0xc,%esp
80103f56:	68 40 72 11 80       	push   $0x80117240
80103f5b:	e8 d0 0c 00 00       	call   80104c30 <release>
80103f60:	83 c4 10             	add    $0x10,%esp
  return 0;
80103f63:	b8 00 00 00 00       	mov    $0x0,%eax
80103f68:	e9 b2 00 00 00       	jmp    8010401f <allocproc+0x102>
      goto found;
80103f6d:	90                   	nop

found:
  p->state = EMBRYO;
80103f6e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f71:	c7 40 0c 01 00 00 00 	movl   $0x1,0xc(%eax)
  p->pid = nextpid++;
80103f78:	a1 00 f0 10 80       	mov    0x8010f000,%eax
80103f7d:	8d 50 01             	lea    0x1(%eax),%edx
80103f80:	89 15 00 f0 10 80    	mov    %edx,0x8010f000
80103f86:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103f89:	89 42 10             	mov    %eax,0x10(%edx)

  release(&ptable.lock);
80103f8c:	83 ec 0c             	sub    $0xc,%esp
80103f8f:	68 40 72 11 80       	push   $0x80117240
80103f94:	e8 97 0c 00 00       	call   80104c30 <release>
80103f99:	83 c4 10             	add    $0x10,%esp


  // Allocate kernel stack.
  if((p->kstack = kalloc()) == 0){
80103f9c:	e8 cb ec ff ff       	call   80102c6c <kalloc>
80103fa1:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103fa4:	89 42 08             	mov    %eax,0x8(%edx)
80103fa7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103faa:	8b 40 08             	mov    0x8(%eax),%eax
80103fad:	85 c0                	test   %eax,%eax
80103faf:	75 11                	jne    80103fc2 <allocproc+0xa5>
    p->state = UNUSED;
80103fb1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fb4:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return 0;
80103fbb:	b8 00 00 00 00       	mov    $0x0,%eax
80103fc0:	eb 5d                	jmp    8010401f <allocproc+0x102>
  }
  sp = p->kstack + KSTACKSIZE;
80103fc2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fc5:	8b 40 08             	mov    0x8(%eax),%eax
80103fc8:	05 00 10 00 00       	add    $0x1000,%eax
80103fcd:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // Leave room for trap frame.
  sp -= sizeof *p->tf;
80103fd0:	83 6d f0 4c          	subl   $0x4c,-0x10(%ebp)
  p->tf = (struct trapframe*)sp;
80103fd4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fd7:	8b 55 f0             	mov    -0x10(%ebp),%edx
80103fda:	89 50 18             	mov    %edx,0x18(%eax)

  // Set up new context to start executing at forkret,
  // which returns to trapret.
  sp -= 4;
80103fdd:	83 6d f0 04          	subl   $0x4,-0x10(%ebp)
  *(uint*)sp = (uint)trapret;
80103fe1:	ba 07 62 10 80       	mov    $0x80106207,%edx
80103fe6:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103fe9:	89 10                	mov    %edx,(%eax)

  sp -= sizeof *p->context;
80103feb:	83 6d f0 14          	subl   $0x14,-0x10(%ebp)
  p->context = (struct context*)sp;
80103fef:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ff2:	8b 55 f0             	mov    -0x10(%ebp),%edx
80103ff5:	89 50 1c             	mov    %edx,0x1c(%eax)
  memset(p->context, 0, sizeof *p->context);
80103ff8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ffb:	8b 40 1c             	mov    0x1c(%eax),%eax
80103ffe:	83 ec 04             	sub    $0x4,%esp
80104001:	6a 14                	push   $0x14
80104003:	6a 00                	push   $0x0
80104005:	50                   	push   %eax
80104006:	e8 2d 0e 00 00       	call   80104e38 <memset>
8010400b:	83 c4 10             	add    $0x10,%esp
  p->context->eip = (uint)forkret;
8010400e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104011:	8b 40 1c             	mov    0x1c(%eax),%eax
80104014:	ba 57 47 10 80       	mov    $0x80104757,%edx
80104019:	89 50 10             	mov    %edx,0x10(%eax)

  return p;
8010401c:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010401f:	c9                   	leave
80104020:	c3                   	ret

80104021 <userinit>:

//PAGEBREAK: 32
// Set up first user process.
void
userinit(void)
{
80104021:	55                   	push   %ebp
80104022:	89 e5                	mov    %esp,%ebp
80104024:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  extern char _binary_initcode_start[], _binary_initcode_size[];

  p = allocproc();
80104027:	e8 f1 fe ff ff       	call   80103f1d <allocproc>
8010402c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  initproc = p;
8010402f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104032:	a3 74 92 11 80       	mov    %eax,0x80119274
  if((p->pgdir = setupkvm()) == 0){
80104037:	e8 6e 37 00 00       	call   801077aa <setupkvm>
8010403c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010403f:	89 42 04             	mov    %eax,0x4(%edx)
80104042:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104045:	8b 40 04             	mov    0x4(%eax),%eax
80104048:	85 c0                	test   %eax,%eax
8010404a:	75 0d                	jne    80104059 <userinit+0x38>
    panic("userinit: out of memory?");
8010404c:	83 ec 0c             	sub    $0xc,%esp
8010404f:	68 d6 a6 10 80       	push   $0x8010a6d6
80104054:	e8 50 c5 ff ff       	call   801005a9 <panic>
  }
  inituvm(p->pgdir, _binary_initcode_start, (int)_binary_initcode_size);
80104059:	ba 2c 00 00 00       	mov    $0x2c,%edx
8010405e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104061:	8b 40 04             	mov    0x4(%eax),%eax
80104064:	83 ec 04             	sub    $0x4,%esp
80104067:	52                   	push   %edx
80104068:	68 ec f4 10 80       	push   $0x8010f4ec
8010406d:	50                   	push   %eax
8010406e:	e8 f4 39 00 00       	call   80107a67 <inituvm>
80104073:	83 c4 10             	add    $0x10,%esp
  p->sz = PGSIZE;
80104076:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104079:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  memset(p->tf, 0, sizeof(*p->tf));
8010407f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104082:	8b 40 18             	mov    0x18(%eax),%eax
80104085:	83 ec 04             	sub    $0x4,%esp
80104088:	6a 4c                	push   $0x4c
8010408a:	6a 00                	push   $0x0
8010408c:	50                   	push   %eax
8010408d:	e8 a6 0d 00 00       	call   80104e38 <memset>
80104092:	83 c4 10             	add    $0x10,%esp
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
80104095:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104098:	8b 40 18             	mov    0x18(%eax),%eax
8010409b:	66 c7 40 3c 1b 00    	movw   $0x1b,0x3c(%eax)
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801040a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040a4:	8b 40 18             	mov    0x18(%eax),%eax
801040a7:	66 c7 40 2c 23 00    	movw   $0x23,0x2c(%eax)
  p->tf->es = p->tf->ds;
801040ad:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040b0:	8b 50 18             	mov    0x18(%eax),%edx
801040b3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040b6:	8b 40 18             	mov    0x18(%eax),%eax
801040b9:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
801040bd:	66 89 50 28          	mov    %dx,0x28(%eax)
  p->tf->ss = p->tf->ds;
801040c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040c4:	8b 50 18             	mov    0x18(%eax),%edx
801040c7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040ca:	8b 40 18             	mov    0x18(%eax),%eax
801040cd:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
801040d1:	66 89 50 48          	mov    %dx,0x48(%eax)
  p->tf->eflags = FL_IF;
801040d5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040d8:	8b 40 18             	mov    0x18(%eax),%eax
801040db:	c7 40 40 00 02 00 00 	movl   $0x200,0x40(%eax)
  p->tf->esp = PGSIZE;
801040e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040e5:	8b 40 18             	mov    0x18(%eax),%eax
801040e8:	c7 40 44 00 10 00 00 	movl   $0x1000,0x44(%eax)
  p->tf->eip = 0;  // beginning of initcode.S
801040ef:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040f2:	8b 40 18             	mov    0x18(%eax),%eax
801040f5:	c7 40 38 00 00 00 00 	movl   $0x0,0x38(%eax)

  safestrcpy(p->name, "initcode", sizeof(p->name));
801040fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801040ff:	83 c0 6c             	add    $0x6c,%eax
80104102:	83 ec 04             	sub    $0x4,%esp
80104105:	6a 10                	push   $0x10
80104107:	68 ef a6 10 80       	push   $0x8010a6ef
8010410c:	50                   	push   %eax
8010410d:	e8 29 0f 00 00       	call   8010503b <safestrcpy>
80104112:	83 c4 10             	add    $0x10,%esp
  p->cwd = namei("/");
80104115:	83 ec 0c             	sub    $0xc,%esp
80104118:	68 f8 a6 10 80       	push   $0x8010a6f8
8010411d:	e8 03 e4 ff ff       	call   80102525 <namei>
80104122:	83 c4 10             	add    $0x10,%esp
80104125:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104128:	89 42 68             	mov    %eax,0x68(%edx)

  // this assignment to p->state lets other cores
  // run this process. the acquire forces the above
  // writes to be visible, and the lock is also needed
  // because the assignment might not be atomic.
  acquire(&ptable.lock);
8010412b:	83 ec 0c             	sub    $0xc,%esp
8010412e:	68 40 72 11 80       	push   $0x80117240
80104133:	e8 8a 0a 00 00       	call   80104bc2 <acquire>
80104138:	83 c4 10             	add    $0x10,%esp

  p->state = RUNNABLE;
8010413b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010413e:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)

  release(&ptable.lock);
80104145:	83 ec 0c             	sub    $0xc,%esp
80104148:	68 40 72 11 80       	push   $0x80117240
8010414d:	e8 de 0a 00 00       	call   80104c30 <release>
80104152:	83 c4 10             	add    $0x10,%esp
}
80104155:	90                   	nop
80104156:	c9                   	leave
80104157:	c3                   	ret

80104158 <growproc>:

// Grow current process's memory by n bytes.
// Return 0 on success, -1 on failure.
int
growproc(int n)
{
80104158:	55                   	push   %ebp
80104159:	89 e5                	mov    %esp,%ebp
8010415b:	83 ec 18             	sub    $0x18,%esp
  uint sz;
  struct proc *curproc = myproc();
8010415e:	e8 91 fd ff ff       	call   80103ef4 <myproc>
80104163:	89 45 f0             	mov    %eax,-0x10(%ebp)

  sz = curproc->sz;
80104166:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104169:	8b 00                	mov    (%eax),%eax
8010416b:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(n > 0){
8010416e:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80104172:	7e 2e                	jle    801041a2 <growproc+0x4a>
    if((sz = allocuvm(curproc->pgdir, sz, sz + n)) == 0)
80104174:	8b 55 08             	mov    0x8(%ebp),%edx
80104177:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010417a:	01 c2                	add    %eax,%edx
8010417c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010417f:	8b 40 04             	mov    0x4(%eax),%eax
80104182:	83 ec 04             	sub    $0x4,%esp
80104185:	52                   	push   %edx
80104186:	ff 75 f4             	push   -0xc(%ebp)
80104189:	50                   	push   %eax
8010418a:	e8 15 3a 00 00       	call   80107ba4 <allocuvm>
8010418f:	83 c4 10             	add    $0x10,%esp
80104192:	89 45 f4             	mov    %eax,-0xc(%ebp)
80104195:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80104199:	75 3b                	jne    801041d6 <growproc+0x7e>
      return -1;
8010419b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801041a0:	eb 4f                	jmp    801041f1 <growproc+0x99>
  } else if(n < 0){
801041a2:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801041a6:	79 2e                	jns    801041d6 <growproc+0x7e>
    if((sz = deallocuvm(curproc->pgdir, sz, sz + n)) == 0)
801041a8:	8b 55 08             	mov    0x8(%ebp),%edx
801041ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801041ae:	01 c2                	add    %eax,%edx
801041b0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041b3:	8b 40 04             	mov    0x4(%eax),%eax
801041b6:	83 ec 04             	sub    $0x4,%esp
801041b9:	52                   	push   %edx
801041ba:	ff 75 f4             	push   -0xc(%ebp)
801041bd:	50                   	push   %eax
801041be:	e8 e6 3a 00 00       	call   80107ca9 <deallocuvm>
801041c3:	83 c4 10             	add    $0x10,%esp
801041c6:	89 45 f4             	mov    %eax,-0xc(%ebp)
801041c9:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801041cd:	75 07                	jne    801041d6 <growproc+0x7e>
      return -1;
801041cf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801041d4:	eb 1b                	jmp    801041f1 <growproc+0x99>
  }
  curproc->sz = sz;
801041d6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801041d9:	8b 55 f4             	mov    -0xc(%ebp),%edx
801041dc:	89 10                	mov    %edx,(%eax)
  switchuvm(curproc);
801041de:	83 ec 0c             	sub    $0xc,%esp
801041e1:	ff 75 f0             	push   -0x10(%ebp)
801041e4:	e8 df 36 00 00       	call   801078c8 <switchuvm>
801041e9:	83 c4 10             	add    $0x10,%esp
  return 0;
801041ec:	b8 00 00 00 00       	mov    $0x0,%eax
}
801041f1:	c9                   	leave
801041f2:	c3                   	ret

801041f3 <fork>:
// Create a new process copying p as the parent.
// Sets up stack to return as if from system call.
// Caller must set state of returned proc to RUNNABLE.
int
fork(void)
{
801041f3:	55                   	push   %ebp
801041f4:	89 e5                	mov    %esp,%ebp
801041f6:	57                   	push   %edi
801041f7:	56                   	push   %esi
801041f8:	53                   	push   %ebx
801041f9:	83 ec 1c             	sub    $0x1c,%esp
  int i, pid;
  struct proc *np;
  struct proc *curproc = myproc();
801041fc:	e8 f3 fc ff ff       	call   80103ef4 <myproc>
80104201:	89 45 e0             	mov    %eax,-0x20(%ebp)

  // Allocate process.
  if((np = allocproc()) == 0){
80104204:	e8 14 fd ff ff       	call   80103f1d <allocproc>
80104209:	89 45 dc             	mov    %eax,-0x24(%ebp)
8010420c:	83 7d dc 00          	cmpl   $0x0,-0x24(%ebp)
80104210:	75 0a                	jne    8010421c <fork+0x29>
    return -1;
80104212:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104217:	e9 48 01 00 00       	jmp    80104364 <fork+0x171>
  }

  // Copy process state from proc.
  if((np->pgdir = copyuvm(curproc->pgdir, curproc->sz)) == 0){
8010421c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010421f:	8b 10                	mov    (%eax),%edx
80104221:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104224:	8b 40 04             	mov    0x4(%eax),%eax
80104227:	83 ec 08             	sub    $0x8,%esp
8010422a:	52                   	push   %edx
8010422b:	50                   	push   %eax
8010422c:	e8 16 3c 00 00       	call   80107e47 <copyuvm>
80104231:	83 c4 10             	add    $0x10,%esp
80104234:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104237:	89 42 04             	mov    %eax,0x4(%edx)
8010423a:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010423d:	8b 40 04             	mov    0x4(%eax),%eax
80104240:	85 c0                	test   %eax,%eax
80104242:	75 30                	jne    80104274 <fork+0x81>
    kfree(np->kstack);
80104244:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104247:	8b 40 08             	mov    0x8(%eax),%eax
8010424a:	83 ec 0c             	sub    $0xc,%esp
8010424d:	50                   	push   %eax
8010424e:	e8 7f e9 ff ff       	call   80102bd2 <kfree>
80104253:	83 c4 10             	add    $0x10,%esp
    np->kstack = 0;
80104256:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104259:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
    np->state = UNUSED;
80104260:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104263:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return -1;
8010426a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010426f:	e9 f0 00 00 00       	jmp    80104364 <fork+0x171>
  }
  np->sz = curproc->sz;
80104274:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104277:	8b 10                	mov    (%eax),%edx
80104279:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010427c:	89 10                	mov    %edx,(%eax)
  np->parent = curproc;
8010427e:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104281:	8b 55 e0             	mov    -0x20(%ebp),%edx
80104284:	89 50 14             	mov    %edx,0x14(%eax)
  *np->tf = *curproc->tf;
80104287:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010428a:	8b 48 18             	mov    0x18(%eax),%ecx
8010428d:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104290:	8b 40 18             	mov    0x18(%eax),%eax
80104293:	89 c2                	mov    %eax,%edx
80104295:	89 cb                	mov    %ecx,%ebx
80104297:	b8 13 00 00 00       	mov    $0x13,%eax
8010429c:	89 d7                	mov    %edx,%edi
8010429e:	89 de                	mov    %ebx,%esi
801042a0:	89 c1                	mov    %eax,%ecx
801042a2:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)

  // Clear %eax so that fork returns 0 in the child.
  np->tf->eax = 0;
801042a4:	8b 45 dc             	mov    -0x24(%ebp),%eax
801042a7:	8b 40 18             	mov    0x18(%eax),%eax
801042aa:	c7 40 1c 00 00 00 00 	movl   $0x0,0x1c(%eax)

  for(i = 0; i < NOFILE; i++)
801042b1:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
801042b8:	eb 3b                	jmp    801042f5 <fork+0x102>
    if(curproc->ofile[i])
801042ba:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042bd:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801042c0:	83 c2 08             	add    $0x8,%edx
801042c3:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801042c7:	85 c0                	test   %eax,%eax
801042c9:	74 26                	je     801042f1 <fork+0xfe>
      np->ofile[i] = filedup(curproc->ofile[i]);
801042cb:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042ce:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801042d1:	83 c2 08             	add    $0x8,%edx
801042d4:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801042d8:	83 ec 0c             	sub    $0xc,%esp
801042db:	50                   	push   %eax
801042dc:	e8 73 cd ff ff       	call   80101054 <filedup>
801042e1:	83 c4 10             	add    $0x10,%esp
801042e4:	8b 55 dc             	mov    -0x24(%ebp),%edx
801042e7:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
801042ea:	83 c1 08             	add    $0x8,%ecx
801042ed:	89 44 8a 08          	mov    %eax,0x8(%edx,%ecx,4)
  for(i = 0; i < NOFILE; i++)
801042f1:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
801042f5:	83 7d e4 0f          	cmpl   $0xf,-0x1c(%ebp)
801042f9:	7e bf                	jle    801042ba <fork+0xc7>
  np->cwd = idup(curproc->cwd);
801042fb:	8b 45 e0             	mov    -0x20(%ebp),%eax
801042fe:	8b 40 68             	mov    0x68(%eax),%eax
80104301:	83 ec 0c             	sub    $0xc,%esp
80104304:	50                   	push   %eax
80104305:	e8 ae d6 ff ff       	call   801019b8 <idup>
8010430a:	83 c4 10             	add    $0x10,%esp
8010430d:	8b 55 dc             	mov    -0x24(%ebp),%edx
80104310:	89 42 68             	mov    %eax,0x68(%edx)

  safestrcpy(np->name, curproc->name, sizeof(curproc->name));
80104313:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104316:	8d 50 6c             	lea    0x6c(%eax),%edx
80104319:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010431c:	83 c0 6c             	add    $0x6c,%eax
8010431f:	83 ec 04             	sub    $0x4,%esp
80104322:	6a 10                	push   $0x10
80104324:	52                   	push   %edx
80104325:	50                   	push   %eax
80104326:	e8 10 0d 00 00       	call   8010503b <safestrcpy>
8010432b:	83 c4 10             	add    $0x10,%esp

  pid = np->pid;
8010432e:	8b 45 dc             	mov    -0x24(%ebp),%eax
80104331:	8b 40 10             	mov    0x10(%eax),%eax
80104334:	89 45 d8             	mov    %eax,-0x28(%ebp)

  acquire(&ptable.lock);
80104337:	83 ec 0c             	sub    $0xc,%esp
8010433a:	68 40 72 11 80       	push   $0x80117240
8010433f:	e8 7e 08 00 00       	call   80104bc2 <acquire>
80104344:	83 c4 10             	add    $0x10,%esp

  np->state = RUNNABLE;
80104347:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010434a:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)

  release(&ptable.lock);
80104351:	83 ec 0c             	sub    $0xc,%esp
80104354:	68 40 72 11 80       	push   $0x80117240
80104359:	e8 d2 08 00 00       	call   80104c30 <release>
8010435e:	83 c4 10             	add    $0x10,%esp

  return pid;
80104361:	8b 45 d8             	mov    -0x28(%ebp),%eax
}
80104364:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104367:	5b                   	pop    %ebx
80104368:	5e                   	pop    %esi
80104369:	5f                   	pop    %edi
8010436a:	5d                   	pop    %ebp
8010436b:	c3                   	ret

8010436c <exit>:
// Exit the current process.  Does not return.
// An exited process remains in the zombie state
// until its parent calls wait() to find out it exited.
void
exit(void)
{
8010436c:	55                   	push   %ebp
8010436d:	89 e5                	mov    %esp,%ebp
8010436f:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
80104372:	e8 7d fb ff ff       	call   80103ef4 <myproc>
80104377:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct proc *p;
  int fd;

  if(curproc == initproc)
8010437a:	a1 74 92 11 80       	mov    0x80119274,%eax
8010437f:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80104382:	75 0d                	jne    80104391 <exit+0x25>
    panic("init exiting");
80104384:	83 ec 0c             	sub    $0xc,%esp
80104387:	68 fa a6 10 80       	push   $0x8010a6fa
8010438c:	e8 18 c2 ff ff       	call   801005a9 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
80104391:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80104398:	eb 3f                	jmp    801043d9 <exit+0x6d>
    if(curproc->ofile[fd]){
8010439a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010439d:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043a0:	83 c2 08             	add    $0x8,%edx
801043a3:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801043a7:	85 c0                	test   %eax,%eax
801043a9:	74 2a                	je     801043d5 <exit+0x69>
      fileclose(curproc->ofile[fd]);
801043ab:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043ae:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043b1:	83 c2 08             	add    $0x8,%edx
801043b4:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801043b8:	83 ec 0c             	sub    $0xc,%esp
801043bb:	50                   	push   %eax
801043bc:	e8 e4 cc ff ff       	call   801010a5 <fileclose>
801043c1:	83 c4 10             	add    $0x10,%esp
      curproc->ofile[fd] = 0;
801043c4:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043c7:	8b 55 f0             	mov    -0x10(%ebp),%edx
801043ca:	83 c2 08             	add    $0x8,%edx
801043cd:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
801043d4:	00 
  for(fd = 0; fd < NOFILE; fd++){
801043d5:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
801043d9:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
801043dd:	7e bb                	jle    8010439a <exit+0x2e>
    }
  }

  begin_op();
801043df:	e8 1e f1 ff ff       	call   80103502 <begin_op>
  iput(curproc->cwd);
801043e4:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043e7:	8b 40 68             	mov    0x68(%eax),%eax
801043ea:	83 ec 0c             	sub    $0xc,%esp
801043ed:	50                   	push   %eax
801043ee:	e8 60 d7 ff ff       	call   80101b53 <iput>
801043f3:	83 c4 10             	add    $0x10,%esp
  end_op();
801043f6:	e8 93 f1 ff ff       	call   8010358e <end_op>
  curproc->cwd = 0;
801043fb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801043fe:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
80104405:	83 ec 0c             	sub    $0xc,%esp
80104408:	68 40 72 11 80       	push   $0x80117240
8010440d:	e8 b0 07 00 00       	call   80104bc2 <acquire>
80104412:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(curproc->parent);
80104415:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104418:	8b 40 14             	mov    0x14(%eax),%eax
8010441b:	83 ec 0c             	sub    $0xc,%esp
8010441e:	50                   	push   %eax
8010441f:	e8 20 04 00 00       	call   80104844 <wakeup1>
80104424:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104427:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
8010442e:	eb 37                	jmp    80104467 <exit+0xfb>
    if(p->parent == curproc){
80104430:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104433:	8b 40 14             	mov    0x14(%eax),%eax
80104436:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80104439:	75 28                	jne    80104463 <exit+0xf7>
      p->parent = initproc;
8010443b:	8b 15 74 92 11 80    	mov    0x80119274,%edx
80104441:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104444:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
80104447:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010444a:	8b 40 0c             	mov    0xc(%eax),%eax
8010444d:	83 f8 05             	cmp    $0x5,%eax
80104450:	75 11                	jne    80104463 <exit+0xf7>
        wakeup1(initproc);
80104452:	a1 74 92 11 80       	mov    0x80119274,%eax
80104457:	83 ec 0c             	sub    $0xc,%esp
8010445a:	50                   	push   %eax
8010445b:	e8 e4 03 00 00       	call   80104844 <wakeup1>
80104460:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104463:	83 6d f4 80          	subl   $0xffffff80,-0xc(%ebp)
80104467:	81 7d f4 74 92 11 80 	cmpl   $0x80119274,-0xc(%ebp)
8010446e:	72 c0                	jb     80104430 <exit+0xc4>
    }
  }

  // Jump into the scheduler, never to return.
  curproc->state = ZOMBIE;
80104470:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104473:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
8010447a:	e8 e5 01 00 00       	call   80104664 <sched>
  panic("zombie exit");
8010447f:	83 ec 0c             	sub    $0xc,%esp
80104482:	68 07 a7 10 80       	push   $0x8010a707
80104487:	e8 1d c1 ff ff       	call   801005a9 <panic>

8010448c <wait>:

// Wait for a child process to exit and return its pid.
// Return -1 if this process has no children.
int
wait(void)
{
8010448c:	55                   	push   %ebp
8010448d:	89 e5                	mov    %esp,%ebp
8010448f:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;
  struct proc *curproc = myproc();
80104492:	e8 5d fa ff ff       	call   80103ef4 <myproc>
80104497:	89 45 ec             	mov    %eax,-0x14(%ebp)
  
  acquire(&ptable.lock);
8010449a:	83 ec 0c             	sub    $0xc,%esp
8010449d:	68 40 72 11 80       	push   $0x80117240
801044a2:	e8 1b 07 00 00       	call   80104bc2 <acquire>
801044a7:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for exited children.
    havekids = 0;
801044aa:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801044b1:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
801044b8:	e9 a1 00 00 00       	jmp    8010455e <wait+0xd2>
      if(p->parent != curproc)
801044bd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044c0:	8b 40 14             	mov    0x14(%eax),%eax
801044c3:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801044c6:	0f 85 8d 00 00 00    	jne    80104559 <wait+0xcd>
        continue;
      havekids = 1;
801044cc:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
801044d3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044d6:	8b 40 0c             	mov    0xc(%eax),%eax
801044d9:	83 f8 05             	cmp    $0x5,%eax
801044dc:	75 7c                	jne    8010455a <wait+0xce>
        // Found one.
        pid = p->pid;
801044de:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044e1:	8b 40 10             	mov    0x10(%eax),%eax
801044e4:	89 45 e8             	mov    %eax,-0x18(%ebp)
        kfree(p->kstack);
801044e7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044ea:	8b 40 08             	mov    0x8(%eax),%eax
801044ed:	83 ec 0c             	sub    $0xc,%esp
801044f0:	50                   	push   %eax
801044f1:	e8 dc e6 ff ff       	call   80102bd2 <kfree>
801044f6:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
801044f9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044fc:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        freevm(p->pgdir);
80104503:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104506:	8b 40 04             	mov    0x4(%eax),%eax
80104509:	83 ec 0c             	sub    $0xc,%esp
8010450c:	50                   	push   %eax
8010450d:	e8 5b 38 00 00       	call   80107d6d <freevm>
80104512:	83 c4 10             	add    $0x10,%esp
        p->pid = 0;
80104515:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104518:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
8010451f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104522:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
80104529:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010452c:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
80104530:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104533:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        p->state = UNUSED;
8010453a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010453d:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        release(&ptable.lock);
80104544:	83 ec 0c             	sub    $0xc,%esp
80104547:	68 40 72 11 80       	push   $0x80117240
8010454c:	e8 df 06 00 00       	call   80104c30 <release>
80104551:	83 c4 10             	add    $0x10,%esp
        return pid;
80104554:	8b 45 e8             	mov    -0x18(%ebp),%eax
80104557:	eb 51                	jmp    801045aa <wait+0x11e>
        continue;
80104559:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
8010455a:	83 6d f4 80          	subl   $0xffffff80,-0xc(%ebp)
8010455e:	81 7d f4 74 92 11 80 	cmpl   $0x80119274,-0xc(%ebp)
80104565:	0f 82 52 ff ff ff    	jb     801044bd <wait+0x31>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || curproc->killed){
8010456b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010456f:	74 0a                	je     8010457b <wait+0xef>
80104571:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104574:	8b 40 24             	mov    0x24(%eax),%eax
80104577:	85 c0                	test   %eax,%eax
80104579:	74 17                	je     80104592 <wait+0x106>
      release(&ptable.lock);
8010457b:	83 ec 0c             	sub    $0xc,%esp
8010457e:	68 40 72 11 80       	push   $0x80117240
80104583:	e8 a8 06 00 00       	call   80104c30 <release>
80104588:	83 c4 10             	add    $0x10,%esp
      return -1;
8010458b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104590:	eb 18                	jmp    801045aa <wait+0x11e>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(curproc, &ptable.lock);  //DOC: wait-sleep
80104592:	83 ec 08             	sub    $0x8,%esp
80104595:	68 40 72 11 80       	push   $0x80117240
8010459a:	ff 75 ec             	push   -0x14(%ebp)
8010459d:	e8 fb 01 00 00       	call   8010479d <sleep>
801045a2:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
801045a5:	e9 00 ff ff ff       	jmp    801044aa <wait+0x1e>
  }
}
801045aa:	c9                   	leave
801045ab:	c3                   	ret

801045ac <scheduler>:
//  - swtch to start running that process
//  - eventually that process transfers control
//      via swtch back to the scheduler.
void
scheduler(void)
{
801045ac:	55                   	push   %ebp
801045ad:	89 e5                	mov    %esp,%ebp
801045af:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  struct cpu *c = mycpu();
801045b2:	e8 c5 f8 ff ff       	call   80103e7c <mycpu>
801045b7:	89 45 f0             	mov    %eax,-0x10(%ebp)
  c->proc = 0;
801045ba:	8b 45 f0             	mov    -0x10(%ebp),%eax
801045bd:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
801045c4:	00 00 00 
  
  for(;;){
    // Enable interrupts on this processor.
    sti();
801045c7:	e8 70 f8 ff ff       	call   80103e3c <sti>

    // Loop over process table looking for process to run.
    acquire(&ptable.lock);
801045cc:	83 ec 0c             	sub    $0xc,%esp
801045cf:	68 40 72 11 80       	push   $0x80117240
801045d4:	e8 e9 05 00 00       	call   80104bc2 <acquire>
801045d9:	83 c4 10             	add    $0x10,%esp
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801045dc:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
801045e3:	eb 61                	jmp    80104646 <scheduler+0x9a>
      if(p->state != RUNNABLE)
801045e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801045e8:	8b 40 0c             	mov    0xc(%eax),%eax
801045eb:	83 f8 03             	cmp    $0x3,%eax
801045ee:	75 51                	jne    80104641 <scheduler+0x95>
        continue;

      // Switch to chosen process.  It is the process's job
      // to release ptable.lock and then reacquire it
      // before jumping back to us.
      c->proc = p;
801045f0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801045f3:	8b 55 f4             	mov    -0xc(%ebp),%edx
801045f6:	89 90 ac 00 00 00    	mov    %edx,0xac(%eax)
      switchuvm(p);
801045fc:	83 ec 0c             	sub    $0xc,%esp
801045ff:	ff 75 f4             	push   -0xc(%ebp)
80104602:	e8 c1 32 00 00       	call   801078c8 <switchuvm>
80104607:	83 c4 10             	add    $0x10,%esp
      p->state = RUNNING;
8010460a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010460d:	c7 40 0c 04 00 00 00 	movl   $0x4,0xc(%eax)

      swtch(&(c->scheduler), p->context);
80104614:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104617:	8b 40 1c             	mov    0x1c(%eax),%eax
8010461a:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010461d:	83 c2 04             	add    $0x4,%edx
80104620:	83 ec 08             	sub    $0x8,%esp
80104623:	50                   	push   %eax
80104624:	52                   	push   %edx
80104625:	e8 83 0a 00 00       	call   801050ad <swtch>
8010462a:	83 c4 10             	add    $0x10,%esp
      switchkvm();
8010462d:	e8 7d 32 00 00       	call   801078af <switchkvm>

      // Process is done running for now.
      // It should have changed its p->state before coming back.
      c->proc = 0;
80104632:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104635:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
8010463c:	00 00 00 
8010463f:	eb 01                	jmp    80104642 <scheduler+0x96>
        continue;
80104641:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104642:	83 6d f4 80          	subl   $0xffffff80,-0xc(%ebp)
80104646:	81 7d f4 74 92 11 80 	cmpl   $0x80119274,-0xc(%ebp)
8010464d:	72 96                	jb     801045e5 <scheduler+0x39>
    }
    release(&ptable.lock);
8010464f:	83 ec 0c             	sub    $0xc,%esp
80104652:	68 40 72 11 80       	push   $0x80117240
80104657:	e8 d4 05 00 00       	call   80104c30 <release>
8010465c:	83 c4 10             	add    $0x10,%esp
    sti();
8010465f:	e9 63 ff ff ff       	jmp    801045c7 <scheduler+0x1b>

80104664 <sched>:
// be proc->intena and proc->ncli, but that would
// break in the few places where a lock is held but
// there's no process.
void
sched(void)
{
80104664:	55                   	push   %ebp
80104665:	89 e5                	mov    %esp,%ebp
80104667:	83 ec 18             	sub    $0x18,%esp
  int intena;
  struct proc *p = myproc();
8010466a:	e8 85 f8 ff ff       	call   80103ef4 <myproc>
8010466f:	89 45 f4             	mov    %eax,-0xc(%ebp)

  if(!holding(&ptable.lock))
80104672:	83 ec 0c             	sub    $0xc,%esp
80104675:	68 40 72 11 80       	push   $0x80117240
8010467a:	e8 7e 06 00 00       	call   80104cfd <holding>
8010467f:	83 c4 10             	add    $0x10,%esp
80104682:	85 c0                	test   %eax,%eax
80104684:	75 0d                	jne    80104693 <sched+0x2f>
    panic("sched ptable.lock");
80104686:	83 ec 0c             	sub    $0xc,%esp
80104689:	68 13 a7 10 80       	push   $0x8010a713
8010468e:	e8 16 bf ff ff       	call   801005a9 <panic>
  if(mycpu()->ncli != 1)
80104693:	e8 e4 f7 ff ff       	call   80103e7c <mycpu>
80104698:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
8010469e:	83 f8 01             	cmp    $0x1,%eax
801046a1:	74 0d                	je     801046b0 <sched+0x4c>
    panic("sched locks");
801046a3:	83 ec 0c             	sub    $0xc,%esp
801046a6:	68 25 a7 10 80       	push   $0x8010a725
801046ab:	e8 f9 be ff ff       	call   801005a9 <panic>
  if(p->state == RUNNING)
801046b0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046b3:	8b 40 0c             	mov    0xc(%eax),%eax
801046b6:	83 f8 04             	cmp    $0x4,%eax
801046b9:	75 0d                	jne    801046c8 <sched+0x64>
    panic("sched running");
801046bb:	83 ec 0c             	sub    $0xc,%esp
801046be:	68 31 a7 10 80       	push   $0x8010a731
801046c3:	e8 e1 be ff ff       	call   801005a9 <panic>
  if(readeflags()&FL_IF)
801046c8:	e8 5f f7 ff ff       	call   80103e2c <readeflags>
801046cd:	25 00 02 00 00       	and    $0x200,%eax
801046d2:	85 c0                	test   %eax,%eax
801046d4:	74 0d                	je     801046e3 <sched+0x7f>
    panic("sched interruptible");
801046d6:	83 ec 0c             	sub    $0xc,%esp
801046d9:	68 3f a7 10 80       	push   $0x8010a73f
801046de:	e8 c6 be ff ff       	call   801005a9 <panic>
  intena = mycpu()->intena;
801046e3:	e8 94 f7 ff ff       	call   80103e7c <mycpu>
801046e8:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
801046ee:	89 45 f0             	mov    %eax,-0x10(%ebp)
  swtch(&p->context, mycpu()->scheduler);
801046f1:	e8 86 f7 ff ff       	call   80103e7c <mycpu>
801046f6:	8b 40 04             	mov    0x4(%eax),%eax
801046f9:	8b 55 f4             	mov    -0xc(%ebp),%edx
801046fc:	83 c2 1c             	add    $0x1c,%edx
801046ff:	83 ec 08             	sub    $0x8,%esp
80104702:	50                   	push   %eax
80104703:	52                   	push   %edx
80104704:	e8 a4 09 00 00       	call   801050ad <swtch>
80104709:	83 c4 10             	add    $0x10,%esp
  mycpu()->intena = intena;
8010470c:	e8 6b f7 ff ff       	call   80103e7c <mycpu>
80104711:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104714:	89 90 a8 00 00 00    	mov    %edx,0xa8(%eax)
}
8010471a:	90                   	nop
8010471b:	c9                   	leave
8010471c:	c3                   	ret

8010471d <yield>:

// Give up the CPU for one scheduling round.
void
yield(void)
{
8010471d:	55                   	push   %ebp
8010471e:	89 e5                	mov    %esp,%ebp
80104720:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);  //DOC: yieldlock
80104723:	83 ec 0c             	sub    $0xc,%esp
80104726:	68 40 72 11 80       	push   $0x80117240
8010472b:	e8 92 04 00 00       	call   80104bc2 <acquire>
80104730:	83 c4 10             	add    $0x10,%esp
  myproc()->state = RUNNABLE;
80104733:	e8 bc f7 ff ff       	call   80103ef4 <myproc>
80104738:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  sched();
8010473f:	e8 20 ff ff ff       	call   80104664 <sched>
  release(&ptable.lock);
80104744:	83 ec 0c             	sub    $0xc,%esp
80104747:	68 40 72 11 80       	push   $0x80117240
8010474c:	e8 df 04 00 00       	call   80104c30 <release>
80104751:	83 c4 10             	add    $0x10,%esp
}
80104754:	90                   	nop
80104755:	c9                   	leave
80104756:	c3                   	ret

80104757 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch here.  "Return" to user space.
void
forkret(void)
{
80104757:	55                   	push   %ebp
80104758:	89 e5                	mov    %esp,%ebp
8010475a:	83 ec 08             	sub    $0x8,%esp
  static int first = 1;
  // Still holding ptable.lock from scheduler.
  release(&ptable.lock);
8010475d:	83 ec 0c             	sub    $0xc,%esp
80104760:	68 40 72 11 80       	push   $0x80117240
80104765:	e8 c6 04 00 00       	call   80104c30 <release>
8010476a:	83 c4 10             	add    $0x10,%esp

  if (first) {
8010476d:	a1 04 f0 10 80       	mov    0x8010f004,%eax
80104772:	85 c0                	test   %eax,%eax
80104774:	74 24                	je     8010479a <forkret+0x43>
    // Some initialization functions must be run in the context
    // of a regular process (e.g., they call sleep), and thus cannot
    // be run from main().
    first = 0;
80104776:	c7 05 04 f0 10 80 00 	movl   $0x0,0x8010f004
8010477d:	00 00 00 
    iinit(ROOTDEV);
80104780:	83 ec 0c             	sub    $0xc,%esp
80104783:	6a 01                	push   $0x1
80104785:	e8 f7 ce ff ff       	call   80101681 <iinit>
8010478a:	83 c4 10             	add    $0x10,%esp
    initlog(ROOTDEV);
8010478d:	83 ec 0c             	sub    $0xc,%esp
80104790:	6a 01                	push   $0x1
80104792:	e8 4c eb ff ff       	call   801032e3 <initlog>
80104797:	83 c4 10             	add    $0x10,%esp
  }

  // Return to "caller", actually trapret (see allocproc).
}
8010479a:	90                   	nop
8010479b:	c9                   	leave
8010479c:	c3                   	ret

8010479d <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
8010479d:	55                   	push   %ebp
8010479e:	89 e5                	mov    %esp,%ebp
801047a0:	83 ec 18             	sub    $0x18,%esp
  struct proc *p = myproc();
801047a3:	e8 4c f7 ff ff       	call   80103ef4 <myproc>
801047a8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  if(p == 0)
801047ab:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801047af:	75 0d                	jne    801047be <sleep+0x21>
    panic("sleep");
801047b1:	83 ec 0c             	sub    $0xc,%esp
801047b4:	68 53 a7 10 80       	push   $0x8010a753
801047b9:	e8 eb bd ff ff       	call   801005a9 <panic>

  if(lk == 0)
801047be:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
801047c2:	75 0d                	jne    801047d1 <sleep+0x34>
    panic("sleep without lk");
801047c4:	83 ec 0c             	sub    $0xc,%esp
801047c7:	68 59 a7 10 80       	push   $0x8010a759
801047cc:	e8 d8 bd ff ff       	call   801005a9 <panic>
  // change p->state and then call sched.
  // Once we hold ptable.lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup runs with ptable.lock locked),
  // so it's okay to release lk.
  if(lk != &ptable.lock){  //DOC: sleeplock0
801047d1:	81 7d 0c 40 72 11 80 	cmpl   $0x80117240,0xc(%ebp)
801047d8:	74 1e                	je     801047f8 <sleep+0x5b>
    acquire(&ptable.lock);  //DOC: sleeplock1
801047da:	83 ec 0c             	sub    $0xc,%esp
801047dd:	68 40 72 11 80       	push   $0x80117240
801047e2:	e8 db 03 00 00       	call   80104bc2 <acquire>
801047e7:	83 c4 10             	add    $0x10,%esp
    release(lk);
801047ea:	83 ec 0c             	sub    $0xc,%esp
801047ed:	ff 75 0c             	push   0xc(%ebp)
801047f0:	e8 3b 04 00 00       	call   80104c30 <release>
801047f5:	83 c4 10             	add    $0x10,%esp
  }
  // Go to sleep.
  p->chan = chan;
801047f8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047fb:	8b 55 08             	mov    0x8(%ebp),%edx
801047fe:	89 50 20             	mov    %edx,0x20(%eax)
  p->state = SLEEPING;
80104801:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104804:	c7 40 0c 02 00 00 00 	movl   $0x2,0xc(%eax)

  sched();
8010480b:	e8 54 fe ff ff       	call   80104664 <sched>

  // Tidy up.
  p->chan = 0;
80104810:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104813:	c7 40 20 00 00 00 00 	movl   $0x0,0x20(%eax)

  // Reacquire original lock.
  if(lk != &ptable.lock){  //DOC: sleeplock2
8010481a:	81 7d 0c 40 72 11 80 	cmpl   $0x80117240,0xc(%ebp)
80104821:	74 1e                	je     80104841 <sleep+0xa4>
    release(&ptable.lock);
80104823:	83 ec 0c             	sub    $0xc,%esp
80104826:	68 40 72 11 80       	push   $0x80117240
8010482b:	e8 00 04 00 00       	call   80104c30 <release>
80104830:	83 c4 10             	add    $0x10,%esp
    acquire(lk);
80104833:	83 ec 0c             	sub    $0xc,%esp
80104836:	ff 75 0c             	push   0xc(%ebp)
80104839:	e8 84 03 00 00       	call   80104bc2 <acquire>
8010483e:	83 c4 10             	add    $0x10,%esp
  }
}
80104841:	90                   	nop
80104842:	c9                   	leave
80104843:	c3                   	ret

80104844 <wakeup1>:
//PAGEBREAK!
// Wake up all processes sleeping on chan.
// The ptable lock must be held.
static void
wakeup1(void *chan)
{
80104844:	55                   	push   %ebp
80104845:	89 e5                	mov    %esp,%ebp
80104847:	83 ec 10             	sub    $0x10,%esp
  struct proc *p;

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
8010484a:	c7 45 fc 74 72 11 80 	movl   $0x80117274,-0x4(%ebp)
80104851:	eb 24                	jmp    80104877 <wakeup1+0x33>
    if(p->state == SLEEPING && p->chan == chan)
80104853:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104856:	8b 40 0c             	mov    0xc(%eax),%eax
80104859:	83 f8 02             	cmp    $0x2,%eax
8010485c:	75 15                	jne    80104873 <wakeup1+0x2f>
8010485e:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104861:	8b 40 20             	mov    0x20(%eax),%eax
80104864:	39 45 08             	cmp    %eax,0x8(%ebp)
80104867:	75 0a                	jne    80104873 <wakeup1+0x2f>
      p->state = RUNNABLE;
80104869:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010486c:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104873:	83 6d fc 80          	subl   $0xffffff80,-0x4(%ebp)
80104877:	81 7d fc 74 92 11 80 	cmpl   $0x80119274,-0x4(%ebp)
8010487e:	72 d3                	jb     80104853 <wakeup1+0xf>
}
80104880:	90                   	nop
80104881:	90                   	nop
80104882:	c9                   	leave
80104883:	c3                   	ret

80104884 <wakeup>:

// Wake up all processes sleeping on chan.
void
wakeup(void *chan)
{
80104884:	55                   	push   %ebp
80104885:	89 e5                	mov    %esp,%ebp
80104887:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);
8010488a:	83 ec 0c             	sub    $0xc,%esp
8010488d:	68 40 72 11 80       	push   $0x80117240
80104892:	e8 2b 03 00 00       	call   80104bc2 <acquire>
80104897:	83 c4 10             	add    $0x10,%esp
  wakeup1(chan);
8010489a:	83 ec 0c             	sub    $0xc,%esp
8010489d:	ff 75 08             	push   0x8(%ebp)
801048a0:	e8 9f ff ff ff       	call   80104844 <wakeup1>
801048a5:	83 c4 10             	add    $0x10,%esp
  release(&ptable.lock);
801048a8:	83 ec 0c             	sub    $0xc,%esp
801048ab:	68 40 72 11 80       	push   $0x80117240
801048b0:	e8 7b 03 00 00       	call   80104c30 <release>
801048b5:	83 c4 10             	add    $0x10,%esp
}
801048b8:	90                   	nop
801048b9:	c9                   	leave
801048ba:	c3                   	ret

801048bb <kill>:
// Kill the process with the given pid.
// Process won't exit until it returns
// to user space (see trap in trap.c).
int
kill(int pid)
{
801048bb:	55                   	push   %ebp
801048bc:	89 e5                	mov    %esp,%ebp
801048be:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;

  acquire(&ptable.lock);
801048c1:	83 ec 0c             	sub    $0xc,%esp
801048c4:	68 40 72 11 80       	push   $0x80117240
801048c9:	e8 f4 02 00 00       	call   80104bc2 <acquire>
801048ce:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801048d1:	c7 45 f4 74 72 11 80 	movl   $0x80117274,-0xc(%ebp)
801048d8:	eb 45                	jmp    8010491f <kill+0x64>
    if(p->pid == pid){
801048da:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048dd:	8b 40 10             	mov    0x10(%eax),%eax
801048e0:	39 45 08             	cmp    %eax,0x8(%ebp)
801048e3:	75 36                	jne    8010491b <kill+0x60>
      p->killed = 1;
801048e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048e8:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
      // Wake process from sleep if necessary.
      if(p->state == SLEEPING)
801048ef:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048f2:	8b 40 0c             	mov    0xc(%eax),%eax
801048f5:	83 f8 02             	cmp    $0x2,%eax
801048f8:	75 0a                	jne    80104904 <kill+0x49>
        p->state = RUNNABLE;
801048fa:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048fd:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
      release(&ptable.lock);
80104904:	83 ec 0c             	sub    $0xc,%esp
80104907:	68 40 72 11 80       	push   $0x80117240
8010490c:	e8 1f 03 00 00       	call   80104c30 <release>
80104911:	83 c4 10             	add    $0x10,%esp
      return 0;
80104914:	b8 00 00 00 00       	mov    $0x0,%eax
80104919:	eb 22                	jmp    8010493d <kill+0x82>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
8010491b:	83 6d f4 80          	subl   $0xffffff80,-0xc(%ebp)
8010491f:	81 7d f4 74 92 11 80 	cmpl   $0x80119274,-0xc(%ebp)
80104926:	72 b2                	jb     801048da <kill+0x1f>
    }
  }
  release(&ptable.lock);
80104928:	83 ec 0c             	sub    $0xc,%esp
8010492b:	68 40 72 11 80       	push   $0x80117240
80104930:	e8 fb 02 00 00       	call   80104c30 <release>
80104935:	83 c4 10             	add    $0x10,%esp
  return -1;
80104938:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010493d:	c9                   	leave
8010493e:	c3                   	ret

8010493f <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
8010493f:	55                   	push   %ebp
80104940:	89 e5                	mov    %esp,%ebp
80104942:	83 ec 48             	sub    $0x48,%esp
  int i;
  struct proc *p;
  char *state;
  uint pc[10];

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104945:	c7 45 f0 74 72 11 80 	movl   $0x80117274,-0x10(%ebp)
8010494c:	e9 d7 00 00 00       	jmp    80104a28 <procdump+0xe9>
    if(p->state == UNUSED)
80104951:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104954:	8b 40 0c             	mov    0xc(%eax),%eax
80104957:	85 c0                	test   %eax,%eax
80104959:	0f 84 c4 00 00 00    	je     80104a23 <procdump+0xe4>
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
8010495f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104962:	8b 40 0c             	mov    0xc(%eax),%eax
80104965:	83 f8 05             	cmp    $0x5,%eax
80104968:	77 23                	ja     8010498d <procdump+0x4e>
8010496a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010496d:	8b 40 0c             	mov    0xc(%eax),%eax
80104970:	8b 04 85 08 f0 10 80 	mov    -0x7fef0ff8(,%eax,4),%eax
80104977:	85 c0                	test   %eax,%eax
80104979:	74 12                	je     8010498d <procdump+0x4e>
      state = states[p->state];
8010497b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010497e:	8b 40 0c             	mov    0xc(%eax),%eax
80104981:	8b 04 85 08 f0 10 80 	mov    -0x7fef0ff8(,%eax,4),%eax
80104988:	89 45 ec             	mov    %eax,-0x14(%ebp)
8010498b:	eb 07                	jmp    80104994 <procdump+0x55>
    else
      state = "???";
8010498d:	c7 45 ec 6a a7 10 80 	movl   $0x8010a76a,-0x14(%ebp)
    cprintf("%d %s %s", p->pid, state, p->name);
80104994:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104997:	8d 50 6c             	lea    0x6c(%eax),%edx
8010499a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010499d:	8b 40 10             	mov    0x10(%eax),%eax
801049a0:	52                   	push   %edx
801049a1:	ff 75 ec             	push   -0x14(%ebp)
801049a4:	50                   	push   %eax
801049a5:	68 6e a7 10 80       	push   $0x8010a76e
801049aa:	e8 45 ba ff ff       	call   801003f4 <cprintf>
801049af:	83 c4 10             	add    $0x10,%esp
    if(p->state == SLEEPING){
801049b2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801049b5:	8b 40 0c             	mov    0xc(%eax),%eax
801049b8:	83 f8 02             	cmp    $0x2,%eax
801049bb:	75 54                	jne    80104a11 <procdump+0xd2>
      getcallerpcs((uint*)p->context->ebp+2, pc);
801049bd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801049c0:	8b 40 1c             	mov    0x1c(%eax),%eax
801049c3:	8b 40 0c             	mov    0xc(%eax),%eax
801049c6:	83 c0 08             	add    $0x8,%eax
801049c9:	89 c2                	mov    %eax,%edx
801049cb:	83 ec 08             	sub    $0x8,%esp
801049ce:	8d 45 c4             	lea    -0x3c(%ebp),%eax
801049d1:	50                   	push   %eax
801049d2:	52                   	push   %edx
801049d3:	e8 aa 02 00 00       	call   80104c82 <getcallerpcs>
801049d8:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
801049db:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801049e2:	eb 1c                	jmp    80104a00 <procdump+0xc1>
        cprintf(" %p", pc[i]);
801049e4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801049e7:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
801049eb:	83 ec 08             	sub    $0x8,%esp
801049ee:	50                   	push   %eax
801049ef:	68 77 a7 10 80       	push   $0x8010a777
801049f4:	e8 fb b9 ff ff       	call   801003f4 <cprintf>
801049f9:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
801049fc:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80104a00:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
80104a04:	7f 0b                	jg     80104a11 <procdump+0xd2>
80104a06:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104a09:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
80104a0d:	85 c0                	test   %eax,%eax
80104a0f:	75 d3                	jne    801049e4 <procdump+0xa5>
    }
    cprintf("\n");
80104a11:	83 ec 0c             	sub    $0xc,%esp
80104a14:	68 7b a7 10 80       	push   $0x8010a77b
80104a19:	e8 d6 b9 ff ff       	call   801003f4 <cprintf>
80104a1e:	83 c4 10             	add    $0x10,%esp
80104a21:	eb 01                	jmp    80104a24 <procdump+0xe5>
      continue;
80104a23:	90                   	nop
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104a24:	83 6d f0 80          	subl   $0xffffff80,-0x10(%ebp)
80104a28:	81 7d f0 74 92 11 80 	cmpl   $0x80119274,-0x10(%ebp)
80104a2f:	0f 82 1c ff ff ff    	jb     80104951 <procdump+0x12>
  }
}
80104a35:	90                   	nop
80104a36:	90                   	nop
80104a37:	c9                   	leave
80104a38:	c3                   	ret

80104a39 <uthread_init>:


// uthread_init
int
uthread_init(int addr)
{
80104a39:	55                   	push   %ebp
80104a3a:	89 e5                	mov    %esp,%ebp
  return 0;
80104a3c:	b8 00 00 00 00       	mov    $0x0,%eax
80104a41:	5d                   	pop    %ebp
80104a42:	c3                   	ret

80104a43 <initsleeplock>:
#include "spinlock.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
80104a43:	55                   	push   %ebp
80104a44:	89 e5                	mov    %esp,%ebp
80104a46:	83 ec 08             	sub    $0x8,%esp
  initlock(&lk->lk, "sleep lock");
80104a49:	8b 45 08             	mov    0x8(%ebp),%eax
80104a4c:	83 c0 04             	add    $0x4,%eax
80104a4f:	83 ec 08             	sub    $0x8,%esp
80104a52:	68 a7 a7 10 80       	push   $0x8010a7a7
80104a57:	50                   	push   %eax
80104a58:	e8 43 01 00 00       	call   80104ba0 <initlock>
80104a5d:	83 c4 10             	add    $0x10,%esp
  lk->name = name;
80104a60:	8b 45 08             	mov    0x8(%ebp),%eax
80104a63:	8b 55 0c             	mov    0xc(%ebp),%edx
80104a66:	89 50 38             	mov    %edx,0x38(%eax)
  lk->locked = 0;
80104a69:	8b 45 08             	mov    0x8(%ebp),%eax
80104a6c:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->pid = 0;
80104a72:	8b 45 08             	mov    0x8(%ebp),%eax
80104a75:	c7 40 3c 00 00 00 00 	movl   $0x0,0x3c(%eax)
}
80104a7c:	90                   	nop
80104a7d:	c9                   	leave
80104a7e:	c3                   	ret

80104a7f <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
80104a7f:	55                   	push   %ebp
80104a80:	89 e5                	mov    %esp,%ebp
80104a82:	83 ec 08             	sub    $0x8,%esp
  acquire(&lk->lk);
80104a85:	8b 45 08             	mov    0x8(%ebp),%eax
80104a88:	83 c0 04             	add    $0x4,%eax
80104a8b:	83 ec 0c             	sub    $0xc,%esp
80104a8e:	50                   	push   %eax
80104a8f:	e8 2e 01 00 00       	call   80104bc2 <acquire>
80104a94:	83 c4 10             	add    $0x10,%esp
  while (lk->locked) {
80104a97:	eb 15                	jmp    80104aae <acquiresleep+0x2f>
    sleep(lk, &lk->lk);
80104a99:	8b 45 08             	mov    0x8(%ebp),%eax
80104a9c:	83 c0 04             	add    $0x4,%eax
80104a9f:	83 ec 08             	sub    $0x8,%esp
80104aa2:	50                   	push   %eax
80104aa3:	ff 75 08             	push   0x8(%ebp)
80104aa6:	e8 f2 fc ff ff       	call   8010479d <sleep>
80104aab:	83 c4 10             	add    $0x10,%esp
  while (lk->locked) {
80104aae:	8b 45 08             	mov    0x8(%ebp),%eax
80104ab1:	8b 00                	mov    (%eax),%eax
80104ab3:	85 c0                	test   %eax,%eax
80104ab5:	75 e2                	jne    80104a99 <acquiresleep+0x1a>
  }
  lk->locked = 1;
80104ab7:	8b 45 08             	mov    0x8(%ebp),%eax
80104aba:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  lk->pid = myproc()->pid;
80104ac0:	e8 2f f4 ff ff       	call   80103ef4 <myproc>
80104ac5:	8b 50 10             	mov    0x10(%eax),%edx
80104ac8:	8b 45 08             	mov    0x8(%ebp),%eax
80104acb:	89 50 3c             	mov    %edx,0x3c(%eax)
  release(&lk->lk);
80104ace:	8b 45 08             	mov    0x8(%ebp),%eax
80104ad1:	83 c0 04             	add    $0x4,%eax
80104ad4:	83 ec 0c             	sub    $0xc,%esp
80104ad7:	50                   	push   %eax
80104ad8:	e8 53 01 00 00       	call   80104c30 <release>
80104add:	83 c4 10             	add    $0x10,%esp
}
80104ae0:	90                   	nop
80104ae1:	c9                   	leave
80104ae2:	c3                   	ret

80104ae3 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
80104ae3:	55                   	push   %ebp
80104ae4:	89 e5                	mov    %esp,%ebp
80104ae6:	83 ec 08             	sub    $0x8,%esp
  acquire(&lk->lk);
80104ae9:	8b 45 08             	mov    0x8(%ebp),%eax
80104aec:	83 c0 04             	add    $0x4,%eax
80104aef:	83 ec 0c             	sub    $0xc,%esp
80104af2:	50                   	push   %eax
80104af3:	e8 ca 00 00 00       	call   80104bc2 <acquire>
80104af8:	83 c4 10             	add    $0x10,%esp
  lk->locked = 0;
80104afb:	8b 45 08             	mov    0x8(%ebp),%eax
80104afe:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->pid = 0;
80104b04:	8b 45 08             	mov    0x8(%ebp),%eax
80104b07:	c7 40 3c 00 00 00 00 	movl   $0x0,0x3c(%eax)
  wakeup(lk);
80104b0e:	83 ec 0c             	sub    $0xc,%esp
80104b11:	ff 75 08             	push   0x8(%ebp)
80104b14:	e8 6b fd ff ff       	call   80104884 <wakeup>
80104b19:	83 c4 10             	add    $0x10,%esp
  release(&lk->lk);
80104b1c:	8b 45 08             	mov    0x8(%ebp),%eax
80104b1f:	83 c0 04             	add    $0x4,%eax
80104b22:	83 ec 0c             	sub    $0xc,%esp
80104b25:	50                   	push   %eax
80104b26:	e8 05 01 00 00       	call   80104c30 <release>
80104b2b:	83 c4 10             	add    $0x10,%esp
}
80104b2e:	90                   	nop
80104b2f:	c9                   	leave
80104b30:	c3                   	ret

80104b31 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
80104b31:	55                   	push   %ebp
80104b32:	89 e5                	mov    %esp,%ebp
80104b34:	83 ec 18             	sub    $0x18,%esp
  int r;
  
  acquire(&lk->lk);
80104b37:	8b 45 08             	mov    0x8(%ebp),%eax
80104b3a:	83 c0 04             	add    $0x4,%eax
80104b3d:	83 ec 0c             	sub    $0xc,%esp
80104b40:	50                   	push   %eax
80104b41:	e8 7c 00 00 00       	call   80104bc2 <acquire>
80104b46:	83 c4 10             	add    $0x10,%esp
  r = lk->locked;
80104b49:	8b 45 08             	mov    0x8(%ebp),%eax
80104b4c:	8b 00                	mov    (%eax),%eax
80104b4e:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&lk->lk);
80104b51:	8b 45 08             	mov    0x8(%ebp),%eax
80104b54:	83 c0 04             	add    $0x4,%eax
80104b57:	83 ec 0c             	sub    $0xc,%esp
80104b5a:	50                   	push   %eax
80104b5b:	e8 d0 00 00 00       	call   80104c30 <release>
80104b60:	83 c4 10             	add    $0x10,%esp
  return r;
80104b63:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80104b66:	c9                   	leave
80104b67:	c3                   	ret

80104b68 <readeflags>:
{
80104b68:	55                   	push   %ebp
80104b69:	89 e5                	mov    %esp,%ebp
80104b6b:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80104b6e:	9c                   	pushf
80104b6f:	58                   	pop    %eax
80104b70:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80104b73:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80104b76:	c9                   	leave
80104b77:	c3                   	ret

80104b78 <cli>:
{
80104b78:	55                   	push   %ebp
80104b79:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
80104b7b:	fa                   	cli
}
80104b7c:	90                   	nop
80104b7d:	5d                   	pop    %ebp
80104b7e:	c3                   	ret

80104b7f <sti>:
{
80104b7f:	55                   	push   %ebp
80104b80:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80104b82:	fb                   	sti
}
80104b83:	90                   	nop
80104b84:	5d                   	pop    %ebp
80104b85:	c3                   	ret

80104b86 <xchg>:
{
80104b86:	55                   	push   %ebp
80104b87:	89 e5                	mov    %esp,%ebp
80104b89:	83 ec 10             	sub    $0x10,%esp
  asm volatile("lock; xchgl %0, %1" :
80104b8c:	8b 55 08             	mov    0x8(%ebp),%edx
80104b8f:	8b 45 0c             	mov    0xc(%ebp),%eax
80104b92:	8b 4d 08             	mov    0x8(%ebp),%ecx
80104b95:	f0 87 02             	lock xchg %eax,(%edx)
80104b98:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return result;
80104b9b:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80104b9e:	c9                   	leave
80104b9f:	c3                   	ret

80104ba0 <initlock>:
#include "proc.h"
#include "spinlock.h"

void
initlock(struct spinlock *lk, char *name)
{
80104ba0:	55                   	push   %ebp
80104ba1:	89 e5                	mov    %esp,%ebp
  lk->name = name;
80104ba3:	8b 45 08             	mov    0x8(%ebp),%eax
80104ba6:	8b 55 0c             	mov    0xc(%ebp),%edx
80104ba9:	89 50 04             	mov    %edx,0x4(%eax)
  lk->locked = 0;
80104bac:	8b 45 08             	mov    0x8(%ebp),%eax
80104baf:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->cpu = 0;
80104bb5:	8b 45 08             	mov    0x8(%ebp),%eax
80104bb8:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
}
80104bbf:	90                   	nop
80104bc0:	5d                   	pop    %ebp
80104bc1:	c3                   	ret

80104bc2 <acquire>:
// Loops (spins) until the lock is acquired.
// Holding a lock for a long time may cause
// other CPUs to waste time spinning to acquire it.
void
acquire(struct spinlock *lk)
{
80104bc2:	55                   	push   %ebp
80104bc3:	89 e5                	mov    %esp,%ebp
80104bc5:	53                   	push   %ebx
80104bc6:	83 ec 04             	sub    $0x4,%esp
  pushcli(); // disable interrupts to avoid deadlock.
80104bc9:	e8 5f 01 00 00       	call   80104d2d <pushcli>
  if(holding(lk)){
80104bce:	8b 45 08             	mov    0x8(%ebp),%eax
80104bd1:	83 ec 0c             	sub    $0xc,%esp
80104bd4:	50                   	push   %eax
80104bd5:	e8 23 01 00 00       	call   80104cfd <holding>
80104bda:	83 c4 10             	add    $0x10,%esp
80104bdd:	85 c0                	test   %eax,%eax
80104bdf:	74 0d                	je     80104bee <acquire+0x2c>
    panic("acquire");
80104be1:	83 ec 0c             	sub    $0xc,%esp
80104be4:	68 b2 a7 10 80       	push   $0x8010a7b2
80104be9:	e8 bb b9 ff ff       	call   801005a9 <panic>
  }

  // The xchg is atomic.
  while(xchg(&lk->locked, 1) != 0)
80104bee:	90                   	nop
80104bef:	8b 45 08             	mov    0x8(%ebp),%eax
80104bf2:	83 ec 08             	sub    $0x8,%esp
80104bf5:	6a 01                	push   $0x1
80104bf7:	50                   	push   %eax
80104bf8:	e8 89 ff ff ff       	call   80104b86 <xchg>
80104bfd:	83 c4 10             	add    $0x10,%esp
80104c00:	85 c0                	test   %eax,%eax
80104c02:	75 eb                	jne    80104bef <acquire+0x2d>
    ;

  // Tell the C compiler and the processor to not move loads or stores
  // past this point, to ensure that the critical section's memory
  // references happen after the lock is acquired.
  __sync_synchronize();
80104c04:	f0 83 0c 24 00       	lock orl $0x0,(%esp)

  // Record info about lock acquisition for debugging.
  lk->cpu = mycpu();
80104c09:	8b 5d 08             	mov    0x8(%ebp),%ebx
80104c0c:	e8 6b f2 ff ff       	call   80103e7c <mycpu>
80104c11:	89 43 08             	mov    %eax,0x8(%ebx)
  getcallerpcs(&lk, lk->pcs);
80104c14:	8b 45 08             	mov    0x8(%ebp),%eax
80104c17:	83 c0 0c             	add    $0xc,%eax
80104c1a:	83 ec 08             	sub    $0x8,%esp
80104c1d:	50                   	push   %eax
80104c1e:	8d 45 08             	lea    0x8(%ebp),%eax
80104c21:	50                   	push   %eax
80104c22:	e8 5b 00 00 00       	call   80104c82 <getcallerpcs>
80104c27:	83 c4 10             	add    $0x10,%esp
}
80104c2a:	90                   	nop
80104c2b:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104c2e:	c9                   	leave
80104c2f:	c3                   	ret

80104c30 <release>:

// Release the lock.
void
release(struct spinlock *lk)
{
80104c30:	55                   	push   %ebp
80104c31:	89 e5                	mov    %esp,%ebp
80104c33:	83 ec 08             	sub    $0x8,%esp
  if(!holding(lk))
80104c36:	83 ec 0c             	sub    $0xc,%esp
80104c39:	ff 75 08             	push   0x8(%ebp)
80104c3c:	e8 bc 00 00 00       	call   80104cfd <holding>
80104c41:	83 c4 10             	add    $0x10,%esp
80104c44:	85 c0                	test   %eax,%eax
80104c46:	75 0d                	jne    80104c55 <release+0x25>
    panic("release");
80104c48:	83 ec 0c             	sub    $0xc,%esp
80104c4b:	68 ba a7 10 80       	push   $0x8010a7ba
80104c50:	e8 54 b9 ff ff       	call   801005a9 <panic>

  lk->pcs[0] = 0;
80104c55:	8b 45 08             	mov    0x8(%ebp),%eax
80104c58:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
  lk->cpu = 0;
80104c5f:	8b 45 08             	mov    0x8(%ebp),%eax
80104c62:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
  // Tell the C compiler and the processor to not move loads or stores
  // past this point, to ensure that all the stores in the critical
  // section are visible to other cores before the lock is released.
  // Both the C compiler and the hardware may re-order loads and
  // stores; __sync_synchronize() tells them both not to.
  __sync_synchronize();
80104c69:	f0 83 0c 24 00       	lock orl $0x0,(%esp)

  // Release the lock, equivalent to lk->locked = 0.
  // This code can't use a C assignment, since it might
  // not be atomic. A real OS would use C atomics here.
  asm volatile("movl $0, %0" : "+m" (lk->locked) : );
80104c6e:	8b 45 08             	mov    0x8(%ebp),%eax
80104c71:	8b 55 08             	mov    0x8(%ebp),%edx
80104c74:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  popcli();
80104c7a:	e8 fb 00 00 00       	call   80104d7a <popcli>
}
80104c7f:	90                   	nop
80104c80:	c9                   	leave
80104c81:	c3                   	ret

80104c82 <getcallerpcs>:

// Record the current call stack in pcs[] by following the %ebp chain.
void
getcallerpcs(void *v, uint pcs[])
{
80104c82:	55                   	push   %ebp
80104c83:	89 e5                	mov    %esp,%ebp
80104c85:	83 ec 10             	sub    $0x10,%esp
  uint *ebp;
  int i;

  ebp = (uint*)v - 2;
80104c88:	8b 45 08             	mov    0x8(%ebp),%eax
80104c8b:	83 e8 08             	sub    $0x8,%eax
80104c8e:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80104c91:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80104c98:	eb 38                	jmp    80104cd2 <getcallerpcs+0x50>
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
80104c9a:	83 7d fc 00          	cmpl   $0x0,-0x4(%ebp)
80104c9e:	74 53                	je     80104cf3 <getcallerpcs+0x71>
80104ca0:	81 7d fc ff ff ff 7f 	cmpl   $0x7fffffff,-0x4(%ebp)
80104ca7:	76 4a                	jbe    80104cf3 <getcallerpcs+0x71>
80104ca9:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%ebp)
80104cad:	74 44                	je     80104cf3 <getcallerpcs+0x71>
      break;
    pcs[i] = ebp[1];     // saved %eip
80104caf:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104cb2:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80104cb9:	8b 45 0c             	mov    0xc(%ebp),%eax
80104cbc:	01 c2                	add    %eax,%edx
80104cbe:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104cc1:	8b 40 04             	mov    0x4(%eax),%eax
80104cc4:	89 02                	mov    %eax,(%edx)
    ebp = (uint*)ebp[0]; // saved %ebp
80104cc6:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104cc9:	8b 00                	mov    (%eax),%eax
80104ccb:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80104cce:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80104cd2:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80104cd6:	7e c2                	jle    80104c9a <getcallerpcs+0x18>
  }
  for(; i < 10; i++)
80104cd8:	eb 19                	jmp    80104cf3 <getcallerpcs+0x71>
    pcs[i] = 0;
80104cda:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104cdd:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80104ce4:	8b 45 0c             	mov    0xc(%ebp),%eax
80104ce7:	01 d0                	add    %edx,%eax
80104ce9:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
80104cef:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80104cf3:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80104cf7:	7e e1                	jle    80104cda <getcallerpcs+0x58>
}
80104cf9:	90                   	nop
80104cfa:	90                   	nop
80104cfb:	c9                   	leave
80104cfc:	c3                   	ret

80104cfd <holding>:

// Check whether this cpu is holding the lock.
int
holding(struct spinlock *lock)
{
80104cfd:	55                   	push   %ebp
80104cfe:	89 e5                	mov    %esp,%ebp
80104d00:	53                   	push   %ebx
80104d01:	83 ec 04             	sub    $0x4,%esp
  return lock->locked && lock->cpu == mycpu();
80104d04:	8b 45 08             	mov    0x8(%ebp),%eax
80104d07:	8b 00                	mov    (%eax),%eax
80104d09:	85 c0                	test   %eax,%eax
80104d0b:	74 16                	je     80104d23 <holding+0x26>
80104d0d:	8b 45 08             	mov    0x8(%ebp),%eax
80104d10:	8b 58 08             	mov    0x8(%eax),%ebx
80104d13:	e8 64 f1 ff ff       	call   80103e7c <mycpu>
80104d18:	39 c3                	cmp    %eax,%ebx
80104d1a:	75 07                	jne    80104d23 <holding+0x26>
80104d1c:	b8 01 00 00 00       	mov    $0x1,%eax
80104d21:	eb 05                	jmp    80104d28 <holding+0x2b>
80104d23:	b8 00 00 00 00       	mov    $0x0,%eax
}
80104d28:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104d2b:	c9                   	leave
80104d2c:	c3                   	ret

80104d2d <pushcli>:
// it takes two popcli to undo two pushcli.  Also, if interrupts
// are off, then pushcli, popcli leaves them off.

void
pushcli(void)
{
80104d2d:	55                   	push   %ebp
80104d2e:	89 e5                	mov    %esp,%ebp
80104d30:	83 ec 18             	sub    $0x18,%esp
  int eflags;

  eflags = readeflags();
80104d33:	e8 30 fe ff ff       	call   80104b68 <readeflags>
80104d38:	89 45 f4             	mov    %eax,-0xc(%ebp)
  cli();
80104d3b:	e8 38 fe ff ff       	call   80104b78 <cli>
  if(mycpu()->ncli == 0)
80104d40:	e8 37 f1 ff ff       	call   80103e7c <mycpu>
80104d45:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80104d4b:	85 c0                	test   %eax,%eax
80104d4d:	75 14                	jne    80104d63 <pushcli+0x36>
    mycpu()->intena = eflags & FL_IF;
80104d4f:	e8 28 f1 ff ff       	call   80103e7c <mycpu>
80104d54:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104d57:	81 e2 00 02 00 00    	and    $0x200,%edx
80104d5d:	89 90 a8 00 00 00    	mov    %edx,0xa8(%eax)
  mycpu()->ncli += 1;
80104d63:	e8 14 f1 ff ff       	call   80103e7c <mycpu>
80104d68:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
80104d6e:	83 c2 01             	add    $0x1,%edx
80104d71:	89 90 a4 00 00 00    	mov    %edx,0xa4(%eax)
}
80104d77:	90                   	nop
80104d78:	c9                   	leave
80104d79:	c3                   	ret

80104d7a <popcli>:

void
popcli(void)
{
80104d7a:	55                   	push   %ebp
80104d7b:	89 e5                	mov    %esp,%ebp
80104d7d:	83 ec 08             	sub    $0x8,%esp
  if(readeflags()&FL_IF)
80104d80:	e8 e3 fd ff ff       	call   80104b68 <readeflags>
80104d85:	25 00 02 00 00       	and    $0x200,%eax
80104d8a:	85 c0                	test   %eax,%eax
80104d8c:	74 0d                	je     80104d9b <popcli+0x21>
    panic("popcli - interruptible");
80104d8e:	83 ec 0c             	sub    $0xc,%esp
80104d91:	68 c2 a7 10 80       	push   $0x8010a7c2
80104d96:	e8 0e b8 ff ff       	call   801005a9 <panic>
  if(--mycpu()->ncli < 0)
80104d9b:	e8 dc f0 ff ff       	call   80103e7c <mycpu>
80104da0:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
80104da6:	83 ea 01             	sub    $0x1,%edx
80104da9:	89 90 a4 00 00 00    	mov    %edx,0xa4(%eax)
80104daf:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80104db5:	85 c0                	test   %eax,%eax
80104db7:	79 0d                	jns    80104dc6 <popcli+0x4c>
    panic("popcli");
80104db9:	83 ec 0c             	sub    $0xc,%esp
80104dbc:	68 d9 a7 10 80       	push   $0x8010a7d9
80104dc1:	e8 e3 b7 ff ff       	call   801005a9 <panic>
  if(mycpu()->ncli == 0 && mycpu()->intena)
80104dc6:	e8 b1 f0 ff ff       	call   80103e7c <mycpu>
80104dcb:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80104dd1:	85 c0                	test   %eax,%eax
80104dd3:	75 14                	jne    80104de9 <popcli+0x6f>
80104dd5:	e8 a2 f0 ff ff       	call   80103e7c <mycpu>
80104dda:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
80104de0:	85 c0                	test   %eax,%eax
80104de2:	74 05                	je     80104de9 <popcli+0x6f>
    sti();
80104de4:	e8 96 fd ff ff       	call   80104b7f <sti>
}
80104de9:	90                   	nop
80104dea:	c9                   	leave
80104deb:	c3                   	ret

80104dec <stosb>:
{
80104dec:	55                   	push   %ebp
80104ded:	89 e5                	mov    %esp,%ebp
80104def:	57                   	push   %edi
80104df0:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
80104df1:	8b 4d 08             	mov    0x8(%ebp),%ecx
80104df4:	8b 55 10             	mov    0x10(%ebp),%edx
80104df7:	8b 45 0c             	mov    0xc(%ebp),%eax
80104dfa:	89 cb                	mov    %ecx,%ebx
80104dfc:	89 df                	mov    %ebx,%edi
80104dfe:	89 d1                	mov    %edx,%ecx
80104e00:	fc                   	cld
80104e01:	f3 aa                	rep stos %al,%es:(%edi)
80104e03:	89 ca                	mov    %ecx,%edx
80104e05:	89 fb                	mov    %edi,%ebx
80104e07:	89 5d 08             	mov    %ebx,0x8(%ebp)
80104e0a:	89 55 10             	mov    %edx,0x10(%ebp)
}
80104e0d:	90                   	nop
80104e0e:	5b                   	pop    %ebx
80104e0f:	5f                   	pop    %edi
80104e10:	5d                   	pop    %ebp
80104e11:	c3                   	ret

80104e12 <stosl>:
{
80104e12:	55                   	push   %ebp
80104e13:	89 e5                	mov    %esp,%ebp
80104e15:	57                   	push   %edi
80104e16:	53                   	push   %ebx
  asm volatile("cld; rep stosl" :
80104e17:	8b 4d 08             	mov    0x8(%ebp),%ecx
80104e1a:	8b 55 10             	mov    0x10(%ebp),%edx
80104e1d:	8b 45 0c             	mov    0xc(%ebp),%eax
80104e20:	89 cb                	mov    %ecx,%ebx
80104e22:	89 df                	mov    %ebx,%edi
80104e24:	89 d1                	mov    %edx,%ecx
80104e26:	fc                   	cld
80104e27:	f3 ab                	rep stos %eax,%es:(%edi)
80104e29:	89 ca                	mov    %ecx,%edx
80104e2b:	89 fb                	mov    %edi,%ebx
80104e2d:	89 5d 08             	mov    %ebx,0x8(%ebp)
80104e30:	89 55 10             	mov    %edx,0x10(%ebp)
}
80104e33:	90                   	nop
80104e34:	5b                   	pop    %ebx
80104e35:	5f                   	pop    %edi
80104e36:	5d                   	pop    %ebp
80104e37:	c3                   	ret

80104e38 <memset>:
#include "types.h"
#include "x86.h"

void*
memset(void *dst, int c, uint n)
{
80104e38:	55                   	push   %ebp
80104e39:	89 e5                	mov    %esp,%ebp
  if ((int)dst%4 == 0 && n%4 == 0){
80104e3b:	8b 45 08             	mov    0x8(%ebp),%eax
80104e3e:	83 e0 03             	and    $0x3,%eax
80104e41:	85 c0                	test   %eax,%eax
80104e43:	75 43                	jne    80104e88 <memset+0x50>
80104e45:	8b 45 10             	mov    0x10(%ebp),%eax
80104e48:	83 e0 03             	and    $0x3,%eax
80104e4b:	85 c0                	test   %eax,%eax
80104e4d:	75 39                	jne    80104e88 <memset+0x50>
    c &= 0xFF;
80104e4f:	81 65 0c ff 00 00 00 	andl   $0xff,0xc(%ebp)
    stosl(dst, (c<<24)|(c<<16)|(c<<8)|c, n/4);
80104e56:	8b 45 10             	mov    0x10(%ebp),%eax
80104e59:	c1 e8 02             	shr    $0x2,%eax
80104e5c:	89 c1                	mov    %eax,%ecx
80104e5e:	8b 45 0c             	mov    0xc(%ebp),%eax
80104e61:	c1 e0 18             	shl    $0x18,%eax
80104e64:	89 c2                	mov    %eax,%edx
80104e66:	8b 45 0c             	mov    0xc(%ebp),%eax
80104e69:	c1 e0 10             	shl    $0x10,%eax
80104e6c:	09 c2                	or     %eax,%edx
80104e6e:	8b 45 0c             	mov    0xc(%ebp),%eax
80104e71:	c1 e0 08             	shl    $0x8,%eax
80104e74:	09 d0                	or     %edx,%eax
80104e76:	0b 45 0c             	or     0xc(%ebp),%eax
80104e79:	51                   	push   %ecx
80104e7a:	50                   	push   %eax
80104e7b:	ff 75 08             	push   0x8(%ebp)
80104e7e:	e8 8f ff ff ff       	call   80104e12 <stosl>
80104e83:	83 c4 0c             	add    $0xc,%esp
80104e86:	eb 12                	jmp    80104e9a <memset+0x62>
  } else
    stosb(dst, c, n);
80104e88:	8b 45 10             	mov    0x10(%ebp),%eax
80104e8b:	50                   	push   %eax
80104e8c:	ff 75 0c             	push   0xc(%ebp)
80104e8f:	ff 75 08             	push   0x8(%ebp)
80104e92:	e8 55 ff ff ff       	call   80104dec <stosb>
80104e97:	83 c4 0c             	add    $0xc,%esp
  return dst;
80104e9a:	8b 45 08             	mov    0x8(%ebp),%eax
}
80104e9d:	c9                   	leave
80104e9e:	c3                   	ret

80104e9f <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
80104e9f:	55                   	push   %ebp
80104ea0:	89 e5                	mov    %esp,%ebp
80104ea2:	83 ec 10             	sub    $0x10,%esp
  const uchar *s1, *s2;

  s1 = v1;
80104ea5:	8b 45 08             	mov    0x8(%ebp),%eax
80104ea8:	89 45 fc             	mov    %eax,-0x4(%ebp)
  s2 = v2;
80104eab:	8b 45 0c             	mov    0xc(%ebp),%eax
80104eae:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0){
80104eb1:	eb 2e                	jmp    80104ee1 <memcmp+0x42>
    if(*s1 != *s2)
80104eb3:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104eb6:	0f b6 10             	movzbl (%eax),%edx
80104eb9:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104ebc:	0f b6 00             	movzbl (%eax),%eax
80104ebf:	38 c2                	cmp    %al,%dl
80104ec1:	74 16                	je     80104ed9 <memcmp+0x3a>
      return *s1 - *s2;
80104ec3:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104ec6:	0f b6 00             	movzbl (%eax),%eax
80104ec9:	0f b6 d0             	movzbl %al,%edx
80104ecc:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104ecf:	0f b6 00             	movzbl (%eax),%eax
80104ed2:	0f b6 c0             	movzbl %al,%eax
80104ed5:	29 c2                	sub    %eax,%edx
80104ed7:	eb 1a                	jmp    80104ef3 <memcmp+0x54>
    s1++, s2++;
80104ed9:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80104edd:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
  while(n-- > 0){
80104ee1:	8b 45 10             	mov    0x10(%ebp),%eax
80104ee4:	8d 50 ff             	lea    -0x1(%eax),%edx
80104ee7:	89 55 10             	mov    %edx,0x10(%ebp)
80104eea:	85 c0                	test   %eax,%eax
80104eec:	75 c5                	jne    80104eb3 <memcmp+0x14>
  }

  return 0;
80104eee:	ba 00 00 00 00       	mov    $0x0,%edx
}
80104ef3:	89 d0                	mov    %edx,%eax
80104ef5:	c9                   	leave
80104ef6:	c3                   	ret

80104ef7 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
80104ef7:	55                   	push   %ebp
80104ef8:	89 e5                	mov    %esp,%ebp
80104efa:	83 ec 10             	sub    $0x10,%esp
  const char *s;
  char *d;

  s = src;
80104efd:	8b 45 0c             	mov    0xc(%ebp),%eax
80104f00:	89 45 fc             	mov    %eax,-0x4(%ebp)
  d = dst;
80104f03:	8b 45 08             	mov    0x8(%ebp),%eax
80104f06:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(s < d && s + n > d){
80104f09:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104f0c:	3b 45 f8             	cmp    -0x8(%ebp),%eax
80104f0f:	73 54                	jae    80104f65 <memmove+0x6e>
80104f11:	8b 55 fc             	mov    -0x4(%ebp),%edx
80104f14:	8b 45 10             	mov    0x10(%ebp),%eax
80104f17:	01 d0                	add    %edx,%eax
80104f19:	39 45 f8             	cmp    %eax,-0x8(%ebp)
80104f1c:	73 47                	jae    80104f65 <memmove+0x6e>
    s += n;
80104f1e:	8b 45 10             	mov    0x10(%ebp),%eax
80104f21:	01 45 fc             	add    %eax,-0x4(%ebp)
    d += n;
80104f24:	8b 45 10             	mov    0x10(%ebp),%eax
80104f27:	01 45 f8             	add    %eax,-0x8(%ebp)
    while(n-- > 0)
80104f2a:	eb 13                	jmp    80104f3f <memmove+0x48>
      *--d = *--s;
80104f2c:	83 6d fc 01          	subl   $0x1,-0x4(%ebp)
80104f30:	83 6d f8 01          	subl   $0x1,-0x8(%ebp)
80104f34:	8b 45 fc             	mov    -0x4(%ebp),%eax
80104f37:	0f b6 10             	movzbl (%eax),%edx
80104f3a:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104f3d:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
80104f3f:	8b 45 10             	mov    0x10(%ebp),%eax
80104f42:	8d 50 ff             	lea    -0x1(%eax),%edx
80104f45:	89 55 10             	mov    %edx,0x10(%ebp)
80104f48:	85 c0                	test   %eax,%eax
80104f4a:	75 e0                	jne    80104f2c <memmove+0x35>
  if(s < d && s + n > d){
80104f4c:	eb 24                	jmp    80104f72 <memmove+0x7b>
  } else
    while(n-- > 0)
      *d++ = *s++;
80104f4e:	8b 55 fc             	mov    -0x4(%ebp),%edx
80104f51:	8d 42 01             	lea    0x1(%edx),%eax
80104f54:	89 45 fc             	mov    %eax,-0x4(%ebp)
80104f57:	8b 45 f8             	mov    -0x8(%ebp),%eax
80104f5a:	8d 48 01             	lea    0x1(%eax),%ecx
80104f5d:	89 4d f8             	mov    %ecx,-0x8(%ebp)
80104f60:	0f b6 12             	movzbl (%edx),%edx
80104f63:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
80104f65:	8b 45 10             	mov    0x10(%ebp),%eax
80104f68:	8d 50 ff             	lea    -0x1(%eax),%edx
80104f6b:	89 55 10             	mov    %edx,0x10(%ebp)
80104f6e:	85 c0                	test   %eax,%eax
80104f70:	75 dc                	jne    80104f4e <memmove+0x57>

  return dst;
80104f72:	8b 45 08             	mov    0x8(%ebp),%eax
}
80104f75:	c9                   	leave
80104f76:	c3                   	ret

80104f77 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
80104f77:	55                   	push   %ebp
80104f78:	89 e5                	mov    %esp,%ebp
  return memmove(dst, src, n);
80104f7a:	ff 75 10             	push   0x10(%ebp)
80104f7d:	ff 75 0c             	push   0xc(%ebp)
80104f80:	ff 75 08             	push   0x8(%ebp)
80104f83:	e8 6f ff ff ff       	call   80104ef7 <memmove>
80104f88:	83 c4 0c             	add    $0xc,%esp
}
80104f8b:	c9                   	leave
80104f8c:	c3                   	ret

80104f8d <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
80104f8d:	55                   	push   %ebp
80104f8e:	89 e5                	mov    %esp,%ebp
  while(n > 0 && *p && *p == *q)
80104f90:	eb 0c                	jmp    80104f9e <strncmp+0x11>
    n--, p++, q++;
80104f92:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
80104f96:	83 45 08 01          	addl   $0x1,0x8(%ebp)
80104f9a:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(n > 0 && *p && *p == *q)
80104f9e:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80104fa2:	74 1a                	je     80104fbe <strncmp+0x31>
80104fa4:	8b 45 08             	mov    0x8(%ebp),%eax
80104fa7:	0f b6 00             	movzbl (%eax),%eax
80104faa:	84 c0                	test   %al,%al
80104fac:	74 10                	je     80104fbe <strncmp+0x31>
80104fae:	8b 45 08             	mov    0x8(%ebp),%eax
80104fb1:	0f b6 10             	movzbl (%eax),%edx
80104fb4:	8b 45 0c             	mov    0xc(%ebp),%eax
80104fb7:	0f b6 00             	movzbl (%eax),%eax
80104fba:	38 c2                	cmp    %al,%dl
80104fbc:	74 d4                	je     80104f92 <strncmp+0x5>
  if(n == 0)
80104fbe:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80104fc2:	75 07                	jne    80104fcb <strncmp+0x3e>
    return 0;
80104fc4:	ba 00 00 00 00       	mov    $0x0,%edx
80104fc9:	eb 14                	jmp    80104fdf <strncmp+0x52>
  return (uchar)*p - (uchar)*q;
80104fcb:	8b 45 08             	mov    0x8(%ebp),%eax
80104fce:	0f b6 00             	movzbl (%eax),%eax
80104fd1:	0f b6 d0             	movzbl %al,%edx
80104fd4:	8b 45 0c             	mov    0xc(%ebp),%eax
80104fd7:	0f b6 00             	movzbl (%eax),%eax
80104fda:	0f b6 c0             	movzbl %al,%eax
80104fdd:	29 c2                	sub    %eax,%edx
}
80104fdf:	89 d0                	mov    %edx,%eax
80104fe1:	5d                   	pop    %ebp
80104fe2:	c3                   	ret

80104fe3 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
80104fe3:	55                   	push   %ebp
80104fe4:	89 e5                	mov    %esp,%ebp
80104fe6:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
80104fe9:	8b 45 08             	mov    0x8(%ebp),%eax
80104fec:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while(n-- > 0 && (*s++ = *t++) != 0)
80104fef:	90                   	nop
80104ff0:	8b 45 10             	mov    0x10(%ebp),%eax
80104ff3:	8d 50 ff             	lea    -0x1(%eax),%edx
80104ff6:	89 55 10             	mov    %edx,0x10(%ebp)
80104ff9:	85 c0                	test   %eax,%eax
80104ffb:	7e 2c                	jle    80105029 <strncpy+0x46>
80104ffd:	8b 55 0c             	mov    0xc(%ebp),%edx
80105000:	8d 42 01             	lea    0x1(%edx),%eax
80105003:	89 45 0c             	mov    %eax,0xc(%ebp)
80105006:	8b 45 08             	mov    0x8(%ebp),%eax
80105009:	8d 48 01             	lea    0x1(%eax),%ecx
8010500c:	89 4d 08             	mov    %ecx,0x8(%ebp)
8010500f:	0f b6 12             	movzbl (%edx),%edx
80105012:	88 10                	mov    %dl,(%eax)
80105014:	0f b6 00             	movzbl (%eax),%eax
80105017:	84 c0                	test   %al,%al
80105019:	75 d5                	jne    80104ff0 <strncpy+0xd>
    ;
  while(n-- > 0)
8010501b:	eb 0c                	jmp    80105029 <strncpy+0x46>
    *s++ = 0;
8010501d:	8b 45 08             	mov    0x8(%ebp),%eax
80105020:	8d 50 01             	lea    0x1(%eax),%edx
80105023:	89 55 08             	mov    %edx,0x8(%ebp)
80105026:	c6 00 00             	movb   $0x0,(%eax)
  while(n-- > 0)
80105029:	8b 45 10             	mov    0x10(%ebp),%eax
8010502c:	8d 50 ff             	lea    -0x1(%eax),%edx
8010502f:	89 55 10             	mov    %edx,0x10(%ebp)
80105032:	85 c0                	test   %eax,%eax
80105034:	7f e7                	jg     8010501d <strncpy+0x3a>
  return os;
80105036:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105039:	c9                   	leave
8010503a:	c3                   	ret

8010503b <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
8010503b:	55                   	push   %ebp
8010503c:	89 e5                	mov    %esp,%ebp
8010503e:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
80105041:	8b 45 08             	mov    0x8(%ebp),%eax
80105044:	89 45 fc             	mov    %eax,-0x4(%ebp)
  if(n <= 0)
80105047:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010504b:	7f 05                	jg     80105052 <safestrcpy+0x17>
    return os;
8010504d:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105050:	eb 32                	jmp    80105084 <safestrcpy+0x49>
  while(--n > 0 && (*s++ = *t++) != 0)
80105052:	90                   	nop
80105053:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
80105057:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010505b:	7e 1e                	jle    8010507b <safestrcpy+0x40>
8010505d:	8b 55 0c             	mov    0xc(%ebp),%edx
80105060:	8d 42 01             	lea    0x1(%edx),%eax
80105063:	89 45 0c             	mov    %eax,0xc(%ebp)
80105066:	8b 45 08             	mov    0x8(%ebp),%eax
80105069:	8d 48 01             	lea    0x1(%eax),%ecx
8010506c:	89 4d 08             	mov    %ecx,0x8(%ebp)
8010506f:	0f b6 12             	movzbl (%edx),%edx
80105072:	88 10                	mov    %dl,(%eax)
80105074:	0f b6 00             	movzbl (%eax),%eax
80105077:	84 c0                	test   %al,%al
80105079:	75 d8                	jne    80105053 <safestrcpy+0x18>
    ;
  *s = 0;
8010507b:	8b 45 08             	mov    0x8(%ebp),%eax
8010507e:	c6 00 00             	movb   $0x0,(%eax)
  return os;
80105081:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105084:	c9                   	leave
80105085:	c3                   	ret

80105086 <strlen>:

int
strlen(const char *s)
{
80105086:	55                   	push   %ebp
80105087:	89 e5                	mov    %esp,%ebp
80105089:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
8010508c:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80105093:	eb 04                	jmp    80105099 <strlen+0x13>
80105095:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105099:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010509c:	8b 45 08             	mov    0x8(%ebp),%eax
8010509f:	01 d0                	add    %edx,%eax
801050a1:	0f b6 00             	movzbl (%eax),%eax
801050a4:	84 c0                	test   %al,%al
801050a6:	75 ed                	jne    80105095 <strlen+0xf>
    ;
  return n;
801050a8:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801050ab:	c9                   	leave
801050ac:	c3                   	ret

801050ad <swtch>:
# a struct context, and save its address in *old.
# Switch stacks to new and pop previously-saved registers.

.globl swtch
swtch:
  movl 4(%esp), %eax
801050ad:	8b 44 24 04          	mov    0x4(%esp),%eax
  movl 8(%esp), %edx
801050b1:	8b 54 24 08          	mov    0x8(%esp),%edx

  # Save old callee-save registers
  pushl %ebp
801050b5:	55                   	push   %ebp
  pushl %ebx
801050b6:	53                   	push   %ebx
  pushl %esi
801050b7:	56                   	push   %esi
  pushl %edi
801050b8:	57                   	push   %edi

  # Switch stacks
  movl %esp, (%eax)
801050b9:	89 20                	mov    %esp,(%eax)
  movl %edx, %esp
801050bb:	89 d4                	mov    %edx,%esp

  # Load new callee-save registers
  popl %edi
801050bd:	5f                   	pop    %edi
  popl %esi
801050be:	5e                   	pop    %esi
  popl %ebx
801050bf:	5b                   	pop    %ebx
  popl %ebp
801050c0:	5d                   	pop    %ebp
  ret
801050c1:	c3                   	ret

801050c2 <fetchint>:
// to a saved program counter, and then the first argument.

// Fetch the int at addr from the current process.
int
fetchint(uint addr, int *ip)
{
801050c2:	55                   	push   %ebp
801050c3:	89 e5                	mov    %esp,%ebp
801050c5:	83 ec 18             	sub    $0x18,%esp
  struct proc *curproc = myproc();
801050c8:	e8 27 ee ff ff       	call   80103ef4 <myproc>
801050cd:	89 45 f4             	mov    %eax,-0xc(%ebp)

  if(addr >= curproc->sz || addr+4 > curproc->sz)
801050d0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050d3:	8b 00                	mov    (%eax),%eax
801050d5:	39 45 08             	cmp    %eax,0x8(%ebp)
801050d8:	73 0f                	jae    801050e9 <fetchint+0x27>
801050da:	8b 45 08             	mov    0x8(%ebp),%eax
801050dd:	8d 50 04             	lea    0x4(%eax),%edx
801050e0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050e3:	8b 00                	mov    (%eax),%eax
801050e5:	39 d0                	cmp    %edx,%eax
801050e7:	73 07                	jae    801050f0 <fetchint+0x2e>
    return -1;
801050e9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801050ee:	eb 0f                	jmp    801050ff <fetchint+0x3d>
  *ip = *(int*)(addr);
801050f0:	8b 45 08             	mov    0x8(%ebp),%eax
801050f3:	8b 10                	mov    (%eax),%edx
801050f5:	8b 45 0c             	mov    0xc(%ebp),%eax
801050f8:	89 10                	mov    %edx,(%eax)
  return 0;
801050fa:	b8 00 00 00 00       	mov    $0x0,%eax
}
801050ff:	c9                   	leave
80105100:	c3                   	ret

80105101 <fetchstr>:
// Fetch the nul-terminated string at addr from the current process.
// Doesn't actually copy the string - just sets *pp to point at it.
// Returns length of string, not including nul.
int
fetchstr(uint addr, char **pp)
{
80105101:	55                   	push   %ebp
80105102:	89 e5                	mov    %esp,%ebp
80105104:	83 ec 18             	sub    $0x18,%esp
  char *s, *ep;
  struct proc *curproc = myproc();
80105107:	e8 e8 ed ff ff       	call   80103ef4 <myproc>
8010510c:	89 45 f0             	mov    %eax,-0x10(%ebp)

  if(addr >= curproc->sz)
8010510f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105112:	8b 00                	mov    (%eax),%eax
80105114:	39 45 08             	cmp    %eax,0x8(%ebp)
80105117:	72 07                	jb     80105120 <fetchstr+0x1f>
    return -1;
80105119:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010511e:	eb 41                	jmp    80105161 <fetchstr+0x60>
  *pp = (char*)addr;
80105120:	8b 55 08             	mov    0x8(%ebp),%edx
80105123:	8b 45 0c             	mov    0xc(%ebp),%eax
80105126:	89 10                	mov    %edx,(%eax)
  ep = (char*)curproc->sz;
80105128:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010512b:	8b 00                	mov    (%eax),%eax
8010512d:	89 45 ec             	mov    %eax,-0x14(%ebp)
  for(s = *pp; s < ep; s++){
80105130:	8b 45 0c             	mov    0xc(%ebp),%eax
80105133:	8b 00                	mov    (%eax),%eax
80105135:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105138:	eb 1a                	jmp    80105154 <fetchstr+0x53>
    if(*s == 0)
8010513a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010513d:	0f b6 00             	movzbl (%eax),%eax
80105140:	84 c0                	test   %al,%al
80105142:	75 0c                	jne    80105150 <fetchstr+0x4f>
      return s - *pp;
80105144:	8b 45 0c             	mov    0xc(%ebp),%eax
80105147:	8b 10                	mov    (%eax),%edx
80105149:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010514c:	29 d0                	sub    %edx,%eax
8010514e:	eb 11                	jmp    80105161 <fetchstr+0x60>
  for(s = *pp; s < ep; s++){
80105150:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80105154:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105157:	3b 45 ec             	cmp    -0x14(%ebp),%eax
8010515a:	72 de                	jb     8010513a <fetchstr+0x39>
  }
  return -1;
8010515c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105161:	c9                   	leave
80105162:	c3                   	ret

80105163 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
80105163:	55                   	push   %ebp
80105164:	89 e5                	mov    %esp,%ebp
80105166:	83 ec 08             	sub    $0x8,%esp
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
80105169:	e8 86 ed ff ff       	call   80103ef4 <myproc>
8010516e:	8b 40 18             	mov    0x18(%eax),%eax
80105171:	8b 40 44             	mov    0x44(%eax),%eax
80105174:	8b 55 08             	mov    0x8(%ebp),%edx
80105177:	c1 e2 02             	shl    $0x2,%edx
8010517a:	01 d0                	add    %edx,%eax
8010517c:	83 c0 04             	add    $0x4,%eax
8010517f:	83 ec 08             	sub    $0x8,%esp
80105182:	ff 75 0c             	push   0xc(%ebp)
80105185:	50                   	push   %eax
80105186:	e8 37 ff ff ff       	call   801050c2 <fetchint>
8010518b:	83 c4 10             	add    $0x10,%esp
}
8010518e:	c9                   	leave
8010518f:	c3                   	ret

80105190 <argptr>:
// Fetch the nth word-sized system call argument as a pointer
// to a block of memory of size bytes.  Check that the pointer
// lies within the process address space.
int
argptr(int n, char **pp, int size)
{
80105190:	55                   	push   %ebp
80105191:	89 e5                	mov    %esp,%ebp
80105193:	83 ec 18             	sub    $0x18,%esp
  int i;
  struct proc *curproc = myproc();
80105196:	e8 59 ed ff ff       	call   80103ef4 <myproc>
8010519b:	89 45 f4             	mov    %eax,-0xc(%ebp)
 
  if(argint(n, &i) < 0)
8010519e:	83 ec 08             	sub    $0x8,%esp
801051a1:	8d 45 f0             	lea    -0x10(%ebp),%eax
801051a4:	50                   	push   %eax
801051a5:	ff 75 08             	push   0x8(%ebp)
801051a8:	e8 b6 ff ff ff       	call   80105163 <argint>
801051ad:	83 c4 10             	add    $0x10,%esp
801051b0:	85 c0                	test   %eax,%eax
801051b2:	79 07                	jns    801051bb <argptr+0x2b>
    return -1;
801051b4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801051b9:	eb 3b                	jmp    801051f6 <argptr+0x66>
  if(size < 0 || (uint)i >= curproc->sz || (uint)i+size > curproc->sz)
801051bb:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801051bf:	78 1f                	js     801051e0 <argptr+0x50>
801051c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801051c4:	8b 00                	mov    (%eax),%eax
801051c6:	8b 55 f0             	mov    -0x10(%ebp),%edx
801051c9:	39 c2                	cmp    %eax,%edx
801051cb:	73 13                	jae    801051e0 <argptr+0x50>
801051cd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801051d0:	89 c2                	mov    %eax,%edx
801051d2:	8b 45 10             	mov    0x10(%ebp),%eax
801051d5:	01 c2                	add    %eax,%edx
801051d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801051da:	8b 00                	mov    (%eax),%eax
801051dc:	39 d0                	cmp    %edx,%eax
801051de:	73 07                	jae    801051e7 <argptr+0x57>
    return -1;
801051e0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801051e5:	eb 0f                	jmp    801051f6 <argptr+0x66>
  *pp = (char*)i;
801051e7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801051ea:	89 c2                	mov    %eax,%edx
801051ec:	8b 45 0c             	mov    0xc(%ebp),%eax
801051ef:	89 10                	mov    %edx,(%eax)
  return 0;
801051f1:	b8 00 00 00 00       	mov    $0x0,%eax
}
801051f6:	c9                   	leave
801051f7:	c3                   	ret

801051f8 <argstr>:
// Check that the pointer is valid and the string is nul-terminated.
// (There is no shared writable memory, so the string can't change
// between this check and being used by the kernel.)
int
argstr(int n, char **pp)
{
801051f8:	55                   	push   %ebp
801051f9:	89 e5                	mov    %esp,%ebp
801051fb:	83 ec 18             	sub    $0x18,%esp
  int addr;
  if(argint(n, &addr) < 0)
801051fe:	83 ec 08             	sub    $0x8,%esp
80105201:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105204:	50                   	push   %eax
80105205:	ff 75 08             	push   0x8(%ebp)
80105208:	e8 56 ff ff ff       	call   80105163 <argint>
8010520d:	83 c4 10             	add    $0x10,%esp
80105210:	85 c0                	test   %eax,%eax
80105212:	79 07                	jns    8010521b <argstr+0x23>
    return -1;
80105214:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105219:	eb 12                	jmp    8010522d <argstr+0x35>
  return fetchstr(addr, pp);
8010521b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010521e:	83 ec 08             	sub    $0x8,%esp
80105221:	ff 75 0c             	push   0xc(%ebp)
80105224:	50                   	push   %eax
80105225:	e8 d7 fe ff ff       	call   80105101 <fetchstr>
8010522a:	83 c4 10             	add    $0x10,%esp
}
8010522d:	c9                   	leave
8010522e:	c3                   	ret

8010522f <syscall>:
[SYS_uthread_init]  sys_uthread_init,
};

void
syscall(void)
{
8010522f:	55                   	push   %ebp
80105230:	89 e5                	mov    %esp,%ebp
80105232:	83 ec 18             	sub    $0x18,%esp
  int num;
  struct proc *curproc = myproc();
80105235:	e8 ba ec ff ff       	call   80103ef4 <myproc>
8010523a:	89 45 f4             	mov    %eax,-0xc(%ebp)

  num = curproc->tf->eax;
8010523d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105240:	8b 40 18             	mov    0x18(%eax),%eax
80105243:	8b 40 1c             	mov    0x1c(%eax),%eax
80105246:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
80105249:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010524d:	7e 2f                	jle    8010527e <syscall+0x4f>
8010524f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105252:	83 f8 16             	cmp    $0x16,%eax
80105255:	77 27                	ja     8010527e <syscall+0x4f>
80105257:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010525a:	8b 04 85 20 f0 10 80 	mov    -0x7fef0fe0(,%eax,4),%eax
80105261:	85 c0                	test   %eax,%eax
80105263:	74 19                	je     8010527e <syscall+0x4f>
    curproc->tf->eax = syscalls[num]();
80105265:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105268:	8b 04 85 20 f0 10 80 	mov    -0x7fef0fe0(,%eax,4),%eax
8010526f:	ff d0                	call   *%eax
80105271:	89 c2                	mov    %eax,%edx
80105273:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105276:	8b 40 18             	mov    0x18(%eax),%eax
80105279:	89 50 1c             	mov    %edx,0x1c(%eax)
8010527c:	eb 2c                	jmp    801052aa <syscall+0x7b>
  } else {
    cprintf("%d %s: unknown sys call %d\n",
            curproc->pid, curproc->name, num);
8010527e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105281:	8d 50 6c             	lea    0x6c(%eax),%edx
    cprintf("%d %s: unknown sys call %d\n",
80105284:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105287:	8b 40 10             	mov    0x10(%eax),%eax
8010528a:	ff 75 f0             	push   -0x10(%ebp)
8010528d:	52                   	push   %edx
8010528e:	50                   	push   %eax
8010528f:	68 e0 a7 10 80       	push   $0x8010a7e0
80105294:	e8 5b b1 ff ff       	call   801003f4 <cprintf>
80105299:	83 c4 10             	add    $0x10,%esp
    curproc->tf->eax = -1;
8010529c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010529f:	8b 40 18             	mov    0x18(%eax),%eax
801052a2:	c7 40 1c ff ff ff ff 	movl   $0xffffffff,0x1c(%eax)
  }
}
801052a9:	90                   	nop
801052aa:	90                   	nop
801052ab:	c9                   	leave
801052ac:	c3                   	ret

801052ad <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
801052ad:	55                   	push   %ebp
801052ae:	89 e5                	mov    %esp,%ebp
801052b0:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
801052b3:	83 ec 08             	sub    $0x8,%esp
801052b6:	8d 45 f0             	lea    -0x10(%ebp),%eax
801052b9:	50                   	push   %eax
801052ba:	ff 75 08             	push   0x8(%ebp)
801052bd:	e8 a1 fe ff ff       	call   80105163 <argint>
801052c2:	83 c4 10             	add    $0x10,%esp
801052c5:	85 c0                	test   %eax,%eax
801052c7:	79 07                	jns    801052d0 <argfd+0x23>
    return -1;
801052c9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801052ce:	eb 4f                	jmp    8010531f <argfd+0x72>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
801052d0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801052d3:	85 c0                	test   %eax,%eax
801052d5:	78 20                	js     801052f7 <argfd+0x4a>
801052d7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801052da:	83 f8 0f             	cmp    $0xf,%eax
801052dd:	7f 18                	jg     801052f7 <argfd+0x4a>
801052df:	e8 10 ec ff ff       	call   80103ef4 <myproc>
801052e4:	8b 55 f0             	mov    -0x10(%ebp),%edx
801052e7:	83 c2 08             	add    $0x8,%edx
801052ea:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801052ee:	89 45 f4             	mov    %eax,-0xc(%ebp)
801052f1:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801052f5:	75 07                	jne    801052fe <argfd+0x51>
    return -1;
801052f7:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801052fc:	eb 21                	jmp    8010531f <argfd+0x72>
  if(pfd)
801052fe:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80105302:	74 08                	je     8010530c <argfd+0x5f>
    *pfd = fd;
80105304:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105307:	8b 45 0c             	mov    0xc(%ebp),%eax
8010530a:	89 10                	mov    %edx,(%eax)
  if(pf)
8010530c:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105310:	74 08                	je     8010531a <argfd+0x6d>
    *pf = f;
80105312:	8b 45 10             	mov    0x10(%ebp),%eax
80105315:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105318:	89 10                	mov    %edx,(%eax)
  return 0;
8010531a:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010531f:	c9                   	leave
80105320:	c3                   	ret

80105321 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
80105321:	55                   	push   %ebp
80105322:	89 e5                	mov    %esp,%ebp
80105324:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct proc *curproc = myproc();
80105327:	e8 c8 eb ff ff       	call   80103ef4 <myproc>
8010532c:	89 45 f0             	mov    %eax,-0x10(%ebp)

  for(fd = 0; fd < NOFILE; fd++){
8010532f:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80105336:	eb 2a                	jmp    80105362 <fdalloc+0x41>
    if(curproc->ofile[fd] == 0){
80105338:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010533b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010533e:	83 c2 08             	add    $0x8,%edx
80105341:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80105345:	85 c0                	test   %eax,%eax
80105347:	75 15                	jne    8010535e <fdalloc+0x3d>
      curproc->ofile[fd] = f;
80105349:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010534c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010534f:	8d 4a 08             	lea    0x8(%edx),%ecx
80105352:	8b 55 08             	mov    0x8(%ebp),%edx
80105355:	89 54 88 08          	mov    %edx,0x8(%eax,%ecx,4)
      return fd;
80105359:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010535c:	eb 0f                	jmp    8010536d <fdalloc+0x4c>
  for(fd = 0; fd < NOFILE; fd++){
8010535e:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80105362:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
80105366:	7e d0                	jle    80105338 <fdalloc+0x17>
    }
  }
  return -1;
80105368:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010536d:	c9                   	leave
8010536e:	c3                   	ret

8010536f <sys_dup>:

int
sys_dup(void)
{
8010536f:	55                   	push   %ebp
80105370:	89 e5                	mov    %esp,%ebp
80105372:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int fd;

  if(argfd(0, 0, &f) < 0)
80105375:	83 ec 04             	sub    $0x4,%esp
80105378:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010537b:	50                   	push   %eax
8010537c:	6a 00                	push   $0x0
8010537e:	6a 00                	push   $0x0
80105380:	e8 28 ff ff ff       	call   801052ad <argfd>
80105385:	83 c4 10             	add    $0x10,%esp
80105388:	85 c0                	test   %eax,%eax
8010538a:	79 07                	jns    80105393 <sys_dup+0x24>
    return -1;
8010538c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105391:	eb 31                	jmp    801053c4 <sys_dup+0x55>
  if((fd=fdalloc(f)) < 0)
80105393:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105396:	83 ec 0c             	sub    $0xc,%esp
80105399:	50                   	push   %eax
8010539a:	e8 82 ff ff ff       	call   80105321 <fdalloc>
8010539f:	83 c4 10             	add    $0x10,%esp
801053a2:	89 45 f4             	mov    %eax,-0xc(%ebp)
801053a5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801053a9:	79 07                	jns    801053b2 <sys_dup+0x43>
    return -1;
801053ab:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801053b0:	eb 12                	jmp    801053c4 <sys_dup+0x55>
  filedup(f);
801053b2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801053b5:	83 ec 0c             	sub    $0xc,%esp
801053b8:	50                   	push   %eax
801053b9:	e8 96 bc ff ff       	call   80101054 <filedup>
801053be:	83 c4 10             	add    $0x10,%esp
  return fd;
801053c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801053c4:	c9                   	leave
801053c5:	c3                   	ret

801053c6 <sys_read>:

int
sys_read(void)
{
801053c6:	55                   	push   %ebp
801053c7:	89 e5                	mov    %esp,%ebp
801053c9:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
801053cc:	83 ec 04             	sub    $0x4,%esp
801053cf:	8d 45 f4             	lea    -0xc(%ebp),%eax
801053d2:	50                   	push   %eax
801053d3:	6a 00                	push   $0x0
801053d5:	6a 00                	push   $0x0
801053d7:	e8 d1 fe ff ff       	call   801052ad <argfd>
801053dc:	83 c4 10             	add    $0x10,%esp
801053df:	85 c0                	test   %eax,%eax
801053e1:	78 2e                	js     80105411 <sys_read+0x4b>
801053e3:	83 ec 08             	sub    $0x8,%esp
801053e6:	8d 45 f0             	lea    -0x10(%ebp),%eax
801053e9:	50                   	push   %eax
801053ea:	6a 02                	push   $0x2
801053ec:	e8 72 fd ff ff       	call   80105163 <argint>
801053f1:	83 c4 10             	add    $0x10,%esp
801053f4:	85 c0                	test   %eax,%eax
801053f6:	78 19                	js     80105411 <sys_read+0x4b>
801053f8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801053fb:	83 ec 04             	sub    $0x4,%esp
801053fe:	50                   	push   %eax
801053ff:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105402:	50                   	push   %eax
80105403:	6a 01                	push   $0x1
80105405:	e8 86 fd ff ff       	call   80105190 <argptr>
8010540a:	83 c4 10             	add    $0x10,%esp
8010540d:	85 c0                	test   %eax,%eax
8010540f:	79 07                	jns    80105418 <sys_read+0x52>
    return -1;
80105411:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105416:	eb 17                	jmp    8010542f <sys_read+0x69>
  return fileread(f, p, n);
80105418:	8b 4d f0             	mov    -0x10(%ebp),%ecx
8010541b:	8b 55 ec             	mov    -0x14(%ebp),%edx
8010541e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105421:	83 ec 04             	sub    $0x4,%esp
80105424:	51                   	push   %ecx
80105425:	52                   	push   %edx
80105426:	50                   	push   %eax
80105427:	e8 b8 bd ff ff       	call   801011e4 <fileread>
8010542c:	83 c4 10             	add    $0x10,%esp
}
8010542f:	c9                   	leave
80105430:	c3                   	ret

80105431 <sys_write>:

int
sys_write(void)
{
80105431:	55                   	push   %ebp
80105432:	89 e5                	mov    %esp,%ebp
80105434:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105437:	83 ec 04             	sub    $0x4,%esp
8010543a:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010543d:	50                   	push   %eax
8010543e:	6a 00                	push   $0x0
80105440:	6a 00                	push   $0x0
80105442:	e8 66 fe ff ff       	call   801052ad <argfd>
80105447:	83 c4 10             	add    $0x10,%esp
8010544a:	85 c0                	test   %eax,%eax
8010544c:	78 2e                	js     8010547c <sys_write+0x4b>
8010544e:	83 ec 08             	sub    $0x8,%esp
80105451:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105454:	50                   	push   %eax
80105455:	6a 02                	push   $0x2
80105457:	e8 07 fd ff ff       	call   80105163 <argint>
8010545c:	83 c4 10             	add    $0x10,%esp
8010545f:	85 c0                	test   %eax,%eax
80105461:	78 19                	js     8010547c <sys_write+0x4b>
80105463:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105466:	83 ec 04             	sub    $0x4,%esp
80105469:	50                   	push   %eax
8010546a:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010546d:	50                   	push   %eax
8010546e:	6a 01                	push   $0x1
80105470:	e8 1b fd ff ff       	call   80105190 <argptr>
80105475:	83 c4 10             	add    $0x10,%esp
80105478:	85 c0                	test   %eax,%eax
8010547a:	79 07                	jns    80105483 <sys_write+0x52>
    return -1;
8010547c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105481:	eb 17                	jmp    8010549a <sys_write+0x69>
  return filewrite(f, p, n);
80105483:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80105486:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105489:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010548c:	83 ec 04             	sub    $0x4,%esp
8010548f:	51                   	push   %ecx
80105490:	52                   	push   %edx
80105491:	50                   	push   %eax
80105492:	e8 05 be ff ff       	call   8010129c <filewrite>
80105497:	83 c4 10             	add    $0x10,%esp
}
8010549a:	c9                   	leave
8010549b:	c3                   	ret

8010549c <sys_close>:

int
sys_close(void)
{
8010549c:	55                   	push   %ebp
8010549d:	89 e5                	mov    %esp,%ebp
8010549f:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argfd(0, &fd, &f) < 0)
801054a2:	83 ec 04             	sub    $0x4,%esp
801054a5:	8d 45 f0             	lea    -0x10(%ebp),%eax
801054a8:	50                   	push   %eax
801054a9:	8d 45 f4             	lea    -0xc(%ebp),%eax
801054ac:	50                   	push   %eax
801054ad:	6a 00                	push   $0x0
801054af:	e8 f9 fd ff ff       	call   801052ad <argfd>
801054b4:	83 c4 10             	add    $0x10,%esp
801054b7:	85 c0                	test   %eax,%eax
801054b9:	79 07                	jns    801054c2 <sys_close+0x26>
    return -1;
801054bb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801054c0:	eb 27                	jmp    801054e9 <sys_close+0x4d>
  myproc()->ofile[fd] = 0;
801054c2:	e8 2d ea ff ff       	call   80103ef4 <myproc>
801054c7:	8b 55 f4             	mov    -0xc(%ebp),%edx
801054ca:	83 c2 08             	add    $0x8,%edx
801054cd:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
801054d4:	00 
  fileclose(f);
801054d5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801054d8:	83 ec 0c             	sub    $0xc,%esp
801054db:	50                   	push   %eax
801054dc:	e8 c4 bb ff ff       	call   801010a5 <fileclose>
801054e1:	83 c4 10             	add    $0x10,%esp
  return 0;
801054e4:	b8 00 00 00 00       	mov    $0x0,%eax
}
801054e9:	c9                   	leave
801054ea:	c3                   	ret

801054eb <sys_fstat>:

int
sys_fstat(void)
{
801054eb:	55                   	push   %ebp
801054ec:	89 e5                	mov    %esp,%ebp
801054ee:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  struct stat *st;

  if(argfd(0, 0, &f) < 0 || argptr(1, (void*)&st, sizeof(*st)) < 0)
801054f1:	83 ec 04             	sub    $0x4,%esp
801054f4:	8d 45 f4             	lea    -0xc(%ebp),%eax
801054f7:	50                   	push   %eax
801054f8:	6a 00                	push   $0x0
801054fa:	6a 00                	push   $0x0
801054fc:	e8 ac fd ff ff       	call   801052ad <argfd>
80105501:	83 c4 10             	add    $0x10,%esp
80105504:	85 c0                	test   %eax,%eax
80105506:	78 17                	js     8010551f <sys_fstat+0x34>
80105508:	83 ec 04             	sub    $0x4,%esp
8010550b:	6a 14                	push   $0x14
8010550d:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105510:	50                   	push   %eax
80105511:	6a 01                	push   $0x1
80105513:	e8 78 fc ff ff       	call   80105190 <argptr>
80105518:	83 c4 10             	add    $0x10,%esp
8010551b:	85 c0                	test   %eax,%eax
8010551d:	79 07                	jns    80105526 <sys_fstat+0x3b>
    return -1;
8010551f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105524:	eb 13                	jmp    80105539 <sys_fstat+0x4e>
  return filestat(f, st);
80105526:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105529:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010552c:	83 ec 08             	sub    $0x8,%esp
8010552f:	52                   	push   %edx
80105530:	50                   	push   %eax
80105531:	e8 57 bc ff ff       	call   8010118d <filestat>
80105536:	83 c4 10             	add    $0x10,%esp
}
80105539:	c9                   	leave
8010553a:	c3                   	ret

8010553b <sys_link>:

// Create the path new as a link to the same inode as old.
int
sys_link(void)
{
8010553b:	55                   	push   %ebp
8010553c:	89 e5                	mov    %esp,%ebp
8010553e:	83 ec 28             	sub    $0x28,%esp
  char name[DIRSIZ], *new, *old;
  struct inode *dp, *ip;

  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
80105541:	83 ec 08             	sub    $0x8,%esp
80105544:	8d 45 d8             	lea    -0x28(%ebp),%eax
80105547:	50                   	push   %eax
80105548:	6a 00                	push   $0x0
8010554a:	e8 a9 fc ff ff       	call   801051f8 <argstr>
8010554f:	83 c4 10             	add    $0x10,%esp
80105552:	85 c0                	test   %eax,%eax
80105554:	78 15                	js     8010556b <sys_link+0x30>
80105556:	83 ec 08             	sub    $0x8,%esp
80105559:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010555c:	50                   	push   %eax
8010555d:	6a 01                	push   $0x1
8010555f:	e8 94 fc ff ff       	call   801051f8 <argstr>
80105564:	83 c4 10             	add    $0x10,%esp
80105567:	85 c0                	test   %eax,%eax
80105569:	79 0a                	jns    80105575 <sys_link+0x3a>
    return -1;
8010556b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105570:	e9 68 01 00 00       	jmp    801056dd <sys_link+0x1a2>

  begin_op();
80105575:	e8 88 df ff ff       	call   80103502 <begin_op>
  if((ip = namei(old)) == 0){
8010557a:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010557d:	83 ec 0c             	sub    $0xc,%esp
80105580:	50                   	push   %eax
80105581:	e8 9f cf ff ff       	call   80102525 <namei>
80105586:	83 c4 10             	add    $0x10,%esp
80105589:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010558c:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105590:	75 0f                	jne    801055a1 <sys_link+0x66>
    end_op();
80105592:	e8 f7 df ff ff       	call   8010358e <end_op>
    return -1;
80105597:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010559c:	e9 3c 01 00 00       	jmp    801056dd <sys_link+0x1a2>
  }

  ilock(ip);
801055a1:	83 ec 0c             	sub    $0xc,%esp
801055a4:	ff 75 f4             	push   -0xc(%ebp)
801055a7:	e8 46 c4 ff ff       	call   801019f2 <ilock>
801055ac:	83 c4 10             	add    $0x10,%esp
  if(ip->type == T_DIR){
801055af:	8b 45 f4             	mov    -0xc(%ebp),%eax
801055b2:	0f b7 40 50          	movzwl 0x50(%eax),%eax
801055b6:	66 83 f8 01          	cmp    $0x1,%ax
801055ba:	75 1d                	jne    801055d9 <sys_link+0x9e>
    iunlockput(ip);
801055bc:	83 ec 0c             	sub    $0xc,%esp
801055bf:	ff 75 f4             	push   -0xc(%ebp)
801055c2:	e8 5c c6 ff ff       	call   80101c23 <iunlockput>
801055c7:	83 c4 10             	add    $0x10,%esp
    end_op();
801055ca:	e8 bf df ff ff       	call   8010358e <end_op>
    return -1;
801055cf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801055d4:	e9 04 01 00 00       	jmp    801056dd <sys_link+0x1a2>
  }

  ip->nlink++;
801055d9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801055dc:	0f b7 40 56          	movzwl 0x56(%eax),%eax
801055e0:	83 c0 01             	add    $0x1,%eax
801055e3:	89 c2                	mov    %eax,%edx
801055e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801055e8:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
801055ec:	83 ec 0c             	sub    $0xc,%esp
801055ef:	ff 75 f4             	push   -0xc(%ebp)
801055f2:	e8 1e c2 ff ff       	call   80101815 <iupdate>
801055f7:	83 c4 10             	add    $0x10,%esp
  iunlock(ip);
801055fa:	83 ec 0c             	sub    $0xc,%esp
801055fd:	ff 75 f4             	push   -0xc(%ebp)
80105600:	e8 00 c5 ff ff       	call   80101b05 <iunlock>
80105605:	83 c4 10             	add    $0x10,%esp

  if((dp = nameiparent(new, name)) == 0)
80105608:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010560b:	83 ec 08             	sub    $0x8,%esp
8010560e:	8d 55 e2             	lea    -0x1e(%ebp),%edx
80105611:	52                   	push   %edx
80105612:	50                   	push   %eax
80105613:	e8 29 cf ff ff       	call   80102541 <nameiparent>
80105618:	83 c4 10             	add    $0x10,%esp
8010561b:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010561e:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105622:	74 71                	je     80105695 <sys_link+0x15a>
    goto bad;
  ilock(dp);
80105624:	83 ec 0c             	sub    $0xc,%esp
80105627:	ff 75 f0             	push   -0x10(%ebp)
8010562a:	e8 c3 c3 ff ff       	call   801019f2 <ilock>
8010562f:	83 c4 10             	add    $0x10,%esp
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
80105632:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105635:	8b 10                	mov    (%eax),%edx
80105637:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010563a:	8b 00                	mov    (%eax),%eax
8010563c:	39 c2                	cmp    %eax,%edx
8010563e:	75 1d                	jne    8010565d <sys_link+0x122>
80105640:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105643:	8b 40 04             	mov    0x4(%eax),%eax
80105646:	83 ec 04             	sub    $0x4,%esp
80105649:	50                   	push   %eax
8010564a:	8d 45 e2             	lea    -0x1e(%ebp),%eax
8010564d:	50                   	push   %eax
8010564e:	ff 75 f0             	push   -0x10(%ebp)
80105651:	e8 38 cc ff ff       	call   8010228e <dirlink>
80105656:	83 c4 10             	add    $0x10,%esp
80105659:	85 c0                	test   %eax,%eax
8010565b:	79 10                	jns    8010566d <sys_link+0x132>
    iunlockput(dp);
8010565d:	83 ec 0c             	sub    $0xc,%esp
80105660:	ff 75 f0             	push   -0x10(%ebp)
80105663:	e8 bb c5 ff ff       	call   80101c23 <iunlockput>
80105668:	83 c4 10             	add    $0x10,%esp
    goto bad;
8010566b:	eb 29                	jmp    80105696 <sys_link+0x15b>
  }
  iunlockput(dp);
8010566d:	83 ec 0c             	sub    $0xc,%esp
80105670:	ff 75 f0             	push   -0x10(%ebp)
80105673:	e8 ab c5 ff ff       	call   80101c23 <iunlockput>
80105678:	83 c4 10             	add    $0x10,%esp
  iput(ip);
8010567b:	83 ec 0c             	sub    $0xc,%esp
8010567e:	ff 75 f4             	push   -0xc(%ebp)
80105681:	e8 cd c4 ff ff       	call   80101b53 <iput>
80105686:	83 c4 10             	add    $0x10,%esp

  end_op();
80105689:	e8 00 df ff ff       	call   8010358e <end_op>

  return 0;
8010568e:	b8 00 00 00 00       	mov    $0x0,%eax
80105693:	eb 48                	jmp    801056dd <sys_link+0x1a2>
    goto bad;
80105695:	90                   	nop

bad:
  ilock(ip);
80105696:	83 ec 0c             	sub    $0xc,%esp
80105699:	ff 75 f4             	push   -0xc(%ebp)
8010569c:	e8 51 c3 ff ff       	call   801019f2 <ilock>
801056a1:	83 c4 10             	add    $0x10,%esp
  ip->nlink--;
801056a4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801056a7:	0f b7 40 56          	movzwl 0x56(%eax),%eax
801056ab:	83 e8 01             	sub    $0x1,%eax
801056ae:	89 c2                	mov    %eax,%edx
801056b0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801056b3:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
801056b7:	83 ec 0c             	sub    $0xc,%esp
801056ba:	ff 75 f4             	push   -0xc(%ebp)
801056bd:	e8 53 c1 ff ff       	call   80101815 <iupdate>
801056c2:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
801056c5:	83 ec 0c             	sub    $0xc,%esp
801056c8:	ff 75 f4             	push   -0xc(%ebp)
801056cb:	e8 53 c5 ff ff       	call   80101c23 <iunlockput>
801056d0:	83 c4 10             	add    $0x10,%esp
  end_op();
801056d3:	e8 b6 de ff ff       	call   8010358e <end_op>
  return -1;
801056d8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801056dd:	c9                   	leave
801056de:	c3                   	ret

801056df <isdirempty>:

// Is the directory dp empty except for "." and ".." ?
static int
isdirempty(struct inode *dp)
{
801056df:	55                   	push   %ebp
801056e0:	89 e5                	mov    %esp,%ebp
801056e2:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;

  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
801056e5:	c7 45 f4 20 00 00 00 	movl   $0x20,-0xc(%ebp)
801056ec:	eb 40                	jmp    8010572e <isdirempty+0x4f>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
801056ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801056f1:	6a 10                	push   $0x10
801056f3:	50                   	push   %eax
801056f4:	8d 45 e4             	lea    -0x1c(%ebp),%eax
801056f7:	50                   	push   %eax
801056f8:	ff 75 08             	push   0x8(%ebp)
801056fb:	e8 de c7 ff ff       	call   80101ede <readi>
80105700:	83 c4 10             	add    $0x10,%esp
80105703:	83 f8 10             	cmp    $0x10,%eax
80105706:	74 0d                	je     80105715 <isdirempty+0x36>
      panic("isdirempty: readi");
80105708:	83 ec 0c             	sub    $0xc,%esp
8010570b:	68 fc a7 10 80       	push   $0x8010a7fc
80105710:	e8 94 ae ff ff       	call   801005a9 <panic>
    if(de.inum != 0)
80105715:	0f b7 45 e4          	movzwl -0x1c(%ebp),%eax
80105719:	66 85 c0             	test   %ax,%ax
8010571c:	74 07                	je     80105725 <isdirempty+0x46>
      return 0;
8010571e:	b8 00 00 00 00       	mov    $0x0,%eax
80105723:	eb 1b                	jmp    80105740 <isdirempty+0x61>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80105725:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105728:	83 c0 10             	add    $0x10,%eax
8010572b:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010572e:	8b 45 08             	mov    0x8(%ebp),%eax
80105731:	8b 40 58             	mov    0x58(%eax),%eax
80105734:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105737:	39 c2                	cmp    %eax,%edx
80105739:	72 b3                	jb     801056ee <isdirempty+0xf>
  }
  return 1;
8010573b:	b8 01 00 00 00       	mov    $0x1,%eax
}
80105740:	c9                   	leave
80105741:	c3                   	ret

80105742 <sys_unlink>:

//PAGEBREAK!
int
sys_unlink(void)
{
80105742:	55                   	push   %ebp
80105743:	89 e5                	mov    %esp,%ebp
80105745:	83 ec 38             	sub    $0x38,%esp
  struct inode *ip, *dp;
  struct dirent de;
  char name[DIRSIZ], *path;
  uint off;

  if(argstr(0, &path) < 0)
80105748:	83 ec 08             	sub    $0x8,%esp
8010574b:	8d 45 cc             	lea    -0x34(%ebp),%eax
8010574e:	50                   	push   %eax
8010574f:	6a 00                	push   $0x0
80105751:	e8 a2 fa ff ff       	call   801051f8 <argstr>
80105756:	83 c4 10             	add    $0x10,%esp
80105759:	85 c0                	test   %eax,%eax
8010575b:	79 0a                	jns    80105767 <sys_unlink+0x25>
    return -1;
8010575d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105762:	e9 bf 01 00 00       	jmp    80105926 <sys_unlink+0x1e4>

  begin_op();
80105767:	e8 96 dd ff ff       	call   80103502 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
8010576c:	8b 45 cc             	mov    -0x34(%ebp),%eax
8010576f:	83 ec 08             	sub    $0x8,%esp
80105772:	8d 55 d2             	lea    -0x2e(%ebp),%edx
80105775:	52                   	push   %edx
80105776:	50                   	push   %eax
80105777:	e8 c5 cd ff ff       	call   80102541 <nameiparent>
8010577c:	83 c4 10             	add    $0x10,%esp
8010577f:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105782:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105786:	75 0f                	jne    80105797 <sys_unlink+0x55>
    end_op();
80105788:	e8 01 de ff ff       	call   8010358e <end_op>
    return -1;
8010578d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105792:	e9 8f 01 00 00       	jmp    80105926 <sys_unlink+0x1e4>
  }

  ilock(dp);
80105797:	83 ec 0c             	sub    $0xc,%esp
8010579a:	ff 75 f4             	push   -0xc(%ebp)
8010579d:	e8 50 c2 ff ff       	call   801019f2 <ilock>
801057a2:	83 c4 10             	add    $0x10,%esp

  // Cannot unlink "." or "..".
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
801057a5:	83 ec 08             	sub    $0x8,%esp
801057a8:	68 0e a8 10 80       	push   $0x8010a80e
801057ad:	8d 45 d2             	lea    -0x2e(%ebp),%eax
801057b0:	50                   	push   %eax
801057b1:	e8 03 ca ff ff       	call   801021b9 <namecmp>
801057b6:	83 c4 10             	add    $0x10,%esp
801057b9:	85 c0                	test   %eax,%eax
801057bb:	0f 84 49 01 00 00    	je     8010590a <sys_unlink+0x1c8>
801057c1:	83 ec 08             	sub    $0x8,%esp
801057c4:	68 10 a8 10 80       	push   $0x8010a810
801057c9:	8d 45 d2             	lea    -0x2e(%ebp),%eax
801057cc:	50                   	push   %eax
801057cd:	e8 e7 c9 ff ff       	call   801021b9 <namecmp>
801057d2:	83 c4 10             	add    $0x10,%esp
801057d5:	85 c0                	test   %eax,%eax
801057d7:	0f 84 2d 01 00 00    	je     8010590a <sys_unlink+0x1c8>
    goto bad;

  if((ip = dirlookup(dp, name, &off)) == 0)
801057dd:	83 ec 04             	sub    $0x4,%esp
801057e0:	8d 45 c8             	lea    -0x38(%ebp),%eax
801057e3:	50                   	push   %eax
801057e4:	8d 45 d2             	lea    -0x2e(%ebp),%eax
801057e7:	50                   	push   %eax
801057e8:	ff 75 f4             	push   -0xc(%ebp)
801057eb:	e8 e4 c9 ff ff       	call   801021d4 <dirlookup>
801057f0:	83 c4 10             	add    $0x10,%esp
801057f3:	89 45 f0             	mov    %eax,-0x10(%ebp)
801057f6:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801057fa:	0f 84 0d 01 00 00    	je     8010590d <sys_unlink+0x1cb>
    goto bad;
  ilock(ip);
80105800:	83 ec 0c             	sub    $0xc,%esp
80105803:	ff 75 f0             	push   -0x10(%ebp)
80105806:	e8 e7 c1 ff ff       	call   801019f2 <ilock>
8010580b:	83 c4 10             	add    $0x10,%esp

  if(ip->nlink < 1)
8010580e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105811:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105815:	66 85 c0             	test   %ax,%ax
80105818:	7f 0d                	jg     80105827 <sys_unlink+0xe5>
    panic("unlink: nlink < 1");
8010581a:	83 ec 0c             	sub    $0xc,%esp
8010581d:	68 13 a8 10 80       	push   $0x8010a813
80105822:	e8 82 ad ff ff       	call   801005a9 <panic>
  if(ip->type == T_DIR && !isdirempty(ip)){
80105827:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010582a:	0f b7 40 50          	movzwl 0x50(%eax),%eax
8010582e:	66 83 f8 01          	cmp    $0x1,%ax
80105832:	75 25                	jne    80105859 <sys_unlink+0x117>
80105834:	83 ec 0c             	sub    $0xc,%esp
80105837:	ff 75 f0             	push   -0x10(%ebp)
8010583a:	e8 a0 fe ff ff       	call   801056df <isdirempty>
8010583f:	83 c4 10             	add    $0x10,%esp
80105842:	85 c0                	test   %eax,%eax
80105844:	75 13                	jne    80105859 <sys_unlink+0x117>
    iunlockput(ip);
80105846:	83 ec 0c             	sub    $0xc,%esp
80105849:	ff 75 f0             	push   -0x10(%ebp)
8010584c:	e8 d2 c3 ff ff       	call   80101c23 <iunlockput>
80105851:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105854:	e9 b5 00 00 00       	jmp    8010590e <sys_unlink+0x1cc>
  }

  memset(&de, 0, sizeof(de));
80105859:	83 ec 04             	sub    $0x4,%esp
8010585c:	6a 10                	push   $0x10
8010585e:	6a 00                	push   $0x0
80105860:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105863:	50                   	push   %eax
80105864:	e8 cf f5 ff ff       	call   80104e38 <memset>
80105869:	83 c4 10             	add    $0x10,%esp
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
8010586c:	8b 45 c8             	mov    -0x38(%ebp),%eax
8010586f:	6a 10                	push   $0x10
80105871:	50                   	push   %eax
80105872:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105875:	50                   	push   %eax
80105876:	ff 75 f4             	push   -0xc(%ebp)
80105879:	e8 b5 c7 ff ff       	call   80102033 <writei>
8010587e:	83 c4 10             	add    $0x10,%esp
80105881:	83 f8 10             	cmp    $0x10,%eax
80105884:	74 0d                	je     80105893 <sys_unlink+0x151>
    panic("unlink: writei");
80105886:	83 ec 0c             	sub    $0xc,%esp
80105889:	68 25 a8 10 80       	push   $0x8010a825
8010588e:	e8 16 ad ff ff       	call   801005a9 <panic>
  if(ip->type == T_DIR){
80105893:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105896:	0f b7 40 50          	movzwl 0x50(%eax),%eax
8010589a:	66 83 f8 01          	cmp    $0x1,%ax
8010589e:	75 21                	jne    801058c1 <sys_unlink+0x17f>
    dp->nlink--;
801058a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058a3:	0f b7 40 56          	movzwl 0x56(%eax),%eax
801058a7:	83 e8 01             	sub    $0x1,%eax
801058aa:	89 c2                	mov    %eax,%edx
801058ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058af:	66 89 50 56          	mov    %dx,0x56(%eax)
    iupdate(dp);
801058b3:	83 ec 0c             	sub    $0xc,%esp
801058b6:	ff 75 f4             	push   -0xc(%ebp)
801058b9:	e8 57 bf ff ff       	call   80101815 <iupdate>
801058be:	83 c4 10             	add    $0x10,%esp
  }
  iunlockput(dp);
801058c1:	83 ec 0c             	sub    $0xc,%esp
801058c4:	ff 75 f4             	push   -0xc(%ebp)
801058c7:	e8 57 c3 ff ff       	call   80101c23 <iunlockput>
801058cc:	83 c4 10             	add    $0x10,%esp

  ip->nlink--;
801058cf:	8b 45 f0             	mov    -0x10(%ebp),%eax
801058d2:	0f b7 40 56          	movzwl 0x56(%eax),%eax
801058d6:	83 e8 01             	sub    $0x1,%eax
801058d9:	89 c2                	mov    %eax,%edx
801058db:	8b 45 f0             	mov    -0x10(%ebp),%eax
801058de:	66 89 50 56          	mov    %dx,0x56(%eax)
  iupdate(ip);
801058e2:	83 ec 0c             	sub    $0xc,%esp
801058e5:	ff 75 f0             	push   -0x10(%ebp)
801058e8:	e8 28 bf ff ff       	call   80101815 <iupdate>
801058ed:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
801058f0:	83 ec 0c             	sub    $0xc,%esp
801058f3:	ff 75 f0             	push   -0x10(%ebp)
801058f6:	e8 28 c3 ff ff       	call   80101c23 <iunlockput>
801058fb:	83 c4 10             	add    $0x10,%esp

  end_op();
801058fe:	e8 8b dc ff ff       	call   8010358e <end_op>

  return 0;
80105903:	b8 00 00 00 00       	mov    $0x0,%eax
80105908:	eb 1c                	jmp    80105926 <sys_unlink+0x1e4>
    goto bad;
8010590a:	90                   	nop
8010590b:	eb 01                	jmp    8010590e <sys_unlink+0x1cc>
    goto bad;
8010590d:	90                   	nop

bad:
  iunlockput(dp);
8010590e:	83 ec 0c             	sub    $0xc,%esp
80105911:	ff 75 f4             	push   -0xc(%ebp)
80105914:	e8 0a c3 ff ff       	call   80101c23 <iunlockput>
80105919:	83 c4 10             	add    $0x10,%esp
  end_op();
8010591c:	e8 6d dc ff ff       	call   8010358e <end_op>
  return -1;
80105921:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105926:	c9                   	leave
80105927:	c3                   	ret

80105928 <create>:

static struct inode*
create(char *path, short type, short major, short minor)
{
80105928:	55                   	push   %ebp
80105929:	89 e5                	mov    %esp,%ebp
8010592b:	83 ec 38             	sub    $0x38,%esp
8010592e:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80105931:	8b 55 10             	mov    0x10(%ebp),%edx
80105934:	8b 45 14             	mov    0x14(%ebp),%eax
80105937:	66 89 4d d4          	mov    %cx,-0x2c(%ebp)
8010593b:	66 89 55 d0          	mov    %dx,-0x30(%ebp)
8010593f:	66 89 45 cc          	mov    %ax,-0x34(%ebp)
  uint off;
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
80105943:	83 ec 08             	sub    $0x8,%esp
80105946:	8d 45 de             	lea    -0x22(%ebp),%eax
80105949:	50                   	push   %eax
8010594a:	ff 75 08             	push   0x8(%ebp)
8010594d:	e8 ef cb ff ff       	call   80102541 <nameiparent>
80105952:	83 c4 10             	add    $0x10,%esp
80105955:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105958:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010595c:	75 0a                	jne    80105968 <create+0x40>
    return 0;
8010595e:	b8 00 00 00 00       	mov    $0x0,%eax
80105963:	e9 90 01 00 00       	jmp    80105af8 <create+0x1d0>
  ilock(dp);
80105968:	83 ec 0c             	sub    $0xc,%esp
8010596b:	ff 75 f4             	push   -0xc(%ebp)
8010596e:	e8 7f c0 ff ff       	call   801019f2 <ilock>
80105973:	83 c4 10             	add    $0x10,%esp

  if((ip = dirlookup(dp, name, &off)) != 0){
80105976:	83 ec 04             	sub    $0x4,%esp
80105979:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010597c:	50                   	push   %eax
8010597d:	8d 45 de             	lea    -0x22(%ebp),%eax
80105980:	50                   	push   %eax
80105981:	ff 75 f4             	push   -0xc(%ebp)
80105984:	e8 4b c8 ff ff       	call   801021d4 <dirlookup>
80105989:	83 c4 10             	add    $0x10,%esp
8010598c:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010598f:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105993:	74 50                	je     801059e5 <create+0xbd>
    iunlockput(dp);
80105995:	83 ec 0c             	sub    $0xc,%esp
80105998:	ff 75 f4             	push   -0xc(%ebp)
8010599b:	e8 83 c2 ff ff       	call   80101c23 <iunlockput>
801059a0:	83 c4 10             	add    $0x10,%esp
    ilock(ip);
801059a3:	83 ec 0c             	sub    $0xc,%esp
801059a6:	ff 75 f0             	push   -0x10(%ebp)
801059a9:	e8 44 c0 ff ff       	call   801019f2 <ilock>
801059ae:	83 c4 10             	add    $0x10,%esp
    if(type == T_FILE && ip->type == T_FILE)
801059b1:	66 83 7d d4 02       	cmpw   $0x2,-0x2c(%ebp)
801059b6:	75 15                	jne    801059cd <create+0xa5>
801059b8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801059bb:	0f b7 40 50          	movzwl 0x50(%eax),%eax
801059bf:	66 83 f8 02          	cmp    $0x2,%ax
801059c3:	75 08                	jne    801059cd <create+0xa5>
      return ip;
801059c5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801059c8:	e9 2b 01 00 00       	jmp    80105af8 <create+0x1d0>
    iunlockput(ip);
801059cd:	83 ec 0c             	sub    $0xc,%esp
801059d0:	ff 75 f0             	push   -0x10(%ebp)
801059d3:	e8 4b c2 ff ff       	call   80101c23 <iunlockput>
801059d8:	83 c4 10             	add    $0x10,%esp
    return 0;
801059db:	b8 00 00 00 00       	mov    $0x0,%eax
801059e0:	e9 13 01 00 00       	jmp    80105af8 <create+0x1d0>
  }

  if((ip = ialloc(dp->dev, type)) == 0)
801059e5:	0f bf 55 d4          	movswl -0x2c(%ebp),%edx
801059e9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801059ec:	8b 00                	mov    (%eax),%eax
801059ee:	83 ec 08             	sub    $0x8,%esp
801059f1:	52                   	push   %edx
801059f2:	50                   	push   %eax
801059f3:	e8 47 bd ff ff       	call   8010173f <ialloc>
801059f8:	83 c4 10             	add    $0x10,%esp
801059fb:	89 45 f0             	mov    %eax,-0x10(%ebp)
801059fe:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105a02:	75 0d                	jne    80105a11 <create+0xe9>
    panic("create: ialloc");
80105a04:	83 ec 0c             	sub    $0xc,%esp
80105a07:	68 34 a8 10 80       	push   $0x8010a834
80105a0c:	e8 98 ab ff ff       	call   801005a9 <panic>

  ilock(ip);
80105a11:	83 ec 0c             	sub    $0xc,%esp
80105a14:	ff 75 f0             	push   -0x10(%ebp)
80105a17:	e8 d6 bf ff ff       	call   801019f2 <ilock>
80105a1c:	83 c4 10             	add    $0x10,%esp
  ip->major = major;
80105a1f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a22:	0f b7 55 d0          	movzwl -0x30(%ebp),%edx
80105a26:	66 89 50 52          	mov    %dx,0x52(%eax)
  ip->minor = minor;
80105a2a:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a2d:	0f b7 55 cc          	movzwl -0x34(%ebp),%edx
80105a31:	66 89 50 54          	mov    %dx,0x54(%eax)
  ip->nlink = 1;
80105a35:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a38:	66 c7 40 56 01 00    	movw   $0x1,0x56(%eax)
  iupdate(ip);
80105a3e:	83 ec 0c             	sub    $0xc,%esp
80105a41:	ff 75 f0             	push   -0x10(%ebp)
80105a44:	e8 cc bd ff ff       	call   80101815 <iupdate>
80105a49:	83 c4 10             	add    $0x10,%esp

  if(type == T_DIR){  // Create . and .. entries.
80105a4c:	66 83 7d d4 01       	cmpw   $0x1,-0x2c(%ebp)
80105a51:	75 6a                	jne    80105abd <create+0x195>
    dp->nlink++;  // for ".."
80105a53:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105a56:	0f b7 40 56          	movzwl 0x56(%eax),%eax
80105a5a:	83 c0 01             	add    $0x1,%eax
80105a5d:	89 c2                	mov    %eax,%edx
80105a5f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105a62:	66 89 50 56          	mov    %dx,0x56(%eax)
    iupdate(dp);
80105a66:	83 ec 0c             	sub    $0xc,%esp
80105a69:	ff 75 f4             	push   -0xc(%ebp)
80105a6c:	e8 a4 bd ff ff       	call   80101815 <iupdate>
80105a71:	83 c4 10             	add    $0x10,%esp
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
80105a74:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a77:	8b 40 04             	mov    0x4(%eax),%eax
80105a7a:	83 ec 04             	sub    $0x4,%esp
80105a7d:	50                   	push   %eax
80105a7e:	68 0e a8 10 80       	push   $0x8010a80e
80105a83:	ff 75 f0             	push   -0x10(%ebp)
80105a86:	e8 03 c8 ff ff       	call   8010228e <dirlink>
80105a8b:	83 c4 10             	add    $0x10,%esp
80105a8e:	85 c0                	test   %eax,%eax
80105a90:	78 1e                	js     80105ab0 <create+0x188>
80105a92:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105a95:	8b 40 04             	mov    0x4(%eax),%eax
80105a98:	83 ec 04             	sub    $0x4,%esp
80105a9b:	50                   	push   %eax
80105a9c:	68 10 a8 10 80       	push   $0x8010a810
80105aa1:	ff 75 f0             	push   -0x10(%ebp)
80105aa4:	e8 e5 c7 ff ff       	call   8010228e <dirlink>
80105aa9:	83 c4 10             	add    $0x10,%esp
80105aac:	85 c0                	test   %eax,%eax
80105aae:	79 0d                	jns    80105abd <create+0x195>
      panic("create dots");
80105ab0:	83 ec 0c             	sub    $0xc,%esp
80105ab3:	68 43 a8 10 80       	push   $0x8010a843
80105ab8:	e8 ec aa ff ff       	call   801005a9 <panic>
  }

  if(dirlink(dp, name, ip->inum) < 0)
80105abd:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ac0:	8b 40 04             	mov    0x4(%eax),%eax
80105ac3:	83 ec 04             	sub    $0x4,%esp
80105ac6:	50                   	push   %eax
80105ac7:	8d 45 de             	lea    -0x22(%ebp),%eax
80105aca:	50                   	push   %eax
80105acb:	ff 75 f4             	push   -0xc(%ebp)
80105ace:	e8 bb c7 ff ff       	call   8010228e <dirlink>
80105ad3:	83 c4 10             	add    $0x10,%esp
80105ad6:	85 c0                	test   %eax,%eax
80105ad8:	79 0d                	jns    80105ae7 <create+0x1bf>
    panic("create: dirlink");
80105ada:	83 ec 0c             	sub    $0xc,%esp
80105add:	68 4f a8 10 80       	push   $0x8010a84f
80105ae2:	e8 c2 aa ff ff       	call   801005a9 <panic>

  iunlockput(dp);
80105ae7:	83 ec 0c             	sub    $0xc,%esp
80105aea:	ff 75 f4             	push   -0xc(%ebp)
80105aed:	e8 31 c1 ff ff       	call   80101c23 <iunlockput>
80105af2:	83 c4 10             	add    $0x10,%esp

  return ip;
80105af5:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80105af8:	c9                   	leave
80105af9:	c3                   	ret

80105afa <sys_open>:

int
sys_open(void)
{
80105afa:	55                   	push   %ebp
80105afb:	89 e5                	mov    %esp,%ebp
80105afd:	83 ec 28             	sub    $0x28,%esp
  char *path;
  int fd, omode;
  struct file *f;
  struct inode *ip;

  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
80105b00:	83 ec 08             	sub    $0x8,%esp
80105b03:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105b06:	50                   	push   %eax
80105b07:	6a 00                	push   $0x0
80105b09:	e8 ea f6 ff ff       	call   801051f8 <argstr>
80105b0e:	83 c4 10             	add    $0x10,%esp
80105b11:	85 c0                	test   %eax,%eax
80105b13:	78 15                	js     80105b2a <sys_open+0x30>
80105b15:	83 ec 08             	sub    $0x8,%esp
80105b18:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105b1b:	50                   	push   %eax
80105b1c:	6a 01                	push   $0x1
80105b1e:	e8 40 f6 ff ff       	call   80105163 <argint>
80105b23:	83 c4 10             	add    $0x10,%esp
80105b26:	85 c0                	test   %eax,%eax
80105b28:	79 0a                	jns    80105b34 <sys_open+0x3a>
    return -1;
80105b2a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105b2f:	e9 61 01 00 00       	jmp    80105c95 <sys_open+0x19b>

  begin_op();
80105b34:	e8 c9 d9 ff ff       	call   80103502 <begin_op>

  if(omode & O_CREATE){
80105b39:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105b3c:	25 00 02 00 00       	and    $0x200,%eax
80105b41:	85 c0                	test   %eax,%eax
80105b43:	74 2a                	je     80105b6f <sys_open+0x75>
    ip = create(path, T_FILE, 0, 0);
80105b45:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105b48:	6a 00                	push   $0x0
80105b4a:	6a 00                	push   $0x0
80105b4c:	6a 02                	push   $0x2
80105b4e:	50                   	push   %eax
80105b4f:	e8 d4 fd ff ff       	call   80105928 <create>
80105b54:	83 c4 10             	add    $0x10,%esp
80105b57:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(ip == 0){
80105b5a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105b5e:	75 75                	jne    80105bd5 <sys_open+0xdb>
      end_op();
80105b60:	e8 29 da ff ff       	call   8010358e <end_op>
      return -1;
80105b65:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105b6a:	e9 26 01 00 00       	jmp    80105c95 <sys_open+0x19b>
    }
  } else {
    if((ip = namei(path)) == 0){
80105b6f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105b72:	83 ec 0c             	sub    $0xc,%esp
80105b75:	50                   	push   %eax
80105b76:	e8 aa c9 ff ff       	call   80102525 <namei>
80105b7b:	83 c4 10             	add    $0x10,%esp
80105b7e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105b81:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105b85:	75 0f                	jne    80105b96 <sys_open+0x9c>
      end_op();
80105b87:	e8 02 da ff ff       	call   8010358e <end_op>
      return -1;
80105b8c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105b91:	e9 ff 00 00 00       	jmp    80105c95 <sys_open+0x19b>
    }
    ilock(ip);
80105b96:	83 ec 0c             	sub    $0xc,%esp
80105b99:	ff 75 f4             	push   -0xc(%ebp)
80105b9c:	e8 51 be ff ff       	call   801019f2 <ilock>
80105ba1:	83 c4 10             	add    $0x10,%esp
    if(ip->type == T_DIR && omode != O_RDONLY){
80105ba4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105ba7:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105bab:	66 83 f8 01          	cmp    $0x1,%ax
80105baf:	75 24                	jne    80105bd5 <sys_open+0xdb>
80105bb1:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105bb4:	85 c0                	test   %eax,%eax
80105bb6:	74 1d                	je     80105bd5 <sys_open+0xdb>
      iunlockput(ip);
80105bb8:	83 ec 0c             	sub    $0xc,%esp
80105bbb:	ff 75 f4             	push   -0xc(%ebp)
80105bbe:	e8 60 c0 ff ff       	call   80101c23 <iunlockput>
80105bc3:	83 c4 10             	add    $0x10,%esp
      end_op();
80105bc6:	e8 c3 d9 ff ff       	call   8010358e <end_op>
      return -1;
80105bcb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105bd0:	e9 c0 00 00 00       	jmp    80105c95 <sys_open+0x19b>
    }
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
80105bd5:	e8 0d b4 ff ff       	call   80100fe7 <filealloc>
80105bda:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105bdd:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105be1:	74 17                	je     80105bfa <sys_open+0x100>
80105be3:	83 ec 0c             	sub    $0xc,%esp
80105be6:	ff 75 f0             	push   -0x10(%ebp)
80105be9:	e8 33 f7 ff ff       	call   80105321 <fdalloc>
80105bee:	83 c4 10             	add    $0x10,%esp
80105bf1:	89 45 ec             	mov    %eax,-0x14(%ebp)
80105bf4:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80105bf8:	79 2e                	jns    80105c28 <sys_open+0x12e>
    if(f)
80105bfa:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105bfe:	74 0e                	je     80105c0e <sys_open+0x114>
      fileclose(f);
80105c00:	83 ec 0c             	sub    $0xc,%esp
80105c03:	ff 75 f0             	push   -0x10(%ebp)
80105c06:	e8 9a b4 ff ff       	call   801010a5 <fileclose>
80105c0b:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
80105c0e:	83 ec 0c             	sub    $0xc,%esp
80105c11:	ff 75 f4             	push   -0xc(%ebp)
80105c14:	e8 0a c0 ff ff       	call   80101c23 <iunlockput>
80105c19:	83 c4 10             	add    $0x10,%esp
    end_op();
80105c1c:	e8 6d d9 ff ff       	call   8010358e <end_op>
    return -1;
80105c21:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105c26:	eb 6d                	jmp    80105c95 <sys_open+0x19b>
  }
  iunlock(ip);
80105c28:	83 ec 0c             	sub    $0xc,%esp
80105c2b:	ff 75 f4             	push   -0xc(%ebp)
80105c2e:	e8 d2 be ff ff       	call   80101b05 <iunlock>
80105c33:	83 c4 10             	add    $0x10,%esp
  end_op();
80105c36:	e8 53 d9 ff ff       	call   8010358e <end_op>

  f->type = FD_INODE;
80105c3b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c3e:	c7 00 02 00 00 00    	movl   $0x2,(%eax)
  f->ip = ip;
80105c44:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c47:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105c4a:	89 50 10             	mov    %edx,0x10(%eax)
  f->off = 0;
80105c4d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c50:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  f->readable = !(omode & O_WRONLY);
80105c57:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105c5a:	83 e0 01             	and    $0x1,%eax
80105c5d:	85 c0                	test   %eax,%eax
80105c5f:	0f 94 c0             	sete   %al
80105c62:	89 c2                	mov    %eax,%edx
80105c64:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c67:	88 50 08             	mov    %dl,0x8(%eax)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
80105c6a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105c6d:	83 e0 01             	and    $0x1,%eax
80105c70:	85 c0                	test   %eax,%eax
80105c72:	75 0a                	jne    80105c7e <sys_open+0x184>
80105c74:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105c77:	83 e0 02             	and    $0x2,%eax
80105c7a:	85 c0                	test   %eax,%eax
80105c7c:	74 07                	je     80105c85 <sys_open+0x18b>
80105c7e:	b8 01 00 00 00       	mov    $0x1,%eax
80105c83:	eb 05                	jmp    80105c8a <sys_open+0x190>
80105c85:	b8 00 00 00 00       	mov    $0x0,%eax
80105c8a:	89 c2                	mov    %eax,%edx
80105c8c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105c8f:	88 50 09             	mov    %dl,0x9(%eax)
  return fd;
80105c92:	8b 45 ec             	mov    -0x14(%ebp),%eax
}
80105c95:	c9                   	leave
80105c96:	c3                   	ret

80105c97 <sys_mkdir>:

int
sys_mkdir(void)
{
80105c97:	55                   	push   %ebp
80105c98:	89 e5                	mov    %esp,%ebp
80105c9a:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
80105c9d:	e8 60 d8 ff ff       	call   80103502 <begin_op>
  if(argstr(0, &path) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
80105ca2:	83 ec 08             	sub    $0x8,%esp
80105ca5:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105ca8:	50                   	push   %eax
80105ca9:	6a 00                	push   $0x0
80105cab:	e8 48 f5 ff ff       	call   801051f8 <argstr>
80105cb0:	83 c4 10             	add    $0x10,%esp
80105cb3:	85 c0                	test   %eax,%eax
80105cb5:	78 1b                	js     80105cd2 <sys_mkdir+0x3b>
80105cb7:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105cba:	6a 00                	push   $0x0
80105cbc:	6a 00                	push   $0x0
80105cbe:	6a 01                	push   $0x1
80105cc0:	50                   	push   %eax
80105cc1:	e8 62 fc ff ff       	call   80105928 <create>
80105cc6:	83 c4 10             	add    $0x10,%esp
80105cc9:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105ccc:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105cd0:	75 0c                	jne    80105cde <sys_mkdir+0x47>
    end_op();
80105cd2:	e8 b7 d8 ff ff       	call   8010358e <end_op>
    return -1;
80105cd7:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105cdc:	eb 18                	jmp    80105cf6 <sys_mkdir+0x5f>
  }
  iunlockput(ip);
80105cde:	83 ec 0c             	sub    $0xc,%esp
80105ce1:	ff 75 f4             	push   -0xc(%ebp)
80105ce4:	e8 3a bf ff ff       	call   80101c23 <iunlockput>
80105ce9:	83 c4 10             	add    $0x10,%esp
  end_op();
80105cec:	e8 9d d8 ff ff       	call   8010358e <end_op>
  return 0;
80105cf1:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105cf6:	c9                   	leave
80105cf7:	c3                   	ret

80105cf8 <sys_mknod>:

int
sys_mknod(void)
{
80105cf8:	55                   	push   %ebp
80105cf9:	89 e5                	mov    %esp,%ebp
80105cfb:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip;
  char *path;
  int major, minor;

  begin_op();
80105cfe:	e8 ff d7 ff ff       	call   80103502 <begin_op>
  if((argstr(0, &path)) < 0 ||
80105d03:	83 ec 08             	sub    $0x8,%esp
80105d06:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105d09:	50                   	push   %eax
80105d0a:	6a 00                	push   $0x0
80105d0c:	e8 e7 f4 ff ff       	call   801051f8 <argstr>
80105d11:	83 c4 10             	add    $0x10,%esp
80105d14:	85 c0                	test   %eax,%eax
80105d16:	78 4f                	js     80105d67 <sys_mknod+0x6f>
     argint(1, &major) < 0 ||
80105d18:	83 ec 08             	sub    $0x8,%esp
80105d1b:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105d1e:	50                   	push   %eax
80105d1f:	6a 01                	push   $0x1
80105d21:	e8 3d f4 ff ff       	call   80105163 <argint>
80105d26:	83 c4 10             	add    $0x10,%esp
  if((argstr(0, &path)) < 0 ||
80105d29:	85 c0                	test   %eax,%eax
80105d2b:	78 3a                	js     80105d67 <sys_mknod+0x6f>
     argint(2, &minor) < 0 ||
80105d2d:	83 ec 08             	sub    $0x8,%esp
80105d30:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105d33:	50                   	push   %eax
80105d34:	6a 02                	push   $0x2
80105d36:	e8 28 f4 ff ff       	call   80105163 <argint>
80105d3b:	83 c4 10             	add    $0x10,%esp
     argint(1, &major) < 0 ||
80105d3e:	85 c0                	test   %eax,%eax
80105d40:	78 25                	js     80105d67 <sys_mknod+0x6f>
     (ip = create(path, T_DEV, major, minor)) == 0){
80105d42:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105d45:	0f bf c8             	movswl %ax,%ecx
80105d48:	8b 45 ec             	mov    -0x14(%ebp),%eax
80105d4b:	0f bf d0             	movswl %ax,%edx
80105d4e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d51:	51                   	push   %ecx
80105d52:	52                   	push   %edx
80105d53:	6a 03                	push   $0x3
80105d55:	50                   	push   %eax
80105d56:	e8 cd fb ff ff       	call   80105928 <create>
80105d5b:	83 c4 10             	add    $0x10,%esp
80105d5e:	89 45 f4             	mov    %eax,-0xc(%ebp)
     argint(2, &minor) < 0 ||
80105d61:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105d65:	75 0c                	jne    80105d73 <sys_mknod+0x7b>
    end_op();
80105d67:	e8 22 d8 ff ff       	call   8010358e <end_op>
    return -1;
80105d6c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105d71:	eb 18                	jmp    80105d8b <sys_mknod+0x93>
  }
  iunlockput(ip);
80105d73:	83 ec 0c             	sub    $0xc,%esp
80105d76:	ff 75 f4             	push   -0xc(%ebp)
80105d79:	e8 a5 be ff ff       	call   80101c23 <iunlockput>
80105d7e:	83 c4 10             	add    $0x10,%esp
  end_op();
80105d81:	e8 08 d8 ff ff       	call   8010358e <end_op>
  return 0;
80105d86:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105d8b:	c9                   	leave
80105d8c:	c3                   	ret

80105d8d <sys_chdir>:

int
sys_chdir(void)
{
80105d8d:	55                   	push   %ebp
80105d8e:	89 e5                	mov    %esp,%ebp
80105d90:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;
  struct proc *curproc = myproc();
80105d93:	e8 5c e1 ff ff       	call   80103ef4 <myproc>
80105d98:	89 45 f4             	mov    %eax,-0xc(%ebp)
  
  begin_op();
80105d9b:	e8 62 d7 ff ff       	call   80103502 <begin_op>
  if(argstr(0, &path) < 0 || (ip = namei(path)) == 0){
80105da0:	83 ec 08             	sub    $0x8,%esp
80105da3:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105da6:	50                   	push   %eax
80105da7:	6a 00                	push   $0x0
80105da9:	e8 4a f4 ff ff       	call   801051f8 <argstr>
80105dae:	83 c4 10             	add    $0x10,%esp
80105db1:	85 c0                	test   %eax,%eax
80105db3:	78 18                	js     80105dcd <sys_chdir+0x40>
80105db5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80105db8:	83 ec 0c             	sub    $0xc,%esp
80105dbb:	50                   	push   %eax
80105dbc:	e8 64 c7 ff ff       	call   80102525 <namei>
80105dc1:	83 c4 10             	add    $0x10,%esp
80105dc4:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105dc7:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105dcb:	75 0c                	jne    80105dd9 <sys_chdir+0x4c>
    end_op();
80105dcd:	e8 bc d7 ff ff       	call   8010358e <end_op>
    return -1;
80105dd2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105dd7:	eb 68                	jmp    80105e41 <sys_chdir+0xb4>
  }
  ilock(ip);
80105dd9:	83 ec 0c             	sub    $0xc,%esp
80105ddc:	ff 75 f0             	push   -0x10(%ebp)
80105ddf:	e8 0e bc ff ff       	call   801019f2 <ilock>
80105de4:	83 c4 10             	add    $0x10,%esp
  if(ip->type != T_DIR){
80105de7:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105dea:	0f b7 40 50          	movzwl 0x50(%eax),%eax
80105dee:	66 83 f8 01          	cmp    $0x1,%ax
80105df2:	74 1a                	je     80105e0e <sys_chdir+0x81>
    iunlockput(ip);
80105df4:	83 ec 0c             	sub    $0xc,%esp
80105df7:	ff 75 f0             	push   -0x10(%ebp)
80105dfa:	e8 24 be ff ff       	call   80101c23 <iunlockput>
80105dff:	83 c4 10             	add    $0x10,%esp
    end_op();
80105e02:	e8 87 d7 ff ff       	call   8010358e <end_op>
    return -1;
80105e07:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e0c:	eb 33                	jmp    80105e41 <sys_chdir+0xb4>
  }
  iunlock(ip);
80105e0e:	83 ec 0c             	sub    $0xc,%esp
80105e11:	ff 75 f0             	push   -0x10(%ebp)
80105e14:	e8 ec bc ff ff       	call   80101b05 <iunlock>
80105e19:	83 c4 10             	add    $0x10,%esp
  iput(curproc->cwd);
80105e1c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e1f:	8b 40 68             	mov    0x68(%eax),%eax
80105e22:	83 ec 0c             	sub    $0xc,%esp
80105e25:	50                   	push   %eax
80105e26:	e8 28 bd ff ff       	call   80101b53 <iput>
80105e2b:	83 c4 10             	add    $0x10,%esp
  end_op();
80105e2e:	e8 5b d7 ff ff       	call   8010358e <end_op>
  curproc->cwd = ip;
80105e33:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e36:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105e39:	89 50 68             	mov    %edx,0x68(%eax)
  return 0;
80105e3c:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105e41:	c9                   	leave
80105e42:	c3                   	ret

80105e43 <sys_exec>:

int
sys_exec(void)
{
80105e43:	55                   	push   %ebp
80105e44:	89 e5                	mov    %esp,%ebp
80105e46:	81 ec 98 00 00 00    	sub    $0x98,%esp
  char *path, *argv[MAXARG];
  int i;
  uint uargv, uarg;

  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
80105e4c:	83 ec 08             	sub    $0x8,%esp
80105e4f:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105e52:	50                   	push   %eax
80105e53:	6a 00                	push   $0x0
80105e55:	e8 9e f3 ff ff       	call   801051f8 <argstr>
80105e5a:	83 c4 10             	add    $0x10,%esp
80105e5d:	85 c0                	test   %eax,%eax
80105e5f:	78 18                	js     80105e79 <sys_exec+0x36>
80105e61:	83 ec 08             	sub    $0x8,%esp
80105e64:	8d 85 6c ff ff ff    	lea    -0x94(%ebp),%eax
80105e6a:	50                   	push   %eax
80105e6b:	6a 01                	push   $0x1
80105e6d:	e8 f1 f2 ff ff       	call   80105163 <argint>
80105e72:	83 c4 10             	add    $0x10,%esp
80105e75:	85 c0                	test   %eax,%eax
80105e77:	79 0a                	jns    80105e83 <sys_exec+0x40>
    return -1;
80105e79:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e7e:	e9 c6 00 00 00       	jmp    80105f49 <sys_exec+0x106>
  }
  memset(argv, 0, sizeof(argv));
80105e83:	83 ec 04             	sub    $0x4,%esp
80105e86:	68 80 00 00 00       	push   $0x80
80105e8b:	6a 00                	push   $0x0
80105e8d:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
80105e93:	50                   	push   %eax
80105e94:	e8 9f ef ff ff       	call   80104e38 <memset>
80105e99:	83 c4 10             	add    $0x10,%esp
  for(i=0;; i++){
80105e9c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    if(i >= NELEM(argv))
80105ea3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105ea6:	83 f8 1f             	cmp    $0x1f,%eax
80105ea9:	76 0a                	jbe    80105eb5 <sys_exec+0x72>
      return -1;
80105eab:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105eb0:	e9 94 00 00 00       	jmp    80105f49 <sys_exec+0x106>
    if(fetchint(uargv+4*i, (int*)&uarg) < 0)
80105eb5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105eb8:	c1 e0 02             	shl    $0x2,%eax
80105ebb:	89 c2                	mov    %eax,%edx
80105ebd:	8b 85 6c ff ff ff    	mov    -0x94(%ebp),%eax
80105ec3:	01 c2                	add    %eax,%edx
80105ec5:	83 ec 08             	sub    $0x8,%esp
80105ec8:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
80105ece:	50                   	push   %eax
80105ecf:	52                   	push   %edx
80105ed0:	e8 ed f1 ff ff       	call   801050c2 <fetchint>
80105ed5:	83 c4 10             	add    $0x10,%esp
80105ed8:	85 c0                	test   %eax,%eax
80105eda:	79 07                	jns    80105ee3 <sys_exec+0xa0>
      return -1;
80105edc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ee1:	eb 66                	jmp    80105f49 <sys_exec+0x106>
    if(uarg == 0){
80105ee3:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
80105ee9:	85 c0                	test   %eax,%eax
80105eeb:	75 27                	jne    80105f14 <sys_exec+0xd1>
      argv[i] = 0;
80105eed:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105ef0:	c7 84 85 70 ff ff ff 	movl   $0x0,-0x90(%ebp,%eax,4)
80105ef7:	00 00 00 00 
      break;
80105efb:	90                   	nop
    }
    if(fetchstr(uarg, &argv[i]) < 0)
      return -1;
  }
  return exec(path, argv);
80105efc:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105eff:	83 ec 08             	sub    $0x8,%esp
80105f02:	8d 95 70 ff ff ff    	lea    -0x90(%ebp),%edx
80105f08:	52                   	push   %edx
80105f09:	50                   	push   %eax
80105f0a:	e8 7b ac ff ff       	call   80100b8a <exec>
80105f0f:	83 c4 10             	add    $0x10,%esp
80105f12:	eb 35                	jmp    80105f49 <sys_exec+0x106>
    if(fetchstr(uarg, &argv[i]) < 0)
80105f14:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
80105f1a:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105f1d:	c1 e2 02             	shl    $0x2,%edx
80105f20:	01 c2                	add    %eax,%edx
80105f22:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
80105f28:	83 ec 08             	sub    $0x8,%esp
80105f2b:	52                   	push   %edx
80105f2c:	50                   	push   %eax
80105f2d:	e8 cf f1 ff ff       	call   80105101 <fetchstr>
80105f32:	83 c4 10             	add    $0x10,%esp
80105f35:	85 c0                	test   %eax,%eax
80105f37:	79 07                	jns    80105f40 <sys_exec+0xfd>
      return -1;
80105f39:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105f3e:	eb 09                	jmp    80105f49 <sys_exec+0x106>
  for(i=0;; i++){
80105f40:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    if(i >= NELEM(argv))
80105f44:	e9 5a ff ff ff       	jmp    80105ea3 <sys_exec+0x60>
}
80105f49:	c9                   	leave
80105f4a:	c3                   	ret

80105f4b <sys_pipe>:

int
sys_pipe(void)
{
80105f4b:	55                   	push   %ebp
80105f4c:	89 e5                	mov    %esp,%ebp
80105f4e:	83 ec 28             	sub    $0x28,%esp
  int *fd;
  struct file *rf, *wf;
  int fd0, fd1;

  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
80105f51:	83 ec 04             	sub    $0x4,%esp
80105f54:	6a 08                	push   $0x8
80105f56:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105f59:	50                   	push   %eax
80105f5a:	6a 00                	push   $0x0
80105f5c:	e8 2f f2 ff ff       	call   80105190 <argptr>
80105f61:	83 c4 10             	add    $0x10,%esp
80105f64:	85 c0                	test   %eax,%eax
80105f66:	79 0a                	jns    80105f72 <sys_pipe+0x27>
    return -1;
80105f68:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105f6d:	e9 ae 00 00 00       	jmp    80106020 <sys_pipe+0xd5>
  if(pipealloc(&rf, &wf) < 0)
80105f72:	83 ec 08             	sub    $0x8,%esp
80105f75:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105f78:	50                   	push   %eax
80105f79:	8d 45 e8             	lea    -0x18(%ebp),%eax
80105f7c:	50                   	push   %eax
80105f7d:	e8 af da ff ff       	call   80103a31 <pipealloc>
80105f82:	83 c4 10             	add    $0x10,%esp
80105f85:	85 c0                	test   %eax,%eax
80105f87:	79 0a                	jns    80105f93 <sys_pipe+0x48>
    return -1;
80105f89:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105f8e:	e9 8d 00 00 00       	jmp    80106020 <sys_pipe+0xd5>
  fd0 = -1;
80105f93:	c7 45 f4 ff ff ff ff 	movl   $0xffffffff,-0xc(%ebp)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
80105f9a:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105f9d:	83 ec 0c             	sub    $0xc,%esp
80105fa0:	50                   	push   %eax
80105fa1:	e8 7b f3 ff ff       	call   80105321 <fdalloc>
80105fa6:	83 c4 10             	add    $0x10,%esp
80105fa9:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105fac:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105fb0:	78 18                	js     80105fca <sys_pipe+0x7f>
80105fb2:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105fb5:	83 ec 0c             	sub    $0xc,%esp
80105fb8:	50                   	push   %eax
80105fb9:	e8 63 f3 ff ff       	call   80105321 <fdalloc>
80105fbe:	83 c4 10             	add    $0x10,%esp
80105fc1:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105fc4:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105fc8:	79 3e                	jns    80106008 <sys_pipe+0xbd>
    if(fd0 >= 0)
80105fca:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105fce:	78 13                	js     80105fe3 <sys_pipe+0x98>
      myproc()->ofile[fd0] = 0;
80105fd0:	e8 1f df ff ff       	call   80103ef4 <myproc>
80105fd5:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105fd8:	83 c2 08             	add    $0x8,%edx
80105fdb:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80105fe2:	00 
    fileclose(rf);
80105fe3:	8b 45 e8             	mov    -0x18(%ebp),%eax
80105fe6:	83 ec 0c             	sub    $0xc,%esp
80105fe9:	50                   	push   %eax
80105fea:	e8 b6 b0 ff ff       	call   801010a5 <fileclose>
80105fef:	83 c4 10             	add    $0x10,%esp
    fileclose(wf);
80105ff2:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105ff5:	83 ec 0c             	sub    $0xc,%esp
80105ff8:	50                   	push   %eax
80105ff9:	e8 a7 b0 ff ff       	call   801010a5 <fileclose>
80105ffe:	83 c4 10             	add    $0x10,%esp
    return -1;
80106001:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106006:	eb 18                	jmp    80106020 <sys_pipe+0xd5>
  }
  fd[0] = fd0;
80106008:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010600b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010600e:	89 10                	mov    %edx,(%eax)
  fd[1] = fd1;
80106010:	8b 45 ec             	mov    -0x14(%ebp),%eax
80106013:	8d 50 04             	lea    0x4(%eax),%edx
80106016:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106019:	89 02                	mov    %eax,(%edx)
  return 0;
8010601b:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106020:	c9                   	leave
80106021:	c3                   	ret

80106022 <sys_fork>:
#include "mmu.h"
#include "proc.h"

int
sys_fork(void)
{
80106022:	55                   	push   %ebp
80106023:	89 e5                	mov    %esp,%ebp
80106025:	83 ec 08             	sub    $0x8,%esp
  return fork();
80106028:	e8 c6 e1 ff ff       	call   801041f3 <fork>
}
8010602d:	c9                   	leave
8010602e:	c3                   	ret

8010602f <sys_exit>:

int
sys_exit(void)
{
8010602f:	55                   	push   %ebp
80106030:	89 e5                	mov    %esp,%ebp
80106032:	83 ec 08             	sub    $0x8,%esp
  exit();
80106035:	e8 32 e3 ff ff       	call   8010436c <exit>
  return 0;  // not reached
8010603a:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010603f:	c9                   	leave
80106040:	c3                   	ret

80106041 <sys_wait>:

int
sys_wait(void)
{
80106041:	55                   	push   %ebp
80106042:	89 e5                	mov    %esp,%ebp
80106044:	83 ec 08             	sub    $0x8,%esp
  return wait();
80106047:	e8 40 e4 ff ff       	call   8010448c <wait>
}
8010604c:	c9                   	leave
8010604d:	c3                   	ret

8010604e <sys_kill>:

int
sys_kill(void)
{
8010604e:	55                   	push   %ebp
8010604f:	89 e5                	mov    %esp,%ebp
80106051:	83 ec 18             	sub    $0x18,%esp
  int pid;

  if(argint(0, &pid) < 0)
80106054:	83 ec 08             	sub    $0x8,%esp
80106057:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010605a:	50                   	push   %eax
8010605b:	6a 00                	push   $0x0
8010605d:	e8 01 f1 ff ff       	call   80105163 <argint>
80106062:	83 c4 10             	add    $0x10,%esp
80106065:	85 c0                	test   %eax,%eax
80106067:	79 07                	jns    80106070 <sys_kill+0x22>
    return -1;
80106069:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010606e:	eb 0f                	jmp    8010607f <sys_kill+0x31>
  return kill(pid);
80106070:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106073:	83 ec 0c             	sub    $0xc,%esp
80106076:	50                   	push   %eax
80106077:	e8 3f e8 ff ff       	call   801048bb <kill>
8010607c:	83 c4 10             	add    $0x10,%esp
}
8010607f:	c9                   	leave
80106080:	c3                   	ret

80106081 <sys_getpid>:

int
sys_getpid(void)
{
80106081:	55                   	push   %ebp
80106082:	89 e5                	mov    %esp,%ebp
80106084:	83 ec 08             	sub    $0x8,%esp
  return myproc()->pid;
80106087:	e8 68 de ff ff       	call   80103ef4 <myproc>
8010608c:	8b 40 10             	mov    0x10(%eax),%eax
}
8010608f:	c9                   	leave
80106090:	c3                   	ret

80106091 <sys_sbrk>:

int
sys_sbrk(void)
{
80106091:	55                   	push   %ebp
80106092:	89 e5                	mov    %esp,%ebp
80106094:	83 ec 18             	sub    $0x18,%esp
  int addr;
  int n;

  if(argint(0, &n) < 0)
80106097:	83 ec 08             	sub    $0x8,%esp
8010609a:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010609d:	50                   	push   %eax
8010609e:	6a 00                	push   $0x0
801060a0:	e8 be f0 ff ff       	call   80105163 <argint>
801060a5:	83 c4 10             	add    $0x10,%esp
801060a8:	85 c0                	test   %eax,%eax
801060aa:	79 07                	jns    801060b3 <sys_sbrk+0x22>
    return -1;
801060ac:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801060b1:	eb 27                	jmp    801060da <sys_sbrk+0x49>
  addr = myproc()->sz;
801060b3:	e8 3c de ff ff       	call   80103ef4 <myproc>
801060b8:	8b 00                	mov    (%eax),%eax
801060ba:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(growproc(n) < 0)
801060bd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801060c0:	83 ec 0c             	sub    $0xc,%esp
801060c3:	50                   	push   %eax
801060c4:	e8 8f e0 ff ff       	call   80104158 <growproc>
801060c9:	83 c4 10             	add    $0x10,%esp
801060cc:	85 c0                	test   %eax,%eax
801060ce:	79 07                	jns    801060d7 <sys_sbrk+0x46>
    return -1;
801060d0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801060d5:	eb 03                	jmp    801060da <sys_sbrk+0x49>
  return addr;
801060d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801060da:	c9                   	leave
801060db:	c3                   	ret

801060dc <sys_sleep>:

int
sys_sleep(void)
{
801060dc:	55                   	push   %ebp
801060dd:	89 e5                	mov    %esp,%ebp
801060df:	83 ec 18             	sub    $0x18,%esp
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
801060e2:	83 ec 08             	sub    $0x8,%esp
801060e5:	8d 45 f0             	lea    -0x10(%ebp),%eax
801060e8:	50                   	push   %eax
801060e9:	6a 00                	push   $0x0
801060eb:	e8 73 f0 ff ff       	call   80105163 <argint>
801060f0:	83 c4 10             	add    $0x10,%esp
801060f3:	85 c0                	test   %eax,%eax
801060f5:	79 07                	jns    801060fe <sys_sleep+0x22>
    return -1;
801060f7:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801060fc:	eb 76                	jmp    80106174 <sys_sleep+0x98>
  acquire(&tickslock);
801060fe:	83 ec 0c             	sub    $0xc,%esp
80106101:	68 80 9a 11 80       	push   $0x80119a80
80106106:	e8 b7 ea ff ff       	call   80104bc2 <acquire>
8010610b:	83 c4 10             	add    $0x10,%esp
  ticks0 = ticks;
8010610e:	a1 b4 9a 11 80       	mov    0x80119ab4,%eax
80106113:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(ticks - ticks0 < n){
80106116:	eb 38                	jmp    80106150 <sys_sleep+0x74>
    if(myproc()->killed){
80106118:	e8 d7 dd ff ff       	call   80103ef4 <myproc>
8010611d:	8b 40 24             	mov    0x24(%eax),%eax
80106120:	85 c0                	test   %eax,%eax
80106122:	74 17                	je     8010613b <sys_sleep+0x5f>
      release(&tickslock);
80106124:	83 ec 0c             	sub    $0xc,%esp
80106127:	68 80 9a 11 80       	push   $0x80119a80
8010612c:	e8 ff ea ff ff       	call   80104c30 <release>
80106131:	83 c4 10             	add    $0x10,%esp
      return -1;
80106134:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106139:	eb 39                	jmp    80106174 <sys_sleep+0x98>
    }
    sleep(&ticks, &tickslock);
8010613b:	83 ec 08             	sub    $0x8,%esp
8010613e:	68 80 9a 11 80       	push   $0x80119a80
80106143:	68 b4 9a 11 80       	push   $0x80119ab4
80106148:	e8 50 e6 ff ff       	call   8010479d <sleep>
8010614d:	83 c4 10             	add    $0x10,%esp
  while(ticks - ticks0 < n){
80106150:	a1 b4 9a 11 80       	mov    0x80119ab4,%eax
80106155:	2b 45 f4             	sub    -0xc(%ebp),%eax
80106158:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010615b:	39 d0                	cmp    %edx,%eax
8010615d:	72 b9                	jb     80106118 <sys_sleep+0x3c>
  }
  release(&tickslock);
8010615f:	83 ec 0c             	sub    $0xc,%esp
80106162:	68 80 9a 11 80       	push   $0x80119a80
80106167:	e8 c4 ea ff ff       	call   80104c30 <release>
8010616c:	83 c4 10             	add    $0x10,%esp
  return 0;
8010616f:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106174:	c9                   	leave
80106175:	c3                   	ret

80106176 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
80106176:	55                   	push   %ebp
80106177:	89 e5                	mov    %esp,%ebp
80106179:	83 ec 18             	sub    $0x18,%esp
  uint xticks;

  acquire(&tickslock);
8010617c:	83 ec 0c             	sub    $0xc,%esp
8010617f:	68 80 9a 11 80       	push   $0x80119a80
80106184:	e8 39 ea ff ff       	call   80104bc2 <acquire>
80106189:	83 c4 10             	add    $0x10,%esp
  xticks = ticks;
8010618c:	a1 b4 9a 11 80       	mov    0x80119ab4,%eax
80106191:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&tickslock);
80106194:	83 ec 0c             	sub    $0xc,%esp
80106197:	68 80 9a 11 80       	push   $0x80119a80
8010619c:	e8 8f ea ff ff       	call   80104c30 <release>
801061a1:	83 c4 10             	add    $0x10,%esp
  return xticks;
801061a4:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801061a7:	c9                   	leave
801061a8:	c3                   	ret

801061a9 <sys_uthread_init>:

// uthread_init
int
sys_uthread_init(void) {
801061a9:	55                   	push   %ebp
801061aa:	89 e5                	mov    %esp,%ebp
801061ac:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int func_addr;

  if(argint(0, &func_addr) < 0)
801061af:	83 ec 08             	sub    $0x8,%esp
801061b2:	8d 45 f0             	lea    -0x10(%ebp),%eax
801061b5:	50                   	push   %eax
801061b6:	6a 00                	push   $0x0
801061b8:	e8 a6 ef ff ff       	call   80105163 <argint>
801061bd:	83 c4 10             	add    $0x10,%esp
801061c0:	85 c0                	test   %eax,%eax
801061c2:	79 07                	jns    801061cb <sys_uthread_init+0x22>
    return -1;
801061c4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801061c9:	eb 22                	jmp    801061ed <sys_uthread_init+0x44>

  p = myproc();
801061cb:	e8 24 dd ff ff       	call   80103ef4 <myproc>
801061d0:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if (p->scheduler == 0)
801061d3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801061d6:	8b 40 7c             	mov    0x7c(%eax),%eax
801061d9:	85 c0                	test   %eax,%eax
801061db:	75 0b                	jne    801061e8 <sys_uthread_init+0x3f>
    p->scheduler = func_addr;
801061dd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801061e0:	89 c2                	mov    %eax,%edx
801061e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801061e5:	89 50 7c             	mov    %edx,0x7c(%eax)

  return 0;
801061e8:	b8 00 00 00 00       	mov    $0x0,%eax
801061ed:	c9                   	leave
801061ee:	c3                   	ret

801061ef <alltraps>:

  # vectors.S sends all traps here.
.globl alltraps
alltraps:
  # Build trap frame.
  pushl %ds
801061ef:	1e                   	push   %ds
  pushl %es
801061f0:	06                   	push   %es
  pushl %fs
801061f1:	0f a0                	push   %fs
  pushl %gs
801061f3:	0f a8                	push   %gs
  pushal
801061f5:	60                   	pusha
  
  # Set up data segments.
  movw $(SEG_KDATA<<3), %ax
801061f6:	66 b8 10 00          	mov    $0x10,%ax
  movw %ax, %ds
801061fa:	8e d8                	mov    %eax,%ds
  movw %ax, %es
801061fc:	8e c0                	mov    %eax,%es

  # Call trap(tf), where tf=%esp
  pushl %esp
801061fe:	54                   	push   %esp
  call trap
801061ff:	e8 d7 01 00 00       	call   801063db <trap>
  addl $4, %esp
80106204:	83 c4 04             	add    $0x4,%esp

80106207 <trapret>:

  # Return falls through to trapret...
.globl trapret
trapret:
  popal
80106207:	61                   	popa
  popl %gs
80106208:	0f a9                	pop    %gs
  popl %fs
8010620a:	0f a1                	pop    %fs
  popl %es
8010620c:	07                   	pop    %es
  popl %ds
8010620d:	1f                   	pop    %ds
  addl $0x8, %esp  # trapno and errcode
8010620e:	83 c4 08             	add    $0x8,%esp
  iret
80106211:	cf                   	iret

80106212 <lidt>:
{
80106212:	55                   	push   %ebp
80106213:	89 e5                	mov    %esp,%ebp
80106215:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80106218:	8b 45 0c             	mov    0xc(%ebp),%eax
8010621b:	83 e8 01             	sub    $0x1,%eax
8010621e:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80106222:	8b 45 08             	mov    0x8(%ebp),%eax
80106225:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80106229:	8b 45 08             	mov    0x8(%ebp),%eax
8010622c:	c1 e8 10             	shr    $0x10,%eax
8010622f:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lidt (%0)" : : "r" (pd));
80106233:	8d 45 fa             	lea    -0x6(%ebp),%eax
80106236:	0f 01 18             	lidtl  (%eax)
}
80106239:	90                   	nop
8010623a:	c9                   	leave
8010623b:	c3                   	ret

8010623c <rcr2>:

static inline uint
rcr2(void)
{
8010623c:	55                   	push   %ebp
8010623d:	89 e5                	mov    %esp,%ebp
8010623f:	83 ec 10             	sub    $0x10,%esp
  uint val;
  asm volatile("movl %%cr2,%0" : "=r" (val));
80106242:	0f 20 d0             	mov    %cr2,%eax
80106245:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return val;
80106248:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010624b:	c9                   	leave
8010624c:	c3                   	ret

8010624d <tvinit>:
struct spinlock tickslock;
uint ticks;

void
tvinit(void)
{
8010624d:	55                   	push   %ebp
8010624e:	89 e5                	mov    %esp,%ebp
80106250:	83 ec 18             	sub    $0x18,%esp
  int i;

  for(i = 0; i < 256; i++)
80106253:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010625a:	e9 c3 00 00 00       	jmp    80106322 <tvinit+0xd5>
    SETGATE(idt[i], 0, SEG_KCODE<<3, vectors[i], 0);
8010625f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106262:	8b 04 85 7c f0 10 80 	mov    -0x7fef0f84(,%eax,4),%eax
80106269:	89 c2                	mov    %eax,%edx
8010626b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010626e:	66 89 14 c5 80 92 11 	mov    %dx,-0x7fee6d80(,%eax,8)
80106275:	80 
80106276:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106279:	66 c7 04 c5 82 92 11 	movw   $0x8,-0x7fee6d7e(,%eax,8)
80106280:	80 08 00 
80106283:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106286:	0f b6 14 c5 84 92 11 	movzbl -0x7fee6d7c(,%eax,8),%edx
8010628d:	80 
8010628e:	83 e2 e0             	and    $0xffffffe0,%edx
80106291:	88 14 c5 84 92 11 80 	mov    %dl,-0x7fee6d7c(,%eax,8)
80106298:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010629b:	0f b6 14 c5 84 92 11 	movzbl -0x7fee6d7c(,%eax,8),%edx
801062a2:	80 
801062a3:	83 e2 1f             	and    $0x1f,%edx
801062a6:	88 14 c5 84 92 11 80 	mov    %dl,-0x7fee6d7c(,%eax,8)
801062ad:	8b 45 f4             	mov    -0xc(%ebp),%eax
801062b0:	0f b6 14 c5 85 92 11 	movzbl -0x7fee6d7b(,%eax,8),%edx
801062b7:	80 
801062b8:	83 e2 f0             	and    $0xfffffff0,%edx
801062bb:	83 ca 0e             	or     $0xe,%edx
801062be:	88 14 c5 85 92 11 80 	mov    %dl,-0x7fee6d7b(,%eax,8)
801062c5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801062c8:	0f b6 14 c5 85 92 11 	movzbl -0x7fee6d7b(,%eax,8),%edx
801062cf:	80 
801062d0:	83 e2 ef             	and    $0xffffffef,%edx
801062d3:	88 14 c5 85 92 11 80 	mov    %dl,-0x7fee6d7b(,%eax,8)
801062da:	8b 45 f4             	mov    -0xc(%ebp),%eax
801062dd:	0f b6 14 c5 85 92 11 	movzbl -0x7fee6d7b(,%eax,8),%edx
801062e4:	80 
801062e5:	83 e2 9f             	and    $0xffffff9f,%edx
801062e8:	88 14 c5 85 92 11 80 	mov    %dl,-0x7fee6d7b(,%eax,8)
801062ef:	8b 45 f4             	mov    -0xc(%ebp),%eax
801062f2:	0f b6 14 c5 85 92 11 	movzbl -0x7fee6d7b(,%eax,8),%edx
801062f9:	80 
801062fa:	83 ca 80             	or     $0xffffff80,%edx
801062fd:	88 14 c5 85 92 11 80 	mov    %dl,-0x7fee6d7b(,%eax,8)
80106304:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106307:	8b 04 85 7c f0 10 80 	mov    -0x7fef0f84(,%eax,4),%eax
8010630e:	c1 e8 10             	shr    $0x10,%eax
80106311:	89 c2                	mov    %eax,%edx
80106313:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106316:	66 89 14 c5 86 92 11 	mov    %dx,-0x7fee6d7a(,%eax,8)
8010631d:	80 
  for(i = 0; i < 256; i++)
8010631e:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106322:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80106329:	0f 8e 30 ff ff ff    	jle    8010625f <tvinit+0x12>
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
8010632f:	a1 7c f1 10 80       	mov    0x8010f17c,%eax
80106334:	66 a3 80 94 11 80    	mov    %ax,0x80119480
8010633a:	66 c7 05 82 94 11 80 	movw   $0x8,0x80119482
80106341:	08 00 
80106343:	0f b6 05 84 94 11 80 	movzbl 0x80119484,%eax
8010634a:	83 e0 e0             	and    $0xffffffe0,%eax
8010634d:	a2 84 94 11 80       	mov    %al,0x80119484
80106352:	0f b6 05 84 94 11 80 	movzbl 0x80119484,%eax
80106359:	83 e0 1f             	and    $0x1f,%eax
8010635c:	a2 84 94 11 80       	mov    %al,0x80119484
80106361:	0f b6 05 85 94 11 80 	movzbl 0x80119485,%eax
80106368:	83 c8 0f             	or     $0xf,%eax
8010636b:	a2 85 94 11 80       	mov    %al,0x80119485
80106370:	0f b6 05 85 94 11 80 	movzbl 0x80119485,%eax
80106377:	83 e0 ef             	and    $0xffffffef,%eax
8010637a:	a2 85 94 11 80       	mov    %al,0x80119485
8010637f:	0f b6 05 85 94 11 80 	movzbl 0x80119485,%eax
80106386:	83 c8 60             	or     $0x60,%eax
80106389:	a2 85 94 11 80       	mov    %al,0x80119485
8010638e:	0f b6 05 85 94 11 80 	movzbl 0x80119485,%eax
80106395:	83 c8 80             	or     $0xffffff80,%eax
80106398:	a2 85 94 11 80       	mov    %al,0x80119485
8010639d:	a1 7c f1 10 80       	mov    0x8010f17c,%eax
801063a2:	c1 e8 10             	shr    $0x10,%eax
801063a5:	66 a3 86 94 11 80    	mov    %ax,0x80119486

  initlock(&tickslock, "time");
801063ab:	83 ec 08             	sub    $0x8,%esp
801063ae:	68 60 a8 10 80       	push   $0x8010a860
801063b3:	68 80 9a 11 80       	push   $0x80119a80
801063b8:	e8 e3 e7 ff ff       	call   80104ba0 <initlock>
801063bd:	83 c4 10             	add    $0x10,%esp
}
801063c0:	90                   	nop
801063c1:	c9                   	leave
801063c2:	c3                   	ret

801063c3 <idtinit>:

void
idtinit(void)
{
801063c3:	55                   	push   %ebp
801063c4:	89 e5                	mov    %esp,%ebp
  lidt(idt, sizeof(idt));
801063c6:	68 00 08 00 00       	push   $0x800
801063cb:	68 80 92 11 80       	push   $0x80119280
801063d0:	e8 3d fe ff ff       	call   80106212 <lidt>
801063d5:	83 c4 08             	add    $0x8,%esp
}
801063d8:	90                   	nop
801063d9:	c9                   	leave
801063da:	c3                   	ret

801063db <trap>:

//PAGEBREAK: 41
void
trap(struct trapframe *tf)
{
801063db:	55                   	push   %ebp
801063dc:	89 e5                	mov    %esp,%ebp
801063de:	57                   	push   %edi
801063df:	56                   	push   %esi
801063e0:	53                   	push   %ebx
801063e1:	83 ec 1c             	sub    $0x1c,%esp
  if(tf->trapno == T_SYSCALL){
801063e4:	8b 45 08             	mov    0x8(%ebp),%eax
801063e7:	8b 40 30             	mov    0x30(%eax),%eax
801063ea:	83 f8 40             	cmp    $0x40,%eax
801063ed:	75 3b                	jne    8010642a <trap+0x4f>
    if(myproc()->killed)
801063ef:	e8 00 db ff ff       	call   80103ef4 <myproc>
801063f4:	8b 40 24             	mov    0x24(%eax),%eax
801063f7:	85 c0                	test   %eax,%eax
801063f9:	74 05                	je     80106400 <trap+0x25>
      exit();
801063fb:	e8 6c df ff ff       	call   8010436c <exit>
    myproc()->tf = tf;
80106400:	e8 ef da ff ff       	call   80103ef4 <myproc>
80106405:	8b 55 08             	mov    0x8(%ebp),%edx
80106408:	89 50 18             	mov    %edx,0x18(%eax)
    syscall();
8010640b:	e8 1f ee ff ff       	call   8010522f <syscall>
    if(myproc()->killed)
80106410:	e8 df da ff ff       	call   80103ef4 <myproc>
80106415:	8b 40 24             	mov    0x24(%eax),%eax
80106418:	85 c0                	test   %eax,%eax
8010641a:	0f 84 62 02 00 00    	je     80106682 <trap+0x2a7>
      exit();
80106420:	e8 47 df ff ff       	call   8010436c <exit>
    return;
80106425:	e9 58 02 00 00       	jmp    80106682 <trap+0x2a7>
  }

  switch(tf->trapno){
8010642a:	8b 45 08             	mov    0x8(%ebp),%eax
8010642d:	8b 40 30             	mov    0x30(%eax),%eax
80106430:	83 e8 20             	sub    $0x20,%eax
80106433:	83 f8 1f             	cmp    $0x1f,%eax
80106436:	0f 87 11 01 00 00    	ja     8010654d <trap+0x172>
8010643c:	8b 04 85 08 a9 10 80 	mov    -0x7fef56f8(,%eax,4),%eax
80106443:	ff e0                	jmp    *%eax
  case T_IRQ0 + IRQ_TIMER:
    if(cpuid() == 0){
80106445:	e8 17 da ff ff       	call   80103e61 <cpuid>
8010644a:	85 c0                	test   %eax,%eax
8010644c:	75 3d                	jne    8010648b <trap+0xb0>
      acquire(&tickslock);
8010644e:	83 ec 0c             	sub    $0xc,%esp
80106451:	68 80 9a 11 80       	push   $0x80119a80
80106456:	e8 67 e7 ff ff       	call   80104bc2 <acquire>
8010645b:	83 c4 10             	add    $0x10,%esp
      ticks++;
8010645e:	a1 b4 9a 11 80       	mov    0x80119ab4,%eax
80106463:	83 c0 01             	add    $0x1,%eax
80106466:	a3 b4 9a 11 80       	mov    %eax,0x80119ab4
      wakeup(&ticks);
8010646b:	83 ec 0c             	sub    $0xc,%esp
8010646e:	68 b4 9a 11 80       	push   $0x80119ab4
80106473:	e8 0c e4 ff ff       	call   80104884 <wakeup>
80106478:	83 c4 10             	add    $0x10,%esp
      release(&tickslock);
8010647b:	83 ec 0c             	sub    $0xc,%esp
8010647e:	68 80 9a 11 80       	push   $0x80119a80
80106483:	e8 a8 e7 ff ff       	call   80104c30 <release>
80106488:	83 c4 10             	add    $0x10,%esp
    }

    // 현재 프로세스가 존재하고, 스케줄러가 등록되어 있으며, 10 ticks 마다 실행
    if(myproc() && myproc()->scheduler != 0 && ticks % 10 == 0) {
8010648b:	e8 64 da ff ff       	call   80103ef4 <myproc>
80106490:	85 c0                	test   %eax,%eax
80106492:	74 44                	je     801064d8 <trap+0xfd>
80106494:	e8 5b da ff ff       	call   80103ef4 <myproc>
80106499:	8b 40 7c             	mov    0x7c(%eax),%eax
8010649c:	85 c0                	test   %eax,%eax
8010649e:	74 38                	je     801064d8 <trap+0xfd>
801064a0:	8b 0d b4 9a 11 80    	mov    0x80119ab4,%ecx
801064a6:	ba cd cc cc cc       	mov    $0xcccccccd,%edx
801064ab:	89 c8                	mov    %ecx,%eax
801064ad:	f7 e2                	mul    %edx
801064af:	c1 ea 03             	shr    $0x3,%edx
801064b2:	89 d0                	mov    %edx,%eax
801064b4:	c1 e0 02             	shl    $0x2,%eax
801064b7:	01 d0                	add    %edx,%eax
801064b9:	01 c0                	add    %eax,%eax
801064bb:	29 c1                	sub    %eax,%ecx
801064bd:	89 ca                	mov    %ecx,%edx
801064bf:	85 d2                	test   %edx,%edx
801064c1:	75 15                	jne    801064d8 <trap+0xfd>
        myproc()->tf->eip = myproc()->scheduler;
801064c3:	e8 2c da ff ff       	call   80103ef4 <myproc>
801064c8:	89 c3                	mov    %eax,%ebx
801064ca:	e8 25 da ff ff       	call   80103ef4 <myproc>
801064cf:	8b 40 18             	mov    0x18(%eax),%eax
801064d2:	8b 53 7c             	mov    0x7c(%ebx),%edx
801064d5:	89 50 38             	mov    %edx,0x38(%eax)
    }

    lapiceoi();
801064d8:	e8 05 cb ff ff       	call   80102fe2 <lapiceoi>
    break;
801064dd:	e9 20 01 00 00       	jmp    80106602 <trap+0x227>
  case T_IRQ0 + IRQ_IDE:
    ideintr();
801064e2:	e8 75 c3 ff ff       	call   8010285c <ideintr>
    lapiceoi();
801064e7:	e8 f6 ca ff ff       	call   80102fe2 <lapiceoi>
    break;
801064ec:	e9 11 01 00 00       	jmp    80106602 <trap+0x227>
  case T_IRQ0 + IRQ_IDE+1:
    // Bochs generates spurious IDE1 interrupts.
    break;
  case T_IRQ0 + IRQ_KBD:
    kbdintr();
801064f1:	e8 37 c9 ff ff       	call   80102e2d <kbdintr>
    lapiceoi();
801064f6:	e8 e7 ca ff ff       	call   80102fe2 <lapiceoi>
    break;
801064fb:	e9 02 01 00 00       	jmp    80106602 <trap+0x227>
  case T_IRQ0 + IRQ_COM1:
    uartintr();
80106500:	e8 51 03 00 00       	call   80106856 <uartintr>
    lapiceoi();
80106505:	e8 d8 ca ff ff       	call   80102fe2 <lapiceoi>
    break;
8010650a:	e9 f3 00 00 00       	jmp    80106602 <trap+0x227>
  case T_IRQ0 + 0xB:
    i8254_intr();
8010650f:	e8 77 2b 00 00       	call   8010908b <i8254_intr>
    lapiceoi();
80106514:	e8 c9 ca ff ff       	call   80102fe2 <lapiceoi>
    break;
80106519:	e9 e4 00 00 00       	jmp    80106602 <trap+0x227>
  case T_IRQ0 + IRQ_SPURIOUS:
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
8010651e:	8b 45 08             	mov    0x8(%ebp),%eax
80106521:	8b 70 38             	mov    0x38(%eax),%esi
            cpuid(), tf->cs, tf->eip);
80106524:	8b 45 08             	mov    0x8(%ebp),%eax
80106527:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
8010652b:	0f b7 d8             	movzwl %ax,%ebx
8010652e:	e8 2e d9 ff ff       	call   80103e61 <cpuid>
80106533:	56                   	push   %esi
80106534:	53                   	push   %ebx
80106535:	50                   	push   %eax
80106536:	68 68 a8 10 80       	push   $0x8010a868
8010653b:	e8 b4 9e ff ff       	call   801003f4 <cprintf>
80106540:	83 c4 10             	add    $0x10,%esp
    lapiceoi();
80106543:	e8 9a ca ff ff       	call   80102fe2 <lapiceoi>
    break;
80106548:	e9 b5 00 00 00       	jmp    80106602 <trap+0x227>

  //PAGEBREAK: 13
  default:
    if(myproc() == 0 || (tf->cs&3) == 0){
8010654d:	e8 a2 d9 ff ff       	call   80103ef4 <myproc>
80106552:	85 c0                	test   %eax,%eax
80106554:	74 11                	je     80106567 <trap+0x18c>
80106556:	8b 45 08             	mov    0x8(%ebp),%eax
80106559:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010655d:	0f b7 c0             	movzwl %ax,%eax
80106560:	83 e0 03             	and    $0x3,%eax
80106563:	85 c0                	test   %eax,%eax
80106565:	75 39                	jne    801065a0 <trap+0x1c5>
      // In kernel, it must be our mistake.
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80106567:	e8 d0 fc ff ff       	call   8010623c <rcr2>
8010656c:	89 c3                	mov    %eax,%ebx
8010656e:	8b 45 08             	mov    0x8(%ebp),%eax
80106571:	8b 70 38             	mov    0x38(%eax),%esi
80106574:	e8 e8 d8 ff ff       	call   80103e61 <cpuid>
80106579:	8b 55 08             	mov    0x8(%ebp),%edx
8010657c:	8b 52 30             	mov    0x30(%edx),%edx
8010657f:	83 ec 0c             	sub    $0xc,%esp
80106582:	53                   	push   %ebx
80106583:	56                   	push   %esi
80106584:	50                   	push   %eax
80106585:	52                   	push   %edx
80106586:	68 8c a8 10 80       	push   $0x8010a88c
8010658b:	e8 64 9e ff ff       	call   801003f4 <cprintf>
80106590:	83 c4 20             	add    $0x20,%esp
              tf->trapno, cpuid(), tf->eip, rcr2());
      panic("trap");
80106593:	83 ec 0c             	sub    $0xc,%esp
80106596:	68 be a8 10 80       	push   $0x8010a8be
8010659b:	e8 09 a0 ff ff       	call   801005a9 <panic>
    }
    // In user space, assume process misbehaved.
    cprintf("pid %d %s: trap %d err %d on cpu %d "
801065a0:	e8 97 fc ff ff       	call   8010623c <rcr2>
801065a5:	89 c6                	mov    %eax,%esi
801065a7:	8b 45 08             	mov    0x8(%ebp),%eax
801065aa:	8b 40 38             	mov    0x38(%eax),%eax
801065ad:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801065b0:	e8 ac d8 ff ff       	call   80103e61 <cpuid>
801065b5:	89 c3                	mov    %eax,%ebx
801065b7:	8b 45 08             	mov    0x8(%ebp),%eax
801065ba:	8b 78 34             	mov    0x34(%eax),%edi
801065bd:	89 7d e0             	mov    %edi,-0x20(%ebp)
801065c0:	8b 45 08             	mov    0x8(%ebp),%eax
801065c3:	8b 78 30             	mov    0x30(%eax),%edi
            "eip 0x%x addr 0x%x--kill proc\n",
            myproc()->pid, myproc()->name, tf->trapno,
801065c6:	e8 29 d9 ff ff       	call   80103ef4 <myproc>
801065cb:	8d 48 6c             	lea    0x6c(%eax),%ecx
801065ce:	89 4d dc             	mov    %ecx,-0x24(%ebp)
801065d1:	e8 1e d9 ff ff       	call   80103ef4 <myproc>
    cprintf("pid %d %s: trap %d err %d on cpu %d "
801065d6:	8b 40 10             	mov    0x10(%eax),%eax
801065d9:	56                   	push   %esi
801065da:	ff 75 e4             	push   -0x1c(%ebp)
801065dd:	53                   	push   %ebx
801065de:	ff 75 e0             	push   -0x20(%ebp)
801065e1:	57                   	push   %edi
801065e2:	ff 75 dc             	push   -0x24(%ebp)
801065e5:	50                   	push   %eax
801065e6:	68 c4 a8 10 80       	push   $0x8010a8c4
801065eb:	e8 04 9e ff ff       	call   801003f4 <cprintf>
801065f0:	83 c4 20             	add    $0x20,%esp
            tf->err, cpuid(), tf->eip, rcr2());
    myproc()->killed = 1;
801065f3:	e8 fc d8 ff ff       	call   80103ef4 <myproc>
801065f8:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
801065ff:	eb 01                	jmp    80106602 <trap+0x227>
    break;
80106601:	90                   	nop
  }

  // Force process exit if it has been killed and is in user space.
  // (If it is still executing in the kernel, let it keep running
  // until it gets to the regular system call return.)
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80106602:	e8 ed d8 ff ff       	call   80103ef4 <myproc>
80106607:	85 c0                	test   %eax,%eax
80106609:	74 23                	je     8010662e <trap+0x253>
8010660b:	e8 e4 d8 ff ff       	call   80103ef4 <myproc>
80106610:	8b 40 24             	mov    0x24(%eax),%eax
80106613:	85 c0                	test   %eax,%eax
80106615:	74 17                	je     8010662e <trap+0x253>
80106617:	8b 45 08             	mov    0x8(%ebp),%eax
8010661a:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
8010661e:	0f b7 c0             	movzwl %ax,%eax
80106621:	83 e0 03             	and    $0x3,%eax
80106624:	83 f8 03             	cmp    $0x3,%eax
80106627:	75 05                	jne    8010662e <trap+0x253>
    exit();
80106629:	e8 3e dd ff ff       	call   8010436c <exit>

  // Force process to give up CPU on clock tick.
  // If interrupts were on while locks held, would need to check nlock.
  if(myproc() && myproc()->state == RUNNING &&
8010662e:	e8 c1 d8 ff ff       	call   80103ef4 <myproc>
80106633:	85 c0                	test   %eax,%eax
80106635:	74 1d                	je     80106654 <trap+0x279>
80106637:	e8 b8 d8 ff ff       	call   80103ef4 <myproc>
8010663c:	8b 40 0c             	mov    0xc(%eax),%eax
8010663f:	83 f8 04             	cmp    $0x4,%eax
80106642:	75 10                	jne    80106654 <trap+0x279>
     tf->trapno == T_IRQ0+IRQ_TIMER)
80106644:	8b 45 08             	mov    0x8(%ebp),%eax
80106647:	8b 40 30             	mov    0x30(%eax),%eax
  if(myproc() && myproc()->state == RUNNING &&
8010664a:	83 f8 20             	cmp    $0x20,%eax
8010664d:	75 05                	jne    80106654 <trap+0x279>
    yield();
8010664f:	e8 c9 e0 ff ff       	call   8010471d <yield>

  // Check if the process has been killed since we yielded
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80106654:	e8 9b d8 ff ff       	call   80103ef4 <myproc>
80106659:	85 c0                	test   %eax,%eax
8010665b:	74 26                	je     80106683 <trap+0x2a8>
8010665d:	e8 92 d8 ff ff       	call   80103ef4 <myproc>
80106662:	8b 40 24             	mov    0x24(%eax),%eax
80106665:	85 c0                	test   %eax,%eax
80106667:	74 1a                	je     80106683 <trap+0x2a8>
80106669:	8b 45 08             	mov    0x8(%ebp),%eax
8010666c:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106670:	0f b7 c0             	movzwl %ax,%eax
80106673:	83 e0 03             	and    $0x3,%eax
80106676:	83 f8 03             	cmp    $0x3,%eax
80106679:	75 08                	jne    80106683 <trap+0x2a8>
    exit();
8010667b:	e8 ec dc ff ff       	call   8010436c <exit>
80106680:	eb 01                	jmp    80106683 <trap+0x2a8>
    return;
80106682:	90                   	nop
}
80106683:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106686:	5b                   	pop    %ebx
80106687:	5e                   	pop    %esi
80106688:	5f                   	pop    %edi
80106689:	5d                   	pop    %ebp
8010668a:	c3                   	ret

8010668b <inb>:
{
8010668b:	55                   	push   %ebp
8010668c:	89 e5                	mov    %esp,%ebp
8010668e:	83 ec 14             	sub    $0x14,%esp
80106691:	8b 45 08             	mov    0x8(%ebp),%eax
80106694:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80106698:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
8010669c:	89 c2                	mov    %eax,%edx
8010669e:	ec                   	in     (%dx),%al
8010669f:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
801066a2:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
801066a6:	c9                   	leave
801066a7:	c3                   	ret

801066a8 <outb>:
{
801066a8:	55                   	push   %ebp
801066a9:	89 e5                	mov    %esp,%ebp
801066ab:	83 ec 08             	sub    $0x8,%esp
801066ae:	8b 55 08             	mov    0x8(%ebp),%edx
801066b1:	8b 45 0c             	mov    0xc(%ebp),%eax
801066b4:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
801066b8:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801066bb:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801066bf:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801066c3:	ee                   	out    %al,(%dx)
}
801066c4:	90                   	nop
801066c5:	c9                   	leave
801066c6:	c3                   	ret

801066c7 <uartinit>:

static int uart;    // is there a uart?

void
uartinit(void)
{
801066c7:	55                   	push   %ebp
801066c8:	89 e5                	mov    %esp,%ebp
801066ca:	83 ec 18             	sub    $0x18,%esp
  char *p;

  // Turn off the FIFO
  outb(COM1+2, 0);
801066cd:	6a 00                	push   $0x0
801066cf:	68 fa 03 00 00       	push   $0x3fa
801066d4:	e8 cf ff ff ff       	call   801066a8 <outb>
801066d9:	83 c4 08             	add    $0x8,%esp

  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
801066dc:	68 80 00 00 00       	push   $0x80
801066e1:	68 fb 03 00 00       	push   $0x3fb
801066e6:	e8 bd ff ff ff       	call   801066a8 <outb>
801066eb:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
801066ee:	6a 0c                	push   $0xc
801066f0:	68 f8 03 00 00       	push   $0x3f8
801066f5:	e8 ae ff ff ff       	call   801066a8 <outb>
801066fa:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
801066fd:	6a 00                	push   $0x0
801066ff:	68 f9 03 00 00       	push   $0x3f9
80106704:	e8 9f ff ff ff       	call   801066a8 <outb>
80106709:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
8010670c:	6a 03                	push   $0x3
8010670e:	68 fb 03 00 00       	push   $0x3fb
80106713:	e8 90 ff ff ff       	call   801066a8 <outb>
80106718:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
8010671b:	6a 00                	push   $0x0
8010671d:	68 fc 03 00 00       	push   $0x3fc
80106722:	e8 81 ff ff ff       	call   801066a8 <outb>
80106727:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0x01);    // Enable receive interrupts.
8010672a:	6a 01                	push   $0x1
8010672c:	68 f9 03 00 00       	push   $0x3f9
80106731:	e8 72 ff ff ff       	call   801066a8 <outb>
80106736:	83 c4 08             	add    $0x8,%esp

  // If status is 0xFF, no serial port.
  if(inb(COM1+5) == 0xFF)
80106739:	68 fd 03 00 00       	push   $0x3fd
8010673e:	e8 48 ff ff ff       	call   8010668b <inb>
80106743:	83 c4 04             	add    $0x4,%esp
80106746:	3c ff                	cmp    $0xff,%al
80106748:	74 61                	je     801067ab <uartinit+0xe4>
    return;
  uart = 1;
8010674a:	c7 05 b8 9a 11 80 01 	movl   $0x1,0x80119ab8
80106751:	00 00 00 

  // Acknowledge pre-existing interrupt conditions;
  // enable interrupts.
  inb(COM1+2);
80106754:	68 fa 03 00 00       	push   $0x3fa
80106759:	e8 2d ff ff ff       	call   8010668b <inb>
8010675e:	83 c4 04             	add    $0x4,%esp
  inb(COM1+0);
80106761:	68 f8 03 00 00       	push   $0x3f8
80106766:	e8 20 ff ff ff       	call   8010668b <inb>
8010676b:	83 c4 04             	add    $0x4,%esp
  ioapicenable(IRQ_COM1, 0);
8010676e:	83 ec 08             	sub    $0x8,%esp
80106771:	6a 00                	push   $0x0
80106773:	6a 04                	push   $0x4
80106775:	e8 80 c3 ff ff       	call   80102afa <ioapicenable>
8010677a:	83 c4 10             	add    $0x10,%esp

  // Announce that we're here.
  for(p="xv6...\n"; *p; p++)
8010677d:	c7 45 f4 88 a9 10 80 	movl   $0x8010a988,-0xc(%ebp)
80106784:	eb 19                	jmp    8010679f <uartinit+0xd8>
    uartputc(*p);
80106786:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106789:	0f b6 00             	movzbl (%eax),%eax
8010678c:	0f be c0             	movsbl %al,%eax
8010678f:	83 ec 0c             	sub    $0xc,%esp
80106792:	50                   	push   %eax
80106793:	e8 16 00 00 00       	call   801067ae <uartputc>
80106798:	83 c4 10             	add    $0x10,%esp
  for(p="xv6...\n"; *p; p++)
8010679b:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010679f:	8b 45 f4             	mov    -0xc(%ebp),%eax
801067a2:	0f b6 00             	movzbl (%eax),%eax
801067a5:	84 c0                	test   %al,%al
801067a7:	75 dd                	jne    80106786 <uartinit+0xbf>
801067a9:	eb 01                	jmp    801067ac <uartinit+0xe5>
    return;
801067ab:	90                   	nop
}
801067ac:	c9                   	leave
801067ad:	c3                   	ret

801067ae <uartputc>:

void
uartputc(int c)
{
801067ae:	55                   	push   %ebp
801067af:	89 e5                	mov    %esp,%ebp
801067b1:	83 ec 18             	sub    $0x18,%esp
  int i;

  if(!uart)
801067b4:	a1 b8 9a 11 80       	mov    0x80119ab8,%eax
801067b9:	85 c0                	test   %eax,%eax
801067bb:	74 53                	je     80106810 <uartputc+0x62>
    return;
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
801067bd:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801067c4:	eb 11                	jmp    801067d7 <uartputc+0x29>
    microdelay(10);
801067c6:	83 ec 0c             	sub    $0xc,%esp
801067c9:	6a 0a                	push   $0xa
801067cb:	e8 2d c8 ff ff       	call   80102ffd <microdelay>
801067d0:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
801067d3:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801067d7:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
801067db:	7f 1a                	jg     801067f7 <uartputc+0x49>
801067dd:	83 ec 0c             	sub    $0xc,%esp
801067e0:	68 fd 03 00 00       	push   $0x3fd
801067e5:	e8 a1 fe ff ff       	call   8010668b <inb>
801067ea:	83 c4 10             	add    $0x10,%esp
801067ed:	0f b6 c0             	movzbl %al,%eax
801067f0:	83 e0 20             	and    $0x20,%eax
801067f3:	85 c0                	test   %eax,%eax
801067f5:	74 cf                	je     801067c6 <uartputc+0x18>
  outb(COM1+0, c);
801067f7:	8b 45 08             	mov    0x8(%ebp),%eax
801067fa:	0f b6 c0             	movzbl %al,%eax
801067fd:	83 ec 08             	sub    $0x8,%esp
80106800:	50                   	push   %eax
80106801:	68 f8 03 00 00       	push   $0x3f8
80106806:	e8 9d fe ff ff       	call   801066a8 <outb>
8010680b:	83 c4 10             	add    $0x10,%esp
8010680e:	eb 01                	jmp    80106811 <uartputc+0x63>
    return;
80106810:	90                   	nop
}
80106811:	c9                   	leave
80106812:	c3                   	ret

80106813 <uartgetc>:

static int
uartgetc(void)
{
80106813:	55                   	push   %ebp
80106814:	89 e5                	mov    %esp,%ebp
  if(!uart)
80106816:	a1 b8 9a 11 80       	mov    0x80119ab8,%eax
8010681b:	85 c0                	test   %eax,%eax
8010681d:	75 07                	jne    80106826 <uartgetc+0x13>
    return -1;
8010681f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106824:	eb 2e                	jmp    80106854 <uartgetc+0x41>
  if(!(inb(COM1+5) & 0x01))
80106826:	68 fd 03 00 00       	push   $0x3fd
8010682b:	e8 5b fe ff ff       	call   8010668b <inb>
80106830:	83 c4 04             	add    $0x4,%esp
80106833:	0f b6 c0             	movzbl %al,%eax
80106836:	83 e0 01             	and    $0x1,%eax
80106839:	85 c0                	test   %eax,%eax
8010683b:	75 07                	jne    80106844 <uartgetc+0x31>
    return -1;
8010683d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106842:	eb 10                	jmp    80106854 <uartgetc+0x41>
  return inb(COM1+0);
80106844:	68 f8 03 00 00       	push   $0x3f8
80106849:	e8 3d fe ff ff       	call   8010668b <inb>
8010684e:	83 c4 04             	add    $0x4,%esp
80106851:	0f b6 c0             	movzbl %al,%eax
}
80106854:	c9                   	leave
80106855:	c3                   	ret

80106856 <uartintr>:

void
uartintr(void)
{
80106856:	55                   	push   %ebp
80106857:	89 e5                	mov    %esp,%ebp
80106859:	83 ec 08             	sub    $0x8,%esp
  consoleintr(uartgetc);
8010685c:	83 ec 0c             	sub    $0xc,%esp
8010685f:	68 13 68 10 80       	push   $0x80106813
80106864:	e8 6d 9f ff ff       	call   801007d6 <consoleintr>
80106869:	83 c4 10             	add    $0x10,%esp
}
8010686c:	90                   	nop
8010686d:	c9                   	leave
8010686e:	c3                   	ret

8010686f <vector0>:
# generated by vectors.pl - do not edit
# handlers
.globl alltraps
.globl vector0
vector0:
  pushl $0
8010686f:	6a 00                	push   $0x0
  pushl $0
80106871:	6a 00                	push   $0x0
  jmp alltraps
80106873:	e9 77 f9 ff ff       	jmp    801061ef <alltraps>

80106878 <vector1>:
.globl vector1
vector1:
  pushl $0
80106878:	6a 00                	push   $0x0
  pushl $1
8010687a:	6a 01                	push   $0x1
  jmp alltraps
8010687c:	e9 6e f9 ff ff       	jmp    801061ef <alltraps>

80106881 <vector2>:
.globl vector2
vector2:
  pushl $0
80106881:	6a 00                	push   $0x0
  pushl $2
80106883:	6a 02                	push   $0x2
  jmp alltraps
80106885:	e9 65 f9 ff ff       	jmp    801061ef <alltraps>

8010688a <vector3>:
.globl vector3
vector3:
  pushl $0
8010688a:	6a 00                	push   $0x0
  pushl $3
8010688c:	6a 03                	push   $0x3
  jmp alltraps
8010688e:	e9 5c f9 ff ff       	jmp    801061ef <alltraps>

80106893 <vector4>:
.globl vector4
vector4:
  pushl $0
80106893:	6a 00                	push   $0x0
  pushl $4
80106895:	6a 04                	push   $0x4
  jmp alltraps
80106897:	e9 53 f9 ff ff       	jmp    801061ef <alltraps>

8010689c <vector5>:
.globl vector5
vector5:
  pushl $0
8010689c:	6a 00                	push   $0x0
  pushl $5
8010689e:	6a 05                	push   $0x5
  jmp alltraps
801068a0:	e9 4a f9 ff ff       	jmp    801061ef <alltraps>

801068a5 <vector6>:
.globl vector6
vector6:
  pushl $0
801068a5:	6a 00                	push   $0x0
  pushl $6
801068a7:	6a 06                	push   $0x6
  jmp alltraps
801068a9:	e9 41 f9 ff ff       	jmp    801061ef <alltraps>

801068ae <vector7>:
.globl vector7
vector7:
  pushl $0
801068ae:	6a 00                	push   $0x0
  pushl $7
801068b0:	6a 07                	push   $0x7
  jmp alltraps
801068b2:	e9 38 f9 ff ff       	jmp    801061ef <alltraps>

801068b7 <vector8>:
.globl vector8
vector8:
  pushl $8
801068b7:	6a 08                	push   $0x8
  jmp alltraps
801068b9:	e9 31 f9 ff ff       	jmp    801061ef <alltraps>

801068be <vector9>:
.globl vector9
vector9:
  pushl $0
801068be:	6a 00                	push   $0x0
  pushl $9
801068c0:	6a 09                	push   $0x9
  jmp alltraps
801068c2:	e9 28 f9 ff ff       	jmp    801061ef <alltraps>

801068c7 <vector10>:
.globl vector10
vector10:
  pushl $10
801068c7:	6a 0a                	push   $0xa
  jmp alltraps
801068c9:	e9 21 f9 ff ff       	jmp    801061ef <alltraps>

801068ce <vector11>:
.globl vector11
vector11:
  pushl $11
801068ce:	6a 0b                	push   $0xb
  jmp alltraps
801068d0:	e9 1a f9 ff ff       	jmp    801061ef <alltraps>

801068d5 <vector12>:
.globl vector12
vector12:
  pushl $12
801068d5:	6a 0c                	push   $0xc
  jmp alltraps
801068d7:	e9 13 f9 ff ff       	jmp    801061ef <alltraps>

801068dc <vector13>:
.globl vector13
vector13:
  pushl $13
801068dc:	6a 0d                	push   $0xd
  jmp alltraps
801068de:	e9 0c f9 ff ff       	jmp    801061ef <alltraps>

801068e3 <vector14>:
.globl vector14
vector14:
  pushl $14
801068e3:	6a 0e                	push   $0xe
  jmp alltraps
801068e5:	e9 05 f9 ff ff       	jmp    801061ef <alltraps>

801068ea <vector15>:
.globl vector15
vector15:
  pushl $0
801068ea:	6a 00                	push   $0x0
  pushl $15
801068ec:	6a 0f                	push   $0xf
  jmp alltraps
801068ee:	e9 fc f8 ff ff       	jmp    801061ef <alltraps>

801068f3 <vector16>:
.globl vector16
vector16:
  pushl $0
801068f3:	6a 00                	push   $0x0
  pushl $16
801068f5:	6a 10                	push   $0x10
  jmp alltraps
801068f7:	e9 f3 f8 ff ff       	jmp    801061ef <alltraps>

801068fc <vector17>:
.globl vector17
vector17:
  pushl $17
801068fc:	6a 11                	push   $0x11
  jmp alltraps
801068fe:	e9 ec f8 ff ff       	jmp    801061ef <alltraps>

80106903 <vector18>:
.globl vector18
vector18:
  pushl $0
80106903:	6a 00                	push   $0x0
  pushl $18
80106905:	6a 12                	push   $0x12
  jmp alltraps
80106907:	e9 e3 f8 ff ff       	jmp    801061ef <alltraps>

8010690c <vector19>:
.globl vector19
vector19:
  pushl $0
8010690c:	6a 00                	push   $0x0
  pushl $19
8010690e:	6a 13                	push   $0x13
  jmp alltraps
80106910:	e9 da f8 ff ff       	jmp    801061ef <alltraps>

80106915 <vector20>:
.globl vector20
vector20:
  pushl $0
80106915:	6a 00                	push   $0x0
  pushl $20
80106917:	6a 14                	push   $0x14
  jmp alltraps
80106919:	e9 d1 f8 ff ff       	jmp    801061ef <alltraps>

8010691e <vector21>:
.globl vector21
vector21:
  pushl $0
8010691e:	6a 00                	push   $0x0
  pushl $21
80106920:	6a 15                	push   $0x15
  jmp alltraps
80106922:	e9 c8 f8 ff ff       	jmp    801061ef <alltraps>

80106927 <vector22>:
.globl vector22
vector22:
  pushl $0
80106927:	6a 00                	push   $0x0
  pushl $22
80106929:	6a 16                	push   $0x16
  jmp alltraps
8010692b:	e9 bf f8 ff ff       	jmp    801061ef <alltraps>

80106930 <vector23>:
.globl vector23
vector23:
  pushl $0
80106930:	6a 00                	push   $0x0
  pushl $23
80106932:	6a 17                	push   $0x17
  jmp alltraps
80106934:	e9 b6 f8 ff ff       	jmp    801061ef <alltraps>

80106939 <vector24>:
.globl vector24
vector24:
  pushl $0
80106939:	6a 00                	push   $0x0
  pushl $24
8010693b:	6a 18                	push   $0x18
  jmp alltraps
8010693d:	e9 ad f8 ff ff       	jmp    801061ef <alltraps>

80106942 <vector25>:
.globl vector25
vector25:
  pushl $0
80106942:	6a 00                	push   $0x0
  pushl $25
80106944:	6a 19                	push   $0x19
  jmp alltraps
80106946:	e9 a4 f8 ff ff       	jmp    801061ef <alltraps>

8010694b <vector26>:
.globl vector26
vector26:
  pushl $0
8010694b:	6a 00                	push   $0x0
  pushl $26
8010694d:	6a 1a                	push   $0x1a
  jmp alltraps
8010694f:	e9 9b f8 ff ff       	jmp    801061ef <alltraps>

80106954 <vector27>:
.globl vector27
vector27:
  pushl $0
80106954:	6a 00                	push   $0x0
  pushl $27
80106956:	6a 1b                	push   $0x1b
  jmp alltraps
80106958:	e9 92 f8 ff ff       	jmp    801061ef <alltraps>

8010695d <vector28>:
.globl vector28
vector28:
  pushl $0
8010695d:	6a 00                	push   $0x0
  pushl $28
8010695f:	6a 1c                	push   $0x1c
  jmp alltraps
80106961:	e9 89 f8 ff ff       	jmp    801061ef <alltraps>

80106966 <vector29>:
.globl vector29
vector29:
  pushl $0
80106966:	6a 00                	push   $0x0
  pushl $29
80106968:	6a 1d                	push   $0x1d
  jmp alltraps
8010696a:	e9 80 f8 ff ff       	jmp    801061ef <alltraps>

8010696f <vector30>:
.globl vector30
vector30:
  pushl $0
8010696f:	6a 00                	push   $0x0
  pushl $30
80106971:	6a 1e                	push   $0x1e
  jmp alltraps
80106973:	e9 77 f8 ff ff       	jmp    801061ef <alltraps>

80106978 <vector31>:
.globl vector31
vector31:
  pushl $0
80106978:	6a 00                	push   $0x0
  pushl $31
8010697a:	6a 1f                	push   $0x1f
  jmp alltraps
8010697c:	e9 6e f8 ff ff       	jmp    801061ef <alltraps>

80106981 <vector32>:
.globl vector32
vector32:
  pushl $0
80106981:	6a 00                	push   $0x0
  pushl $32
80106983:	6a 20                	push   $0x20
  jmp alltraps
80106985:	e9 65 f8 ff ff       	jmp    801061ef <alltraps>

8010698a <vector33>:
.globl vector33
vector33:
  pushl $0
8010698a:	6a 00                	push   $0x0
  pushl $33
8010698c:	6a 21                	push   $0x21
  jmp alltraps
8010698e:	e9 5c f8 ff ff       	jmp    801061ef <alltraps>

80106993 <vector34>:
.globl vector34
vector34:
  pushl $0
80106993:	6a 00                	push   $0x0
  pushl $34
80106995:	6a 22                	push   $0x22
  jmp alltraps
80106997:	e9 53 f8 ff ff       	jmp    801061ef <alltraps>

8010699c <vector35>:
.globl vector35
vector35:
  pushl $0
8010699c:	6a 00                	push   $0x0
  pushl $35
8010699e:	6a 23                	push   $0x23
  jmp alltraps
801069a0:	e9 4a f8 ff ff       	jmp    801061ef <alltraps>

801069a5 <vector36>:
.globl vector36
vector36:
  pushl $0
801069a5:	6a 00                	push   $0x0
  pushl $36
801069a7:	6a 24                	push   $0x24
  jmp alltraps
801069a9:	e9 41 f8 ff ff       	jmp    801061ef <alltraps>

801069ae <vector37>:
.globl vector37
vector37:
  pushl $0
801069ae:	6a 00                	push   $0x0
  pushl $37
801069b0:	6a 25                	push   $0x25
  jmp alltraps
801069b2:	e9 38 f8 ff ff       	jmp    801061ef <alltraps>

801069b7 <vector38>:
.globl vector38
vector38:
  pushl $0
801069b7:	6a 00                	push   $0x0
  pushl $38
801069b9:	6a 26                	push   $0x26
  jmp alltraps
801069bb:	e9 2f f8 ff ff       	jmp    801061ef <alltraps>

801069c0 <vector39>:
.globl vector39
vector39:
  pushl $0
801069c0:	6a 00                	push   $0x0
  pushl $39
801069c2:	6a 27                	push   $0x27
  jmp alltraps
801069c4:	e9 26 f8 ff ff       	jmp    801061ef <alltraps>

801069c9 <vector40>:
.globl vector40
vector40:
  pushl $0
801069c9:	6a 00                	push   $0x0
  pushl $40
801069cb:	6a 28                	push   $0x28
  jmp alltraps
801069cd:	e9 1d f8 ff ff       	jmp    801061ef <alltraps>

801069d2 <vector41>:
.globl vector41
vector41:
  pushl $0
801069d2:	6a 00                	push   $0x0
  pushl $41
801069d4:	6a 29                	push   $0x29
  jmp alltraps
801069d6:	e9 14 f8 ff ff       	jmp    801061ef <alltraps>

801069db <vector42>:
.globl vector42
vector42:
  pushl $0
801069db:	6a 00                	push   $0x0
  pushl $42
801069dd:	6a 2a                	push   $0x2a
  jmp alltraps
801069df:	e9 0b f8 ff ff       	jmp    801061ef <alltraps>

801069e4 <vector43>:
.globl vector43
vector43:
  pushl $0
801069e4:	6a 00                	push   $0x0
  pushl $43
801069e6:	6a 2b                	push   $0x2b
  jmp alltraps
801069e8:	e9 02 f8 ff ff       	jmp    801061ef <alltraps>

801069ed <vector44>:
.globl vector44
vector44:
  pushl $0
801069ed:	6a 00                	push   $0x0
  pushl $44
801069ef:	6a 2c                	push   $0x2c
  jmp alltraps
801069f1:	e9 f9 f7 ff ff       	jmp    801061ef <alltraps>

801069f6 <vector45>:
.globl vector45
vector45:
  pushl $0
801069f6:	6a 00                	push   $0x0
  pushl $45
801069f8:	6a 2d                	push   $0x2d
  jmp alltraps
801069fa:	e9 f0 f7 ff ff       	jmp    801061ef <alltraps>

801069ff <vector46>:
.globl vector46
vector46:
  pushl $0
801069ff:	6a 00                	push   $0x0
  pushl $46
80106a01:	6a 2e                	push   $0x2e
  jmp alltraps
80106a03:	e9 e7 f7 ff ff       	jmp    801061ef <alltraps>

80106a08 <vector47>:
.globl vector47
vector47:
  pushl $0
80106a08:	6a 00                	push   $0x0
  pushl $47
80106a0a:	6a 2f                	push   $0x2f
  jmp alltraps
80106a0c:	e9 de f7 ff ff       	jmp    801061ef <alltraps>

80106a11 <vector48>:
.globl vector48
vector48:
  pushl $0
80106a11:	6a 00                	push   $0x0
  pushl $48
80106a13:	6a 30                	push   $0x30
  jmp alltraps
80106a15:	e9 d5 f7 ff ff       	jmp    801061ef <alltraps>

80106a1a <vector49>:
.globl vector49
vector49:
  pushl $0
80106a1a:	6a 00                	push   $0x0
  pushl $49
80106a1c:	6a 31                	push   $0x31
  jmp alltraps
80106a1e:	e9 cc f7 ff ff       	jmp    801061ef <alltraps>

80106a23 <vector50>:
.globl vector50
vector50:
  pushl $0
80106a23:	6a 00                	push   $0x0
  pushl $50
80106a25:	6a 32                	push   $0x32
  jmp alltraps
80106a27:	e9 c3 f7 ff ff       	jmp    801061ef <alltraps>

80106a2c <vector51>:
.globl vector51
vector51:
  pushl $0
80106a2c:	6a 00                	push   $0x0
  pushl $51
80106a2e:	6a 33                	push   $0x33
  jmp alltraps
80106a30:	e9 ba f7 ff ff       	jmp    801061ef <alltraps>

80106a35 <vector52>:
.globl vector52
vector52:
  pushl $0
80106a35:	6a 00                	push   $0x0
  pushl $52
80106a37:	6a 34                	push   $0x34
  jmp alltraps
80106a39:	e9 b1 f7 ff ff       	jmp    801061ef <alltraps>

80106a3e <vector53>:
.globl vector53
vector53:
  pushl $0
80106a3e:	6a 00                	push   $0x0
  pushl $53
80106a40:	6a 35                	push   $0x35
  jmp alltraps
80106a42:	e9 a8 f7 ff ff       	jmp    801061ef <alltraps>

80106a47 <vector54>:
.globl vector54
vector54:
  pushl $0
80106a47:	6a 00                	push   $0x0
  pushl $54
80106a49:	6a 36                	push   $0x36
  jmp alltraps
80106a4b:	e9 9f f7 ff ff       	jmp    801061ef <alltraps>

80106a50 <vector55>:
.globl vector55
vector55:
  pushl $0
80106a50:	6a 00                	push   $0x0
  pushl $55
80106a52:	6a 37                	push   $0x37
  jmp alltraps
80106a54:	e9 96 f7 ff ff       	jmp    801061ef <alltraps>

80106a59 <vector56>:
.globl vector56
vector56:
  pushl $0
80106a59:	6a 00                	push   $0x0
  pushl $56
80106a5b:	6a 38                	push   $0x38
  jmp alltraps
80106a5d:	e9 8d f7 ff ff       	jmp    801061ef <alltraps>

80106a62 <vector57>:
.globl vector57
vector57:
  pushl $0
80106a62:	6a 00                	push   $0x0
  pushl $57
80106a64:	6a 39                	push   $0x39
  jmp alltraps
80106a66:	e9 84 f7 ff ff       	jmp    801061ef <alltraps>

80106a6b <vector58>:
.globl vector58
vector58:
  pushl $0
80106a6b:	6a 00                	push   $0x0
  pushl $58
80106a6d:	6a 3a                	push   $0x3a
  jmp alltraps
80106a6f:	e9 7b f7 ff ff       	jmp    801061ef <alltraps>

80106a74 <vector59>:
.globl vector59
vector59:
  pushl $0
80106a74:	6a 00                	push   $0x0
  pushl $59
80106a76:	6a 3b                	push   $0x3b
  jmp alltraps
80106a78:	e9 72 f7 ff ff       	jmp    801061ef <alltraps>

80106a7d <vector60>:
.globl vector60
vector60:
  pushl $0
80106a7d:	6a 00                	push   $0x0
  pushl $60
80106a7f:	6a 3c                	push   $0x3c
  jmp alltraps
80106a81:	e9 69 f7 ff ff       	jmp    801061ef <alltraps>

80106a86 <vector61>:
.globl vector61
vector61:
  pushl $0
80106a86:	6a 00                	push   $0x0
  pushl $61
80106a88:	6a 3d                	push   $0x3d
  jmp alltraps
80106a8a:	e9 60 f7 ff ff       	jmp    801061ef <alltraps>

80106a8f <vector62>:
.globl vector62
vector62:
  pushl $0
80106a8f:	6a 00                	push   $0x0
  pushl $62
80106a91:	6a 3e                	push   $0x3e
  jmp alltraps
80106a93:	e9 57 f7 ff ff       	jmp    801061ef <alltraps>

80106a98 <vector63>:
.globl vector63
vector63:
  pushl $0
80106a98:	6a 00                	push   $0x0
  pushl $63
80106a9a:	6a 3f                	push   $0x3f
  jmp alltraps
80106a9c:	e9 4e f7 ff ff       	jmp    801061ef <alltraps>

80106aa1 <vector64>:
.globl vector64
vector64:
  pushl $0
80106aa1:	6a 00                	push   $0x0
  pushl $64
80106aa3:	6a 40                	push   $0x40
  jmp alltraps
80106aa5:	e9 45 f7 ff ff       	jmp    801061ef <alltraps>

80106aaa <vector65>:
.globl vector65
vector65:
  pushl $0
80106aaa:	6a 00                	push   $0x0
  pushl $65
80106aac:	6a 41                	push   $0x41
  jmp alltraps
80106aae:	e9 3c f7 ff ff       	jmp    801061ef <alltraps>

80106ab3 <vector66>:
.globl vector66
vector66:
  pushl $0
80106ab3:	6a 00                	push   $0x0
  pushl $66
80106ab5:	6a 42                	push   $0x42
  jmp alltraps
80106ab7:	e9 33 f7 ff ff       	jmp    801061ef <alltraps>

80106abc <vector67>:
.globl vector67
vector67:
  pushl $0
80106abc:	6a 00                	push   $0x0
  pushl $67
80106abe:	6a 43                	push   $0x43
  jmp alltraps
80106ac0:	e9 2a f7 ff ff       	jmp    801061ef <alltraps>

80106ac5 <vector68>:
.globl vector68
vector68:
  pushl $0
80106ac5:	6a 00                	push   $0x0
  pushl $68
80106ac7:	6a 44                	push   $0x44
  jmp alltraps
80106ac9:	e9 21 f7 ff ff       	jmp    801061ef <alltraps>

80106ace <vector69>:
.globl vector69
vector69:
  pushl $0
80106ace:	6a 00                	push   $0x0
  pushl $69
80106ad0:	6a 45                	push   $0x45
  jmp alltraps
80106ad2:	e9 18 f7 ff ff       	jmp    801061ef <alltraps>

80106ad7 <vector70>:
.globl vector70
vector70:
  pushl $0
80106ad7:	6a 00                	push   $0x0
  pushl $70
80106ad9:	6a 46                	push   $0x46
  jmp alltraps
80106adb:	e9 0f f7 ff ff       	jmp    801061ef <alltraps>

80106ae0 <vector71>:
.globl vector71
vector71:
  pushl $0
80106ae0:	6a 00                	push   $0x0
  pushl $71
80106ae2:	6a 47                	push   $0x47
  jmp alltraps
80106ae4:	e9 06 f7 ff ff       	jmp    801061ef <alltraps>

80106ae9 <vector72>:
.globl vector72
vector72:
  pushl $0
80106ae9:	6a 00                	push   $0x0
  pushl $72
80106aeb:	6a 48                	push   $0x48
  jmp alltraps
80106aed:	e9 fd f6 ff ff       	jmp    801061ef <alltraps>

80106af2 <vector73>:
.globl vector73
vector73:
  pushl $0
80106af2:	6a 00                	push   $0x0
  pushl $73
80106af4:	6a 49                	push   $0x49
  jmp alltraps
80106af6:	e9 f4 f6 ff ff       	jmp    801061ef <alltraps>

80106afb <vector74>:
.globl vector74
vector74:
  pushl $0
80106afb:	6a 00                	push   $0x0
  pushl $74
80106afd:	6a 4a                	push   $0x4a
  jmp alltraps
80106aff:	e9 eb f6 ff ff       	jmp    801061ef <alltraps>

80106b04 <vector75>:
.globl vector75
vector75:
  pushl $0
80106b04:	6a 00                	push   $0x0
  pushl $75
80106b06:	6a 4b                	push   $0x4b
  jmp alltraps
80106b08:	e9 e2 f6 ff ff       	jmp    801061ef <alltraps>

80106b0d <vector76>:
.globl vector76
vector76:
  pushl $0
80106b0d:	6a 00                	push   $0x0
  pushl $76
80106b0f:	6a 4c                	push   $0x4c
  jmp alltraps
80106b11:	e9 d9 f6 ff ff       	jmp    801061ef <alltraps>

80106b16 <vector77>:
.globl vector77
vector77:
  pushl $0
80106b16:	6a 00                	push   $0x0
  pushl $77
80106b18:	6a 4d                	push   $0x4d
  jmp alltraps
80106b1a:	e9 d0 f6 ff ff       	jmp    801061ef <alltraps>

80106b1f <vector78>:
.globl vector78
vector78:
  pushl $0
80106b1f:	6a 00                	push   $0x0
  pushl $78
80106b21:	6a 4e                	push   $0x4e
  jmp alltraps
80106b23:	e9 c7 f6 ff ff       	jmp    801061ef <alltraps>

80106b28 <vector79>:
.globl vector79
vector79:
  pushl $0
80106b28:	6a 00                	push   $0x0
  pushl $79
80106b2a:	6a 4f                	push   $0x4f
  jmp alltraps
80106b2c:	e9 be f6 ff ff       	jmp    801061ef <alltraps>

80106b31 <vector80>:
.globl vector80
vector80:
  pushl $0
80106b31:	6a 00                	push   $0x0
  pushl $80
80106b33:	6a 50                	push   $0x50
  jmp alltraps
80106b35:	e9 b5 f6 ff ff       	jmp    801061ef <alltraps>

80106b3a <vector81>:
.globl vector81
vector81:
  pushl $0
80106b3a:	6a 00                	push   $0x0
  pushl $81
80106b3c:	6a 51                	push   $0x51
  jmp alltraps
80106b3e:	e9 ac f6 ff ff       	jmp    801061ef <alltraps>

80106b43 <vector82>:
.globl vector82
vector82:
  pushl $0
80106b43:	6a 00                	push   $0x0
  pushl $82
80106b45:	6a 52                	push   $0x52
  jmp alltraps
80106b47:	e9 a3 f6 ff ff       	jmp    801061ef <alltraps>

80106b4c <vector83>:
.globl vector83
vector83:
  pushl $0
80106b4c:	6a 00                	push   $0x0
  pushl $83
80106b4e:	6a 53                	push   $0x53
  jmp alltraps
80106b50:	e9 9a f6 ff ff       	jmp    801061ef <alltraps>

80106b55 <vector84>:
.globl vector84
vector84:
  pushl $0
80106b55:	6a 00                	push   $0x0
  pushl $84
80106b57:	6a 54                	push   $0x54
  jmp alltraps
80106b59:	e9 91 f6 ff ff       	jmp    801061ef <alltraps>

80106b5e <vector85>:
.globl vector85
vector85:
  pushl $0
80106b5e:	6a 00                	push   $0x0
  pushl $85
80106b60:	6a 55                	push   $0x55
  jmp alltraps
80106b62:	e9 88 f6 ff ff       	jmp    801061ef <alltraps>

80106b67 <vector86>:
.globl vector86
vector86:
  pushl $0
80106b67:	6a 00                	push   $0x0
  pushl $86
80106b69:	6a 56                	push   $0x56
  jmp alltraps
80106b6b:	e9 7f f6 ff ff       	jmp    801061ef <alltraps>

80106b70 <vector87>:
.globl vector87
vector87:
  pushl $0
80106b70:	6a 00                	push   $0x0
  pushl $87
80106b72:	6a 57                	push   $0x57
  jmp alltraps
80106b74:	e9 76 f6 ff ff       	jmp    801061ef <alltraps>

80106b79 <vector88>:
.globl vector88
vector88:
  pushl $0
80106b79:	6a 00                	push   $0x0
  pushl $88
80106b7b:	6a 58                	push   $0x58
  jmp alltraps
80106b7d:	e9 6d f6 ff ff       	jmp    801061ef <alltraps>

80106b82 <vector89>:
.globl vector89
vector89:
  pushl $0
80106b82:	6a 00                	push   $0x0
  pushl $89
80106b84:	6a 59                	push   $0x59
  jmp alltraps
80106b86:	e9 64 f6 ff ff       	jmp    801061ef <alltraps>

80106b8b <vector90>:
.globl vector90
vector90:
  pushl $0
80106b8b:	6a 00                	push   $0x0
  pushl $90
80106b8d:	6a 5a                	push   $0x5a
  jmp alltraps
80106b8f:	e9 5b f6 ff ff       	jmp    801061ef <alltraps>

80106b94 <vector91>:
.globl vector91
vector91:
  pushl $0
80106b94:	6a 00                	push   $0x0
  pushl $91
80106b96:	6a 5b                	push   $0x5b
  jmp alltraps
80106b98:	e9 52 f6 ff ff       	jmp    801061ef <alltraps>

80106b9d <vector92>:
.globl vector92
vector92:
  pushl $0
80106b9d:	6a 00                	push   $0x0
  pushl $92
80106b9f:	6a 5c                	push   $0x5c
  jmp alltraps
80106ba1:	e9 49 f6 ff ff       	jmp    801061ef <alltraps>

80106ba6 <vector93>:
.globl vector93
vector93:
  pushl $0
80106ba6:	6a 00                	push   $0x0
  pushl $93
80106ba8:	6a 5d                	push   $0x5d
  jmp alltraps
80106baa:	e9 40 f6 ff ff       	jmp    801061ef <alltraps>

80106baf <vector94>:
.globl vector94
vector94:
  pushl $0
80106baf:	6a 00                	push   $0x0
  pushl $94
80106bb1:	6a 5e                	push   $0x5e
  jmp alltraps
80106bb3:	e9 37 f6 ff ff       	jmp    801061ef <alltraps>

80106bb8 <vector95>:
.globl vector95
vector95:
  pushl $0
80106bb8:	6a 00                	push   $0x0
  pushl $95
80106bba:	6a 5f                	push   $0x5f
  jmp alltraps
80106bbc:	e9 2e f6 ff ff       	jmp    801061ef <alltraps>

80106bc1 <vector96>:
.globl vector96
vector96:
  pushl $0
80106bc1:	6a 00                	push   $0x0
  pushl $96
80106bc3:	6a 60                	push   $0x60
  jmp alltraps
80106bc5:	e9 25 f6 ff ff       	jmp    801061ef <alltraps>

80106bca <vector97>:
.globl vector97
vector97:
  pushl $0
80106bca:	6a 00                	push   $0x0
  pushl $97
80106bcc:	6a 61                	push   $0x61
  jmp alltraps
80106bce:	e9 1c f6 ff ff       	jmp    801061ef <alltraps>

80106bd3 <vector98>:
.globl vector98
vector98:
  pushl $0
80106bd3:	6a 00                	push   $0x0
  pushl $98
80106bd5:	6a 62                	push   $0x62
  jmp alltraps
80106bd7:	e9 13 f6 ff ff       	jmp    801061ef <alltraps>

80106bdc <vector99>:
.globl vector99
vector99:
  pushl $0
80106bdc:	6a 00                	push   $0x0
  pushl $99
80106bde:	6a 63                	push   $0x63
  jmp alltraps
80106be0:	e9 0a f6 ff ff       	jmp    801061ef <alltraps>

80106be5 <vector100>:
.globl vector100
vector100:
  pushl $0
80106be5:	6a 00                	push   $0x0
  pushl $100
80106be7:	6a 64                	push   $0x64
  jmp alltraps
80106be9:	e9 01 f6 ff ff       	jmp    801061ef <alltraps>

80106bee <vector101>:
.globl vector101
vector101:
  pushl $0
80106bee:	6a 00                	push   $0x0
  pushl $101
80106bf0:	6a 65                	push   $0x65
  jmp alltraps
80106bf2:	e9 f8 f5 ff ff       	jmp    801061ef <alltraps>

80106bf7 <vector102>:
.globl vector102
vector102:
  pushl $0
80106bf7:	6a 00                	push   $0x0
  pushl $102
80106bf9:	6a 66                	push   $0x66
  jmp alltraps
80106bfb:	e9 ef f5 ff ff       	jmp    801061ef <alltraps>

80106c00 <vector103>:
.globl vector103
vector103:
  pushl $0
80106c00:	6a 00                	push   $0x0
  pushl $103
80106c02:	6a 67                	push   $0x67
  jmp alltraps
80106c04:	e9 e6 f5 ff ff       	jmp    801061ef <alltraps>

80106c09 <vector104>:
.globl vector104
vector104:
  pushl $0
80106c09:	6a 00                	push   $0x0
  pushl $104
80106c0b:	6a 68                	push   $0x68
  jmp alltraps
80106c0d:	e9 dd f5 ff ff       	jmp    801061ef <alltraps>

80106c12 <vector105>:
.globl vector105
vector105:
  pushl $0
80106c12:	6a 00                	push   $0x0
  pushl $105
80106c14:	6a 69                	push   $0x69
  jmp alltraps
80106c16:	e9 d4 f5 ff ff       	jmp    801061ef <alltraps>

80106c1b <vector106>:
.globl vector106
vector106:
  pushl $0
80106c1b:	6a 00                	push   $0x0
  pushl $106
80106c1d:	6a 6a                	push   $0x6a
  jmp alltraps
80106c1f:	e9 cb f5 ff ff       	jmp    801061ef <alltraps>

80106c24 <vector107>:
.globl vector107
vector107:
  pushl $0
80106c24:	6a 00                	push   $0x0
  pushl $107
80106c26:	6a 6b                	push   $0x6b
  jmp alltraps
80106c28:	e9 c2 f5 ff ff       	jmp    801061ef <alltraps>

80106c2d <vector108>:
.globl vector108
vector108:
  pushl $0
80106c2d:	6a 00                	push   $0x0
  pushl $108
80106c2f:	6a 6c                	push   $0x6c
  jmp alltraps
80106c31:	e9 b9 f5 ff ff       	jmp    801061ef <alltraps>

80106c36 <vector109>:
.globl vector109
vector109:
  pushl $0
80106c36:	6a 00                	push   $0x0
  pushl $109
80106c38:	6a 6d                	push   $0x6d
  jmp alltraps
80106c3a:	e9 b0 f5 ff ff       	jmp    801061ef <alltraps>

80106c3f <vector110>:
.globl vector110
vector110:
  pushl $0
80106c3f:	6a 00                	push   $0x0
  pushl $110
80106c41:	6a 6e                	push   $0x6e
  jmp alltraps
80106c43:	e9 a7 f5 ff ff       	jmp    801061ef <alltraps>

80106c48 <vector111>:
.globl vector111
vector111:
  pushl $0
80106c48:	6a 00                	push   $0x0
  pushl $111
80106c4a:	6a 6f                	push   $0x6f
  jmp alltraps
80106c4c:	e9 9e f5 ff ff       	jmp    801061ef <alltraps>

80106c51 <vector112>:
.globl vector112
vector112:
  pushl $0
80106c51:	6a 00                	push   $0x0
  pushl $112
80106c53:	6a 70                	push   $0x70
  jmp alltraps
80106c55:	e9 95 f5 ff ff       	jmp    801061ef <alltraps>

80106c5a <vector113>:
.globl vector113
vector113:
  pushl $0
80106c5a:	6a 00                	push   $0x0
  pushl $113
80106c5c:	6a 71                	push   $0x71
  jmp alltraps
80106c5e:	e9 8c f5 ff ff       	jmp    801061ef <alltraps>

80106c63 <vector114>:
.globl vector114
vector114:
  pushl $0
80106c63:	6a 00                	push   $0x0
  pushl $114
80106c65:	6a 72                	push   $0x72
  jmp alltraps
80106c67:	e9 83 f5 ff ff       	jmp    801061ef <alltraps>

80106c6c <vector115>:
.globl vector115
vector115:
  pushl $0
80106c6c:	6a 00                	push   $0x0
  pushl $115
80106c6e:	6a 73                	push   $0x73
  jmp alltraps
80106c70:	e9 7a f5 ff ff       	jmp    801061ef <alltraps>

80106c75 <vector116>:
.globl vector116
vector116:
  pushl $0
80106c75:	6a 00                	push   $0x0
  pushl $116
80106c77:	6a 74                	push   $0x74
  jmp alltraps
80106c79:	e9 71 f5 ff ff       	jmp    801061ef <alltraps>

80106c7e <vector117>:
.globl vector117
vector117:
  pushl $0
80106c7e:	6a 00                	push   $0x0
  pushl $117
80106c80:	6a 75                	push   $0x75
  jmp alltraps
80106c82:	e9 68 f5 ff ff       	jmp    801061ef <alltraps>

80106c87 <vector118>:
.globl vector118
vector118:
  pushl $0
80106c87:	6a 00                	push   $0x0
  pushl $118
80106c89:	6a 76                	push   $0x76
  jmp alltraps
80106c8b:	e9 5f f5 ff ff       	jmp    801061ef <alltraps>

80106c90 <vector119>:
.globl vector119
vector119:
  pushl $0
80106c90:	6a 00                	push   $0x0
  pushl $119
80106c92:	6a 77                	push   $0x77
  jmp alltraps
80106c94:	e9 56 f5 ff ff       	jmp    801061ef <alltraps>

80106c99 <vector120>:
.globl vector120
vector120:
  pushl $0
80106c99:	6a 00                	push   $0x0
  pushl $120
80106c9b:	6a 78                	push   $0x78
  jmp alltraps
80106c9d:	e9 4d f5 ff ff       	jmp    801061ef <alltraps>

80106ca2 <vector121>:
.globl vector121
vector121:
  pushl $0
80106ca2:	6a 00                	push   $0x0
  pushl $121
80106ca4:	6a 79                	push   $0x79
  jmp alltraps
80106ca6:	e9 44 f5 ff ff       	jmp    801061ef <alltraps>

80106cab <vector122>:
.globl vector122
vector122:
  pushl $0
80106cab:	6a 00                	push   $0x0
  pushl $122
80106cad:	6a 7a                	push   $0x7a
  jmp alltraps
80106caf:	e9 3b f5 ff ff       	jmp    801061ef <alltraps>

80106cb4 <vector123>:
.globl vector123
vector123:
  pushl $0
80106cb4:	6a 00                	push   $0x0
  pushl $123
80106cb6:	6a 7b                	push   $0x7b
  jmp alltraps
80106cb8:	e9 32 f5 ff ff       	jmp    801061ef <alltraps>

80106cbd <vector124>:
.globl vector124
vector124:
  pushl $0
80106cbd:	6a 00                	push   $0x0
  pushl $124
80106cbf:	6a 7c                	push   $0x7c
  jmp alltraps
80106cc1:	e9 29 f5 ff ff       	jmp    801061ef <alltraps>

80106cc6 <vector125>:
.globl vector125
vector125:
  pushl $0
80106cc6:	6a 00                	push   $0x0
  pushl $125
80106cc8:	6a 7d                	push   $0x7d
  jmp alltraps
80106cca:	e9 20 f5 ff ff       	jmp    801061ef <alltraps>

80106ccf <vector126>:
.globl vector126
vector126:
  pushl $0
80106ccf:	6a 00                	push   $0x0
  pushl $126
80106cd1:	6a 7e                	push   $0x7e
  jmp alltraps
80106cd3:	e9 17 f5 ff ff       	jmp    801061ef <alltraps>

80106cd8 <vector127>:
.globl vector127
vector127:
  pushl $0
80106cd8:	6a 00                	push   $0x0
  pushl $127
80106cda:	6a 7f                	push   $0x7f
  jmp alltraps
80106cdc:	e9 0e f5 ff ff       	jmp    801061ef <alltraps>

80106ce1 <vector128>:
.globl vector128
vector128:
  pushl $0
80106ce1:	6a 00                	push   $0x0
  pushl $128
80106ce3:	68 80 00 00 00       	push   $0x80
  jmp alltraps
80106ce8:	e9 02 f5 ff ff       	jmp    801061ef <alltraps>

80106ced <vector129>:
.globl vector129
vector129:
  pushl $0
80106ced:	6a 00                	push   $0x0
  pushl $129
80106cef:	68 81 00 00 00       	push   $0x81
  jmp alltraps
80106cf4:	e9 f6 f4 ff ff       	jmp    801061ef <alltraps>

80106cf9 <vector130>:
.globl vector130
vector130:
  pushl $0
80106cf9:	6a 00                	push   $0x0
  pushl $130
80106cfb:	68 82 00 00 00       	push   $0x82
  jmp alltraps
80106d00:	e9 ea f4 ff ff       	jmp    801061ef <alltraps>

80106d05 <vector131>:
.globl vector131
vector131:
  pushl $0
80106d05:	6a 00                	push   $0x0
  pushl $131
80106d07:	68 83 00 00 00       	push   $0x83
  jmp alltraps
80106d0c:	e9 de f4 ff ff       	jmp    801061ef <alltraps>

80106d11 <vector132>:
.globl vector132
vector132:
  pushl $0
80106d11:	6a 00                	push   $0x0
  pushl $132
80106d13:	68 84 00 00 00       	push   $0x84
  jmp alltraps
80106d18:	e9 d2 f4 ff ff       	jmp    801061ef <alltraps>

80106d1d <vector133>:
.globl vector133
vector133:
  pushl $0
80106d1d:	6a 00                	push   $0x0
  pushl $133
80106d1f:	68 85 00 00 00       	push   $0x85
  jmp alltraps
80106d24:	e9 c6 f4 ff ff       	jmp    801061ef <alltraps>

80106d29 <vector134>:
.globl vector134
vector134:
  pushl $0
80106d29:	6a 00                	push   $0x0
  pushl $134
80106d2b:	68 86 00 00 00       	push   $0x86
  jmp alltraps
80106d30:	e9 ba f4 ff ff       	jmp    801061ef <alltraps>

80106d35 <vector135>:
.globl vector135
vector135:
  pushl $0
80106d35:	6a 00                	push   $0x0
  pushl $135
80106d37:	68 87 00 00 00       	push   $0x87
  jmp alltraps
80106d3c:	e9 ae f4 ff ff       	jmp    801061ef <alltraps>

80106d41 <vector136>:
.globl vector136
vector136:
  pushl $0
80106d41:	6a 00                	push   $0x0
  pushl $136
80106d43:	68 88 00 00 00       	push   $0x88
  jmp alltraps
80106d48:	e9 a2 f4 ff ff       	jmp    801061ef <alltraps>

80106d4d <vector137>:
.globl vector137
vector137:
  pushl $0
80106d4d:	6a 00                	push   $0x0
  pushl $137
80106d4f:	68 89 00 00 00       	push   $0x89
  jmp alltraps
80106d54:	e9 96 f4 ff ff       	jmp    801061ef <alltraps>

80106d59 <vector138>:
.globl vector138
vector138:
  pushl $0
80106d59:	6a 00                	push   $0x0
  pushl $138
80106d5b:	68 8a 00 00 00       	push   $0x8a
  jmp alltraps
80106d60:	e9 8a f4 ff ff       	jmp    801061ef <alltraps>

80106d65 <vector139>:
.globl vector139
vector139:
  pushl $0
80106d65:	6a 00                	push   $0x0
  pushl $139
80106d67:	68 8b 00 00 00       	push   $0x8b
  jmp alltraps
80106d6c:	e9 7e f4 ff ff       	jmp    801061ef <alltraps>

80106d71 <vector140>:
.globl vector140
vector140:
  pushl $0
80106d71:	6a 00                	push   $0x0
  pushl $140
80106d73:	68 8c 00 00 00       	push   $0x8c
  jmp alltraps
80106d78:	e9 72 f4 ff ff       	jmp    801061ef <alltraps>

80106d7d <vector141>:
.globl vector141
vector141:
  pushl $0
80106d7d:	6a 00                	push   $0x0
  pushl $141
80106d7f:	68 8d 00 00 00       	push   $0x8d
  jmp alltraps
80106d84:	e9 66 f4 ff ff       	jmp    801061ef <alltraps>

80106d89 <vector142>:
.globl vector142
vector142:
  pushl $0
80106d89:	6a 00                	push   $0x0
  pushl $142
80106d8b:	68 8e 00 00 00       	push   $0x8e
  jmp alltraps
80106d90:	e9 5a f4 ff ff       	jmp    801061ef <alltraps>

80106d95 <vector143>:
.globl vector143
vector143:
  pushl $0
80106d95:	6a 00                	push   $0x0
  pushl $143
80106d97:	68 8f 00 00 00       	push   $0x8f
  jmp alltraps
80106d9c:	e9 4e f4 ff ff       	jmp    801061ef <alltraps>

80106da1 <vector144>:
.globl vector144
vector144:
  pushl $0
80106da1:	6a 00                	push   $0x0
  pushl $144
80106da3:	68 90 00 00 00       	push   $0x90
  jmp alltraps
80106da8:	e9 42 f4 ff ff       	jmp    801061ef <alltraps>

80106dad <vector145>:
.globl vector145
vector145:
  pushl $0
80106dad:	6a 00                	push   $0x0
  pushl $145
80106daf:	68 91 00 00 00       	push   $0x91
  jmp alltraps
80106db4:	e9 36 f4 ff ff       	jmp    801061ef <alltraps>

80106db9 <vector146>:
.globl vector146
vector146:
  pushl $0
80106db9:	6a 00                	push   $0x0
  pushl $146
80106dbb:	68 92 00 00 00       	push   $0x92
  jmp alltraps
80106dc0:	e9 2a f4 ff ff       	jmp    801061ef <alltraps>

80106dc5 <vector147>:
.globl vector147
vector147:
  pushl $0
80106dc5:	6a 00                	push   $0x0
  pushl $147
80106dc7:	68 93 00 00 00       	push   $0x93
  jmp alltraps
80106dcc:	e9 1e f4 ff ff       	jmp    801061ef <alltraps>

80106dd1 <vector148>:
.globl vector148
vector148:
  pushl $0
80106dd1:	6a 00                	push   $0x0
  pushl $148
80106dd3:	68 94 00 00 00       	push   $0x94
  jmp alltraps
80106dd8:	e9 12 f4 ff ff       	jmp    801061ef <alltraps>

80106ddd <vector149>:
.globl vector149
vector149:
  pushl $0
80106ddd:	6a 00                	push   $0x0
  pushl $149
80106ddf:	68 95 00 00 00       	push   $0x95
  jmp alltraps
80106de4:	e9 06 f4 ff ff       	jmp    801061ef <alltraps>

80106de9 <vector150>:
.globl vector150
vector150:
  pushl $0
80106de9:	6a 00                	push   $0x0
  pushl $150
80106deb:	68 96 00 00 00       	push   $0x96
  jmp alltraps
80106df0:	e9 fa f3 ff ff       	jmp    801061ef <alltraps>

80106df5 <vector151>:
.globl vector151
vector151:
  pushl $0
80106df5:	6a 00                	push   $0x0
  pushl $151
80106df7:	68 97 00 00 00       	push   $0x97
  jmp alltraps
80106dfc:	e9 ee f3 ff ff       	jmp    801061ef <alltraps>

80106e01 <vector152>:
.globl vector152
vector152:
  pushl $0
80106e01:	6a 00                	push   $0x0
  pushl $152
80106e03:	68 98 00 00 00       	push   $0x98
  jmp alltraps
80106e08:	e9 e2 f3 ff ff       	jmp    801061ef <alltraps>

80106e0d <vector153>:
.globl vector153
vector153:
  pushl $0
80106e0d:	6a 00                	push   $0x0
  pushl $153
80106e0f:	68 99 00 00 00       	push   $0x99
  jmp alltraps
80106e14:	e9 d6 f3 ff ff       	jmp    801061ef <alltraps>

80106e19 <vector154>:
.globl vector154
vector154:
  pushl $0
80106e19:	6a 00                	push   $0x0
  pushl $154
80106e1b:	68 9a 00 00 00       	push   $0x9a
  jmp alltraps
80106e20:	e9 ca f3 ff ff       	jmp    801061ef <alltraps>

80106e25 <vector155>:
.globl vector155
vector155:
  pushl $0
80106e25:	6a 00                	push   $0x0
  pushl $155
80106e27:	68 9b 00 00 00       	push   $0x9b
  jmp alltraps
80106e2c:	e9 be f3 ff ff       	jmp    801061ef <alltraps>

80106e31 <vector156>:
.globl vector156
vector156:
  pushl $0
80106e31:	6a 00                	push   $0x0
  pushl $156
80106e33:	68 9c 00 00 00       	push   $0x9c
  jmp alltraps
80106e38:	e9 b2 f3 ff ff       	jmp    801061ef <alltraps>

80106e3d <vector157>:
.globl vector157
vector157:
  pushl $0
80106e3d:	6a 00                	push   $0x0
  pushl $157
80106e3f:	68 9d 00 00 00       	push   $0x9d
  jmp alltraps
80106e44:	e9 a6 f3 ff ff       	jmp    801061ef <alltraps>

80106e49 <vector158>:
.globl vector158
vector158:
  pushl $0
80106e49:	6a 00                	push   $0x0
  pushl $158
80106e4b:	68 9e 00 00 00       	push   $0x9e
  jmp alltraps
80106e50:	e9 9a f3 ff ff       	jmp    801061ef <alltraps>

80106e55 <vector159>:
.globl vector159
vector159:
  pushl $0
80106e55:	6a 00                	push   $0x0
  pushl $159
80106e57:	68 9f 00 00 00       	push   $0x9f
  jmp alltraps
80106e5c:	e9 8e f3 ff ff       	jmp    801061ef <alltraps>

80106e61 <vector160>:
.globl vector160
vector160:
  pushl $0
80106e61:	6a 00                	push   $0x0
  pushl $160
80106e63:	68 a0 00 00 00       	push   $0xa0
  jmp alltraps
80106e68:	e9 82 f3 ff ff       	jmp    801061ef <alltraps>

80106e6d <vector161>:
.globl vector161
vector161:
  pushl $0
80106e6d:	6a 00                	push   $0x0
  pushl $161
80106e6f:	68 a1 00 00 00       	push   $0xa1
  jmp alltraps
80106e74:	e9 76 f3 ff ff       	jmp    801061ef <alltraps>

80106e79 <vector162>:
.globl vector162
vector162:
  pushl $0
80106e79:	6a 00                	push   $0x0
  pushl $162
80106e7b:	68 a2 00 00 00       	push   $0xa2
  jmp alltraps
80106e80:	e9 6a f3 ff ff       	jmp    801061ef <alltraps>

80106e85 <vector163>:
.globl vector163
vector163:
  pushl $0
80106e85:	6a 00                	push   $0x0
  pushl $163
80106e87:	68 a3 00 00 00       	push   $0xa3
  jmp alltraps
80106e8c:	e9 5e f3 ff ff       	jmp    801061ef <alltraps>

80106e91 <vector164>:
.globl vector164
vector164:
  pushl $0
80106e91:	6a 00                	push   $0x0
  pushl $164
80106e93:	68 a4 00 00 00       	push   $0xa4
  jmp alltraps
80106e98:	e9 52 f3 ff ff       	jmp    801061ef <alltraps>

80106e9d <vector165>:
.globl vector165
vector165:
  pushl $0
80106e9d:	6a 00                	push   $0x0
  pushl $165
80106e9f:	68 a5 00 00 00       	push   $0xa5
  jmp alltraps
80106ea4:	e9 46 f3 ff ff       	jmp    801061ef <alltraps>

80106ea9 <vector166>:
.globl vector166
vector166:
  pushl $0
80106ea9:	6a 00                	push   $0x0
  pushl $166
80106eab:	68 a6 00 00 00       	push   $0xa6
  jmp alltraps
80106eb0:	e9 3a f3 ff ff       	jmp    801061ef <alltraps>

80106eb5 <vector167>:
.globl vector167
vector167:
  pushl $0
80106eb5:	6a 00                	push   $0x0
  pushl $167
80106eb7:	68 a7 00 00 00       	push   $0xa7
  jmp alltraps
80106ebc:	e9 2e f3 ff ff       	jmp    801061ef <alltraps>

80106ec1 <vector168>:
.globl vector168
vector168:
  pushl $0
80106ec1:	6a 00                	push   $0x0
  pushl $168
80106ec3:	68 a8 00 00 00       	push   $0xa8
  jmp alltraps
80106ec8:	e9 22 f3 ff ff       	jmp    801061ef <alltraps>

80106ecd <vector169>:
.globl vector169
vector169:
  pushl $0
80106ecd:	6a 00                	push   $0x0
  pushl $169
80106ecf:	68 a9 00 00 00       	push   $0xa9
  jmp alltraps
80106ed4:	e9 16 f3 ff ff       	jmp    801061ef <alltraps>

80106ed9 <vector170>:
.globl vector170
vector170:
  pushl $0
80106ed9:	6a 00                	push   $0x0
  pushl $170
80106edb:	68 aa 00 00 00       	push   $0xaa
  jmp alltraps
80106ee0:	e9 0a f3 ff ff       	jmp    801061ef <alltraps>

80106ee5 <vector171>:
.globl vector171
vector171:
  pushl $0
80106ee5:	6a 00                	push   $0x0
  pushl $171
80106ee7:	68 ab 00 00 00       	push   $0xab
  jmp alltraps
80106eec:	e9 fe f2 ff ff       	jmp    801061ef <alltraps>

80106ef1 <vector172>:
.globl vector172
vector172:
  pushl $0
80106ef1:	6a 00                	push   $0x0
  pushl $172
80106ef3:	68 ac 00 00 00       	push   $0xac
  jmp alltraps
80106ef8:	e9 f2 f2 ff ff       	jmp    801061ef <alltraps>

80106efd <vector173>:
.globl vector173
vector173:
  pushl $0
80106efd:	6a 00                	push   $0x0
  pushl $173
80106eff:	68 ad 00 00 00       	push   $0xad
  jmp alltraps
80106f04:	e9 e6 f2 ff ff       	jmp    801061ef <alltraps>

80106f09 <vector174>:
.globl vector174
vector174:
  pushl $0
80106f09:	6a 00                	push   $0x0
  pushl $174
80106f0b:	68 ae 00 00 00       	push   $0xae
  jmp alltraps
80106f10:	e9 da f2 ff ff       	jmp    801061ef <alltraps>

80106f15 <vector175>:
.globl vector175
vector175:
  pushl $0
80106f15:	6a 00                	push   $0x0
  pushl $175
80106f17:	68 af 00 00 00       	push   $0xaf
  jmp alltraps
80106f1c:	e9 ce f2 ff ff       	jmp    801061ef <alltraps>

80106f21 <vector176>:
.globl vector176
vector176:
  pushl $0
80106f21:	6a 00                	push   $0x0
  pushl $176
80106f23:	68 b0 00 00 00       	push   $0xb0
  jmp alltraps
80106f28:	e9 c2 f2 ff ff       	jmp    801061ef <alltraps>

80106f2d <vector177>:
.globl vector177
vector177:
  pushl $0
80106f2d:	6a 00                	push   $0x0
  pushl $177
80106f2f:	68 b1 00 00 00       	push   $0xb1
  jmp alltraps
80106f34:	e9 b6 f2 ff ff       	jmp    801061ef <alltraps>

80106f39 <vector178>:
.globl vector178
vector178:
  pushl $0
80106f39:	6a 00                	push   $0x0
  pushl $178
80106f3b:	68 b2 00 00 00       	push   $0xb2
  jmp alltraps
80106f40:	e9 aa f2 ff ff       	jmp    801061ef <alltraps>

80106f45 <vector179>:
.globl vector179
vector179:
  pushl $0
80106f45:	6a 00                	push   $0x0
  pushl $179
80106f47:	68 b3 00 00 00       	push   $0xb3
  jmp alltraps
80106f4c:	e9 9e f2 ff ff       	jmp    801061ef <alltraps>

80106f51 <vector180>:
.globl vector180
vector180:
  pushl $0
80106f51:	6a 00                	push   $0x0
  pushl $180
80106f53:	68 b4 00 00 00       	push   $0xb4
  jmp alltraps
80106f58:	e9 92 f2 ff ff       	jmp    801061ef <alltraps>

80106f5d <vector181>:
.globl vector181
vector181:
  pushl $0
80106f5d:	6a 00                	push   $0x0
  pushl $181
80106f5f:	68 b5 00 00 00       	push   $0xb5
  jmp alltraps
80106f64:	e9 86 f2 ff ff       	jmp    801061ef <alltraps>

80106f69 <vector182>:
.globl vector182
vector182:
  pushl $0
80106f69:	6a 00                	push   $0x0
  pushl $182
80106f6b:	68 b6 00 00 00       	push   $0xb6
  jmp alltraps
80106f70:	e9 7a f2 ff ff       	jmp    801061ef <alltraps>

80106f75 <vector183>:
.globl vector183
vector183:
  pushl $0
80106f75:	6a 00                	push   $0x0
  pushl $183
80106f77:	68 b7 00 00 00       	push   $0xb7
  jmp alltraps
80106f7c:	e9 6e f2 ff ff       	jmp    801061ef <alltraps>

80106f81 <vector184>:
.globl vector184
vector184:
  pushl $0
80106f81:	6a 00                	push   $0x0
  pushl $184
80106f83:	68 b8 00 00 00       	push   $0xb8
  jmp alltraps
80106f88:	e9 62 f2 ff ff       	jmp    801061ef <alltraps>

80106f8d <vector185>:
.globl vector185
vector185:
  pushl $0
80106f8d:	6a 00                	push   $0x0
  pushl $185
80106f8f:	68 b9 00 00 00       	push   $0xb9
  jmp alltraps
80106f94:	e9 56 f2 ff ff       	jmp    801061ef <alltraps>

80106f99 <vector186>:
.globl vector186
vector186:
  pushl $0
80106f99:	6a 00                	push   $0x0
  pushl $186
80106f9b:	68 ba 00 00 00       	push   $0xba
  jmp alltraps
80106fa0:	e9 4a f2 ff ff       	jmp    801061ef <alltraps>

80106fa5 <vector187>:
.globl vector187
vector187:
  pushl $0
80106fa5:	6a 00                	push   $0x0
  pushl $187
80106fa7:	68 bb 00 00 00       	push   $0xbb
  jmp alltraps
80106fac:	e9 3e f2 ff ff       	jmp    801061ef <alltraps>

80106fb1 <vector188>:
.globl vector188
vector188:
  pushl $0
80106fb1:	6a 00                	push   $0x0
  pushl $188
80106fb3:	68 bc 00 00 00       	push   $0xbc
  jmp alltraps
80106fb8:	e9 32 f2 ff ff       	jmp    801061ef <alltraps>

80106fbd <vector189>:
.globl vector189
vector189:
  pushl $0
80106fbd:	6a 00                	push   $0x0
  pushl $189
80106fbf:	68 bd 00 00 00       	push   $0xbd
  jmp alltraps
80106fc4:	e9 26 f2 ff ff       	jmp    801061ef <alltraps>

80106fc9 <vector190>:
.globl vector190
vector190:
  pushl $0
80106fc9:	6a 00                	push   $0x0
  pushl $190
80106fcb:	68 be 00 00 00       	push   $0xbe
  jmp alltraps
80106fd0:	e9 1a f2 ff ff       	jmp    801061ef <alltraps>

80106fd5 <vector191>:
.globl vector191
vector191:
  pushl $0
80106fd5:	6a 00                	push   $0x0
  pushl $191
80106fd7:	68 bf 00 00 00       	push   $0xbf
  jmp alltraps
80106fdc:	e9 0e f2 ff ff       	jmp    801061ef <alltraps>

80106fe1 <vector192>:
.globl vector192
vector192:
  pushl $0
80106fe1:	6a 00                	push   $0x0
  pushl $192
80106fe3:	68 c0 00 00 00       	push   $0xc0
  jmp alltraps
80106fe8:	e9 02 f2 ff ff       	jmp    801061ef <alltraps>

80106fed <vector193>:
.globl vector193
vector193:
  pushl $0
80106fed:	6a 00                	push   $0x0
  pushl $193
80106fef:	68 c1 00 00 00       	push   $0xc1
  jmp alltraps
80106ff4:	e9 f6 f1 ff ff       	jmp    801061ef <alltraps>

80106ff9 <vector194>:
.globl vector194
vector194:
  pushl $0
80106ff9:	6a 00                	push   $0x0
  pushl $194
80106ffb:	68 c2 00 00 00       	push   $0xc2
  jmp alltraps
80107000:	e9 ea f1 ff ff       	jmp    801061ef <alltraps>

80107005 <vector195>:
.globl vector195
vector195:
  pushl $0
80107005:	6a 00                	push   $0x0
  pushl $195
80107007:	68 c3 00 00 00       	push   $0xc3
  jmp alltraps
8010700c:	e9 de f1 ff ff       	jmp    801061ef <alltraps>

80107011 <vector196>:
.globl vector196
vector196:
  pushl $0
80107011:	6a 00                	push   $0x0
  pushl $196
80107013:	68 c4 00 00 00       	push   $0xc4
  jmp alltraps
80107018:	e9 d2 f1 ff ff       	jmp    801061ef <alltraps>

8010701d <vector197>:
.globl vector197
vector197:
  pushl $0
8010701d:	6a 00                	push   $0x0
  pushl $197
8010701f:	68 c5 00 00 00       	push   $0xc5
  jmp alltraps
80107024:	e9 c6 f1 ff ff       	jmp    801061ef <alltraps>

80107029 <vector198>:
.globl vector198
vector198:
  pushl $0
80107029:	6a 00                	push   $0x0
  pushl $198
8010702b:	68 c6 00 00 00       	push   $0xc6
  jmp alltraps
80107030:	e9 ba f1 ff ff       	jmp    801061ef <alltraps>

80107035 <vector199>:
.globl vector199
vector199:
  pushl $0
80107035:	6a 00                	push   $0x0
  pushl $199
80107037:	68 c7 00 00 00       	push   $0xc7
  jmp alltraps
8010703c:	e9 ae f1 ff ff       	jmp    801061ef <alltraps>

80107041 <vector200>:
.globl vector200
vector200:
  pushl $0
80107041:	6a 00                	push   $0x0
  pushl $200
80107043:	68 c8 00 00 00       	push   $0xc8
  jmp alltraps
80107048:	e9 a2 f1 ff ff       	jmp    801061ef <alltraps>

8010704d <vector201>:
.globl vector201
vector201:
  pushl $0
8010704d:	6a 00                	push   $0x0
  pushl $201
8010704f:	68 c9 00 00 00       	push   $0xc9
  jmp alltraps
80107054:	e9 96 f1 ff ff       	jmp    801061ef <alltraps>

80107059 <vector202>:
.globl vector202
vector202:
  pushl $0
80107059:	6a 00                	push   $0x0
  pushl $202
8010705b:	68 ca 00 00 00       	push   $0xca
  jmp alltraps
80107060:	e9 8a f1 ff ff       	jmp    801061ef <alltraps>

80107065 <vector203>:
.globl vector203
vector203:
  pushl $0
80107065:	6a 00                	push   $0x0
  pushl $203
80107067:	68 cb 00 00 00       	push   $0xcb
  jmp alltraps
8010706c:	e9 7e f1 ff ff       	jmp    801061ef <alltraps>

80107071 <vector204>:
.globl vector204
vector204:
  pushl $0
80107071:	6a 00                	push   $0x0
  pushl $204
80107073:	68 cc 00 00 00       	push   $0xcc
  jmp alltraps
80107078:	e9 72 f1 ff ff       	jmp    801061ef <alltraps>

8010707d <vector205>:
.globl vector205
vector205:
  pushl $0
8010707d:	6a 00                	push   $0x0
  pushl $205
8010707f:	68 cd 00 00 00       	push   $0xcd
  jmp alltraps
80107084:	e9 66 f1 ff ff       	jmp    801061ef <alltraps>

80107089 <vector206>:
.globl vector206
vector206:
  pushl $0
80107089:	6a 00                	push   $0x0
  pushl $206
8010708b:	68 ce 00 00 00       	push   $0xce
  jmp alltraps
80107090:	e9 5a f1 ff ff       	jmp    801061ef <alltraps>

80107095 <vector207>:
.globl vector207
vector207:
  pushl $0
80107095:	6a 00                	push   $0x0
  pushl $207
80107097:	68 cf 00 00 00       	push   $0xcf
  jmp alltraps
8010709c:	e9 4e f1 ff ff       	jmp    801061ef <alltraps>

801070a1 <vector208>:
.globl vector208
vector208:
  pushl $0
801070a1:	6a 00                	push   $0x0
  pushl $208
801070a3:	68 d0 00 00 00       	push   $0xd0
  jmp alltraps
801070a8:	e9 42 f1 ff ff       	jmp    801061ef <alltraps>

801070ad <vector209>:
.globl vector209
vector209:
  pushl $0
801070ad:	6a 00                	push   $0x0
  pushl $209
801070af:	68 d1 00 00 00       	push   $0xd1
  jmp alltraps
801070b4:	e9 36 f1 ff ff       	jmp    801061ef <alltraps>

801070b9 <vector210>:
.globl vector210
vector210:
  pushl $0
801070b9:	6a 00                	push   $0x0
  pushl $210
801070bb:	68 d2 00 00 00       	push   $0xd2
  jmp alltraps
801070c0:	e9 2a f1 ff ff       	jmp    801061ef <alltraps>

801070c5 <vector211>:
.globl vector211
vector211:
  pushl $0
801070c5:	6a 00                	push   $0x0
  pushl $211
801070c7:	68 d3 00 00 00       	push   $0xd3
  jmp alltraps
801070cc:	e9 1e f1 ff ff       	jmp    801061ef <alltraps>

801070d1 <vector212>:
.globl vector212
vector212:
  pushl $0
801070d1:	6a 00                	push   $0x0
  pushl $212
801070d3:	68 d4 00 00 00       	push   $0xd4
  jmp alltraps
801070d8:	e9 12 f1 ff ff       	jmp    801061ef <alltraps>

801070dd <vector213>:
.globl vector213
vector213:
  pushl $0
801070dd:	6a 00                	push   $0x0
  pushl $213
801070df:	68 d5 00 00 00       	push   $0xd5
  jmp alltraps
801070e4:	e9 06 f1 ff ff       	jmp    801061ef <alltraps>

801070e9 <vector214>:
.globl vector214
vector214:
  pushl $0
801070e9:	6a 00                	push   $0x0
  pushl $214
801070eb:	68 d6 00 00 00       	push   $0xd6
  jmp alltraps
801070f0:	e9 fa f0 ff ff       	jmp    801061ef <alltraps>

801070f5 <vector215>:
.globl vector215
vector215:
  pushl $0
801070f5:	6a 00                	push   $0x0
  pushl $215
801070f7:	68 d7 00 00 00       	push   $0xd7
  jmp alltraps
801070fc:	e9 ee f0 ff ff       	jmp    801061ef <alltraps>

80107101 <vector216>:
.globl vector216
vector216:
  pushl $0
80107101:	6a 00                	push   $0x0
  pushl $216
80107103:	68 d8 00 00 00       	push   $0xd8
  jmp alltraps
80107108:	e9 e2 f0 ff ff       	jmp    801061ef <alltraps>

8010710d <vector217>:
.globl vector217
vector217:
  pushl $0
8010710d:	6a 00                	push   $0x0
  pushl $217
8010710f:	68 d9 00 00 00       	push   $0xd9
  jmp alltraps
80107114:	e9 d6 f0 ff ff       	jmp    801061ef <alltraps>

80107119 <vector218>:
.globl vector218
vector218:
  pushl $0
80107119:	6a 00                	push   $0x0
  pushl $218
8010711b:	68 da 00 00 00       	push   $0xda
  jmp alltraps
80107120:	e9 ca f0 ff ff       	jmp    801061ef <alltraps>

80107125 <vector219>:
.globl vector219
vector219:
  pushl $0
80107125:	6a 00                	push   $0x0
  pushl $219
80107127:	68 db 00 00 00       	push   $0xdb
  jmp alltraps
8010712c:	e9 be f0 ff ff       	jmp    801061ef <alltraps>

80107131 <vector220>:
.globl vector220
vector220:
  pushl $0
80107131:	6a 00                	push   $0x0
  pushl $220
80107133:	68 dc 00 00 00       	push   $0xdc
  jmp alltraps
80107138:	e9 b2 f0 ff ff       	jmp    801061ef <alltraps>

8010713d <vector221>:
.globl vector221
vector221:
  pushl $0
8010713d:	6a 00                	push   $0x0
  pushl $221
8010713f:	68 dd 00 00 00       	push   $0xdd
  jmp alltraps
80107144:	e9 a6 f0 ff ff       	jmp    801061ef <alltraps>

80107149 <vector222>:
.globl vector222
vector222:
  pushl $0
80107149:	6a 00                	push   $0x0
  pushl $222
8010714b:	68 de 00 00 00       	push   $0xde
  jmp alltraps
80107150:	e9 9a f0 ff ff       	jmp    801061ef <alltraps>

80107155 <vector223>:
.globl vector223
vector223:
  pushl $0
80107155:	6a 00                	push   $0x0
  pushl $223
80107157:	68 df 00 00 00       	push   $0xdf
  jmp alltraps
8010715c:	e9 8e f0 ff ff       	jmp    801061ef <alltraps>

80107161 <vector224>:
.globl vector224
vector224:
  pushl $0
80107161:	6a 00                	push   $0x0
  pushl $224
80107163:	68 e0 00 00 00       	push   $0xe0
  jmp alltraps
80107168:	e9 82 f0 ff ff       	jmp    801061ef <alltraps>

8010716d <vector225>:
.globl vector225
vector225:
  pushl $0
8010716d:	6a 00                	push   $0x0
  pushl $225
8010716f:	68 e1 00 00 00       	push   $0xe1
  jmp alltraps
80107174:	e9 76 f0 ff ff       	jmp    801061ef <alltraps>

80107179 <vector226>:
.globl vector226
vector226:
  pushl $0
80107179:	6a 00                	push   $0x0
  pushl $226
8010717b:	68 e2 00 00 00       	push   $0xe2
  jmp alltraps
80107180:	e9 6a f0 ff ff       	jmp    801061ef <alltraps>

80107185 <vector227>:
.globl vector227
vector227:
  pushl $0
80107185:	6a 00                	push   $0x0
  pushl $227
80107187:	68 e3 00 00 00       	push   $0xe3
  jmp alltraps
8010718c:	e9 5e f0 ff ff       	jmp    801061ef <alltraps>

80107191 <vector228>:
.globl vector228
vector228:
  pushl $0
80107191:	6a 00                	push   $0x0
  pushl $228
80107193:	68 e4 00 00 00       	push   $0xe4
  jmp alltraps
80107198:	e9 52 f0 ff ff       	jmp    801061ef <alltraps>

8010719d <vector229>:
.globl vector229
vector229:
  pushl $0
8010719d:	6a 00                	push   $0x0
  pushl $229
8010719f:	68 e5 00 00 00       	push   $0xe5
  jmp alltraps
801071a4:	e9 46 f0 ff ff       	jmp    801061ef <alltraps>

801071a9 <vector230>:
.globl vector230
vector230:
  pushl $0
801071a9:	6a 00                	push   $0x0
  pushl $230
801071ab:	68 e6 00 00 00       	push   $0xe6
  jmp alltraps
801071b0:	e9 3a f0 ff ff       	jmp    801061ef <alltraps>

801071b5 <vector231>:
.globl vector231
vector231:
  pushl $0
801071b5:	6a 00                	push   $0x0
  pushl $231
801071b7:	68 e7 00 00 00       	push   $0xe7
  jmp alltraps
801071bc:	e9 2e f0 ff ff       	jmp    801061ef <alltraps>

801071c1 <vector232>:
.globl vector232
vector232:
  pushl $0
801071c1:	6a 00                	push   $0x0
  pushl $232
801071c3:	68 e8 00 00 00       	push   $0xe8
  jmp alltraps
801071c8:	e9 22 f0 ff ff       	jmp    801061ef <alltraps>

801071cd <vector233>:
.globl vector233
vector233:
  pushl $0
801071cd:	6a 00                	push   $0x0
  pushl $233
801071cf:	68 e9 00 00 00       	push   $0xe9
  jmp alltraps
801071d4:	e9 16 f0 ff ff       	jmp    801061ef <alltraps>

801071d9 <vector234>:
.globl vector234
vector234:
  pushl $0
801071d9:	6a 00                	push   $0x0
  pushl $234
801071db:	68 ea 00 00 00       	push   $0xea
  jmp alltraps
801071e0:	e9 0a f0 ff ff       	jmp    801061ef <alltraps>

801071e5 <vector235>:
.globl vector235
vector235:
  pushl $0
801071e5:	6a 00                	push   $0x0
  pushl $235
801071e7:	68 eb 00 00 00       	push   $0xeb
  jmp alltraps
801071ec:	e9 fe ef ff ff       	jmp    801061ef <alltraps>

801071f1 <vector236>:
.globl vector236
vector236:
  pushl $0
801071f1:	6a 00                	push   $0x0
  pushl $236
801071f3:	68 ec 00 00 00       	push   $0xec
  jmp alltraps
801071f8:	e9 f2 ef ff ff       	jmp    801061ef <alltraps>

801071fd <vector237>:
.globl vector237
vector237:
  pushl $0
801071fd:	6a 00                	push   $0x0
  pushl $237
801071ff:	68 ed 00 00 00       	push   $0xed
  jmp alltraps
80107204:	e9 e6 ef ff ff       	jmp    801061ef <alltraps>

80107209 <vector238>:
.globl vector238
vector238:
  pushl $0
80107209:	6a 00                	push   $0x0
  pushl $238
8010720b:	68 ee 00 00 00       	push   $0xee
  jmp alltraps
80107210:	e9 da ef ff ff       	jmp    801061ef <alltraps>

80107215 <vector239>:
.globl vector239
vector239:
  pushl $0
80107215:	6a 00                	push   $0x0
  pushl $239
80107217:	68 ef 00 00 00       	push   $0xef
  jmp alltraps
8010721c:	e9 ce ef ff ff       	jmp    801061ef <alltraps>

80107221 <vector240>:
.globl vector240
vector240:
  pushl $0
80107221:	6a 00                	push   $0x0
  pushl $240
80107223:	68 f0 00 00 00       	push   $0xf0
  jmp alltraps
80107228:	e9 c2 ef ff ff       	jmp    801061ef <alltraps>

8010722d <vector241>:
.globl vector241
vector241:
  pushl $0
8010722d:	6a 00                	push   $0x0
  pushl $241
8010722f:	68 f1 00 00 00       	push   $0xf1
  jmp alltraps
80107234:	e9 b6 ef ff ff       	jmp    801061ef <alltraps>

80107239 <vector242>:
.globl vector242
vector242:
  pushl $0
80107239:	6a 00                	push   $0x0
  pushl $242
8010723b:	68 f2 00 00 00       	push   $0xf2
  jmp alltraps
80107240:	e9 aa ef ff ff       	jmp    801061ef <alltraps>

80107245 <vector243>:
.globl vector243
vector243:
  pushl $0
80107245:	6a 00                	push   $0x0
  pushl $243
80107247:	68 f3 00 00 00       	push   $0xf3
  jmp alltraps
8010724c:	e9 9e ef ff ff       	jmp    801061ef <alltraps>

80107251 <vector244>:
.globl vector244
vector244:
  pushl $0
80107251:	6a 00                	push   $0x0
  pushl $244
80107253:	68 f4 00 00 00       	push   $0xf4
  jmp alltraps
80107258:	e9 92 ef ff ff       	jmp    801061ef <alltraps>

8010725d <vector245>:
.globl vector245
vector245:
  pushl $0
8010725d:	6a 00                	push   $0x0
  pushl $245
8010725f:	68 f5 00 00 00       	push   $0xf5
  jmp alltraps
80107264:	e9 86 ef ff ff       	jmp    801061ef <alltraps>

80107269 <vector246>:
.globl vector246
vector246:
  pushl $0
80107269:	6a 00                	push   $0x0
  pushl $246
8010726b:	68 f6 00 00 00       	push   $0xf6
  jmp alltraps
80107270:	e9 7a ef ff ff       	jmp    801061ef <alltraps>

80107275 <vector247>:
.globl vector247
vector247:
  pushl $0
80107275:	6a 00                	push   $0x0
  pushl $247
80107277:	68 f7 00 00 00       	push   $0xf7
  jmp alltraps
8010727c:	e9 6e ef ff ff       	jmp    801061ef <alltraps>

80107281 <vector248>:
.globl vector248
vector248:
  pushl $0
80107281:	6a 00                	push   $0x0
  pushl $248
80107283:	68 f8 00 00 00       	push   $0xf8
  jmp alltraps
80107288:	e9 62 ef ff ff       	jmp    801061ef <alltraps>

8010728d <vector249>:
.globl vector249
vector249:
  pushl $0
8010728d:	6a 00                	push   $0x0
  pushl $249
8010728f:	68 f9 00 00 00       	push   $0xf9
  jmp alltraps
80107294:	e9 56 ef ff ff       	jmp    801061ef <alltraps>

80107299 <vector250>:
.globl vector250
vector250:
  pushl $0
80107299:	6a 00                	push   $0x0
  pushl $250
8010729b:	68 fa 00 00 00       	push   $0xfa
  jmp alltraps
801072a0:	e9 4a ef ff ff       	jmp    801061ef <alltraps>

801072a5 <vector251>:
.globl vector251
vector251:
  pushl $0
801072a5:	6a 00                	push   $0x0
  pushl $251
801072a7:	68 fb 00 00 00       	push   $0xfb
  jmp alltraps
801072ac:	e9 3e ef ff ff       	jmp    801061ef <alltraps>

801072b1 <vector252>:
.globl vector252
vector252:
  pushl $0
801072b1:	6a 00                	push   $0x0
  pushl $252
801072b3:	68 fc 00 00 00       	push   $0xfc
  jmp alltraps
801072b8:	e9 32 ef ff ff       	jmp    801061ef <alltraps>

801072bd <vector253>:
.globl vector253
vector253:
  pushl $0
801072bd:	6a 00                	push   $0x0
  pushl $253
801072bf:	68 fd 00 00 00       	push   $0xfd
  jmp alltraps
801072c4:	e9 26 ef ff ff       	jmp    801061ef <alltraps>

801072c9 <vector254>:
.globl vector254
vector254:
  pushl $0
801072c9:	6a 00                	push   $0x0
  pushl $254
801072cb:	68 fe 00 00 00       	push   $0xfe
  jmp alltraps
801072d0:	e9 1a ef ff ff       	jmp    801061ef <alltraps>

801072d5 <vector255>:
.globl vector255
vector255:
  pushl $0
801072d5:	6a 00                	push   $0x0
  pushl $255
801072d7:	68 ff 00 00 00       	push   $0xff
  jmp alltraps
801072dc:	e9 0e ef ff ff       	jmp    801061ef <alltraps>

801072e1 <lgdt>:
{
801072e1:	55                   	push   %ebp
801072e2:	89 e5                	mov    %esp,%ebp
801072e4:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
801072e7:	8b 45 0c             	mov    0xc(%ebp),%eax
801072ea:	83 e8 01             	sub    $0x1,%eax
801072ed:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
801072f1:	8b 45 08             	mov    0x8(%ebp),%eax
801072f4:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
801072f8:	8b 45 08             	mov    0x8(%ebp),%eax
801072fb:	c1 e8 10             	shr    $0x10,%eax
801072fe:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lgdt (%0)" : : "r" (pd));
80107302:	8d 45 fa             	lea    -0x6(%ebp),%eax
80107305:	0f 01 10             	lgdtl  (%eax)
}
80107308:	90                   	nop
80107309:	c9                   	leave
8010730a:	c3                   	ret

8010730b <ltr>:
{
8010730b:	55                   	push   %ebp
8010730c:	89 e5                	mov    %esp,%ebp
8010730e:	83 ec 04             	sub    $0x4,%esp
80107311:	8b 45 08             	mov    0x8(%ebp),%eax
80107314:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("ltr %0" : : "r" (sel));
80107318:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
8010731c:	0f 00 d8             	ltr    %eax
}
8010731f:	90                   	nop
80107320:	c9                   	leave
80107321:	c3                   	ret

80107322 <lcr3>:

static inline void
lcr3(uint val)
{
80107322:	55                   	push   %ebp
80107323:	89 e5                	mov    %esp,%ebp
  asm volatile("movl %0,%%cr3" : : "r" (val));
80107325:	8b 45 08             	mov    0x8(%ebp),%eax
80107328:	0f 22 d8             	mov    %eax,%cr3
}
8010732b:	90                   	nop
8010732c:	5d                   	pop    %ebp
8010732d:	c3                   	ret

8010732e <seginit>:
extern struct gpu gpu;
// Set up CPU's kernel segment descriptors.
// Run once on entry on each CPU.
void
seginit(void)
{
8010732e:	55                   	push   %ebp
8010732f:	89 e5                	mov    %esp,%ebp
80107331:	83 ec 18             	sub    $0x18,%esp

  // Map "logical" addresses to virtual addresses using identity map.
  // Cannot share a CODE descriptor for both kernel and user
  // because it would have to have DPL_USR, but the CPU forbids
  // an interrupt from CPL=0 to DPL=3.
  c = &cpus[cpuid()];
80107334:	e8 28 cb ff ff       	call   80103e61 <cpuid>
80107339:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
8010733f:	05 c0 9a 11 80       	add    $0x80119ac0,%eax
80107344:	89 45 f4             	mov    %eax,-0xc(%ebp)

  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
80107347:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010734a:	66 c7 40 78 ff ff    	movw   $0xffff,0x78(%eax)
80107350:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107353:	66 c7 40 7a 00 00    	movw   $0x0,0x7a(%eax)
80107359:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010735c:	c6 40 7c 00          	movb   $0x0,0x7c(%eax)
80107360:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107363:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107367:	83 e2 f0             	and    $0xfffffff0,%edx
8010736a:	83 ca 0a             	or     $0xa,%edx
8010736d:	88 50 7d             	mov    %dl,0x7d(%eax)
80107370:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107373:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107377:	83 ca 10             	or     $0x10,%edx
8010737a:	88 50 7d             	mov    %dl,0x7d(%eax)
8010737d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107380:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107384:	83 e2 9f             	and    $0xffffff9f,%edx
80107387:	88 50 7d             	mov    %dl,0x7d(%eax)
8010738a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010738d:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107391:	83 ca 80             	or     $0xffffff80,%edx
80107394:	88 50 7d             	mov    %dl,0x7d(%eax)
80107397:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010739a:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
8010739e:	83 ca 0f             	or     $0xf,%edx
801073a1:	88 50 7e             	mov    %dl,0x7e(%eax)
801073a4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073a7:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801073ab:	83 e2 ef             	and    $0xffffffef,%edx
801073ae:	88 50 7e             	mov    %dl,0x7e(%eax)
801073b1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073b4:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801073b8:	83 e2 df             	and    $0xffffffdf,%edx
801073bb:	88 50 7e             	mov    %dl,0x7e(%eax)
801073be:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073c1:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801073c5:	83 ca 40             	or     $0x40,%edx
801073c8:	88 50 7e             	mov    %dl,0x7e(%eax)
801073cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073ce:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
801073d2:	83 ca 80             	or     $0xffffff80,%edx
801073d5:	88 50 7e             	mov    %dl,0x7e(%eax)
801073d8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073db:	c6 40 7f 00          	movb   $0x0,0x7f(%eax)
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
801073df:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073e2:	66 c7 80 80 00 00 00 	movw   $0xffff,0x80(%eax)
801073e9:	ff ff 
801073eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073ee:	66 c7 80 82 00 00 00 	movw   $0x0,0x82(%eax)
801073f5:	00 00 
801073f7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073fa:	c6 80 84 00 00 00 00 	movb   $0x0,0x84(%eax)
80107401:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107404:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
8010740b:	83 e2 f0             	and    $0xfffffff0,%edx
8010740e:	83 ca 02             	or     $0x2,%edx
80107411:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107417:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010741a:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107421:	83 ca 10             	or     $0x10,%edx
80107424:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
8010742a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010742d:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107434:	83 e2 9f             	and    $0xffffff9f,%edx
80107437:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
8010743d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107440:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107447:	83 ca 80             	or     $0xffffff80,%edx
8010744a:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107450:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107453:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
8010745a:	83 ca 0f             	or     $0xf,%edx
8010745d:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107463:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107466:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
8010746d:	83 e2 ef             	and    $0xffffffef,%edx
80107470:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107476:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107479:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107480:	83 e2 df             	and    $0xffffffdf,%edx
80107483:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107489:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010748c:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107493:	83 ca 40             	or     $0x40,%edx
80107496:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
8010749c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010749f:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
801074a6:	83 ca 80             	or     $0xffffff80,%edx
801074a9:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
801074af:	8b 45 f4             	mov    -0xc(%ebp),%eax
801074b2:	c6 80 87 00 00 00 00 	movb   $0x0,0x87(%eax)
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
801074b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801074bc:	66 c7 80 88 00 00 00 	movw   $0xffff,0x88(%eax)
801074c3:	ff ff 
801074c5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801074c8:	66 c7 80 8a 00 00 00 	movw   $0x0,0x8a(%eax)
801074cf:	00 00 
801074d1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801074d4:	c6 80 8c 00 00 00 00 	movb   $0x0,0x8c(%eax)
801074db:	8b 45 f4             	mov    -0xc(%ebp),%eax
801074de:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
801074e5:	83 e2 f0             	and    $0xfffffff0,%edx
801074e8:	83 ca 0a             	or     $0xa,%edx
801074eb:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
801074f1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801074f4:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
801074fb:	83 ca 10             	or     $0x10,%edx
801074fe:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107504:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107507:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
8010750e:	83 ca 60             	or     $0x60,%edx
80107511:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107517:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010751a:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107521:	83 ca 80             	or     $0xffffff80,%edx
80107524:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
8010752a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010752d:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107534:	83 ca 0f             	or     $0xf,%edx
80107537:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
8010753d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107540:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107547:	83 e2 ef             	and    $0xffffffef,%edx
8010754a:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107550:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107553:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
8010755a:	83 e2 df             	and    $0xffffffdf,%edx
8010755d:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107563:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107566:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
8010756d:	83 ca 40             	or     $0x40,%edx
80107570:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107576:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107579:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107580:	83 ca 80             	or     $0xffffff80,%edx
80107583:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107589:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010758c:	c6 80 8f 00 00 00 00 	movb   $0x0,0x8f(%eax)
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
80107593:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107596:	66 c7 80 90 00 00 00 	movw   $0xffff,0x90(%eax)
8010759d:	ff ff 
8010759f:	8b 45 f4             	mov    -0xc(%ebp),%eax
801075a2:	66 c7 80 92 00 00 00 	movw   $0x0,0x92(%eax)
801075a9:	00 00 
801075ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801075ae:	c6 80 94 00 00 00 00 	movb   $0x0,0x94(%eax)
801075b5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801075b8:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801075bf:	83 e2 f0             	and    $0xfffffff0,%edx
801075c2:	83 ca 02             	or     $0x2,%edx
801075c5:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
801075cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801075ce:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801075d5:	83 ca 10             	or     $0x10,%edx
801075d8:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
801075de:	8b 45 f4             	mov    -0xc(%ebp),%eax
801075e1:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801075e8:	83 ca 60             	or     $0x60,%edx
801075eb:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
801075f1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801075f4:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
801075fb:	83 ca 80             	or     $0xffffff80,%edx
801075fe:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107604:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107607:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
8010760e:	83 ca 0f             	or     $0xf,%edx
80107611:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107617:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010761a:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107621:	83 e2 ef             	and    $0xffffffef,%edx
80107624:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
8010762a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010762d:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107634:	83 e2 df             	and    $0xffffffdf,%edx
80107637:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
8010763d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107640:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107647:	83 ca 40             	or     $0x40,%edx
8010764a:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107650:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107653:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
8010765a:	83 ca 80             	or     $0xffffff80,%edx
8010765d:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107663:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107666:	c6 80 97 00 00 00 00 	movb   $0x0,0x97(%eax)
  lgdt(c->gdt, sizeof(c->gdt));
8010766d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107670:	83 c0 70             	add    $0x70,%eax
80107673:	83 ec 08             	sub    $0x8,%esp
80107676:	6a 30                	push   $0x30
80107678:	50                   	push   %eax
80107679:	e8 63 fc ff ff       	call   801072e1 <lgdt>
8010767e:	83 c4 10             	add    $0x10,%esp
}
80107681:	90                   	nop
80107682:	c9                   	leave
80107683:	c3                   	ret

80107684 <walkpgdir>:
// Return the address of the PTE in page table pgdir
// that corresponds to virtual address va.  If alloc!=0,
// create any required page table pages.
static pte_t *
walkpgdir(pde_t *pgdir, const void *va, int alloc)
{
80107684:	55                   	push   %ebp
80107685:	89 e5                	mov    %esp,%ebp
80107687:	83 ec 18             	sub    $0x18,%esp
  pde_t *pde;
  pte_t *pgtab;

  pde = &pgdir[PDX(va)];
8010768a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010768d:	c1 e8 16             	shr    $0x16,%eax
80107690:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107697:	8b 45 08             	mov    0x8(%ebp),%eax
8010769a:	01 d0                	add    %edx,%eax
8010769c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(*pde & PTE_P){
8010769f:	8b 45 f0             	mov    -0x10(%ebp),%eax
801076a2:	8b 00                	mov    (%eax),%eax
801076a4:	83 e0 01             	and    $0x1,%eax
801076a7:	85 c0                	test   %eax,%eax
801076a9:	74 14                	je     801076bf <walkpgdir+0x3b>
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
801076ab:	8b 45 f0             	mov    -0x10(%ebp),%eax
801076ae:	8b 00                	mov    (%eax),%eax
801076b0:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801076b5:	05 00 00 00 80       	add    $0x80000000,%eax
801076ba:	89 45 f4             	mov    %eax,-0xc(%ebp)
801076bd:	eb 42                	jmp    80107701 <walkpgdir+0x7d>
  } else {
    if(!alloc || (pgtab = (pte_t*)kalloc()) == 0)
801076bf:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801076c3:	74 0e                	je     801076d3 <walkpgdir+0x4f>
801076c5:	e8 a2 b5 ff ff       	call   80102c6c <kalloc>
801076ca:	89 45 f4             	mov    %eax,-0xc(%ebp)
801076cd:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801076d1:	75 07                	jne    801076da <walkpgdir+0x56>
      return 0;
801076d3:	b8 00 00 00 00       	mov    $0x0,%eax
801076d8:	eb 3e                	jmp    80107718 <walkpgdir+0x94>
    // Make sure all those PTE_P bits are zero.
    memset(pgtab, 0, PGSIZE);
801076da:	83 ec 04             	sub    $0x4,%esp
801076dd:	68 00 10 00 00       	push   $0x1000
801076e2:	6a 00                	push   $0x0
801076e4:	ff 75 f4             	push   -0xc(%ebp)
801076e7:	e8 4c d7 ff ff       	call   80104e38 <memset>
801076ec:	83 c4 10             	add    $0x10,%esp
    // The permissions here are overly generous, but they can
    // be further restricted by the permissions in the page table
    // entries, if necessary.
    *pde = V2P(pgtab) | PTE_P | PTE_W | PTE_U;
801076ef:	8b 45 f4             	mov    -0xc(%ebp),%eax
801076f2:	05 00 00 00 80       	add    $0x80000000,%eax
801076f7:	83 c8 07             	or     $0x7,%eax
801076fa:	89 c2                	mov    %eax,%edx
801076fc:	8b 45 f0             	mov    -0x10(%ebp),%eax
801076ff:	89 10                	mov    %edx,(%eax)
  }
  return &pgtab[PTX(va)];
80107701:	8b 45 0c             	mov    0xc(%ebp),%eax
80107704:	c1 e8 0c             	shr    $0xc,%eax
80107707:	25 ff 03 00 00       	and    $0x3ff,%eax
8010770c:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107713:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107716:	01 d0                	add    %edx,%eax
}
80107718:	c9                   	leave
80107719:	c3                   	ret

8010771a <mappages>:
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa. va and size might not
// be page-aligned.
static int
mappages(pde_t *pgdir, void *va, uint size, uint pa, int perm)
{
8010771a:	55                   	push   %ebp
8010771b:	89 e5                	mov    %esp,%ebp
8010771d:	83 ec 18             	sub    $0x18,%esp
  char *a, *last;
  pte_t *pte;

  a = (char*)PGROUNDDOWN((uint)va);
80107720:	8b 45 0c             	mov    0xc(%ebp),%eax
80107723:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107728:	89 45 f4             	mov    %eax,-0xc(%ebp)
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
8010772b:	8b 55 0c             	mov    0xc(%ebp),%edx
8010772e:	8b 45 10             	mov    0x10(%ebp),%eax
80107731:	01 d0                	add    %edx,%eax
80107733:	83 e8 01             	sub    $0x1,%eax
80107736:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010773b:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(;;){
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
8010773e:	83 ec 04             	sub    $0x4,%esp
80107741:	6a 01                	push   $0x1
80107743:	ff 75 f4             	push   -0xc(%ebp)
80107746:	ff 75 08             	push   0x8(%ebp)
80107749:	e8 36 ff ff ff       	call   80107684 <walkpgdir>
8010774e:	83 c4 10             	add    $0x10,%esp
80107751:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107754:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107758:	75 07                	jne    80107761 <mappages+0x47>
      return -1;
8010775a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010775f:	eb 47                	jmp    801077a8 <mappages+0x8e>
    if(*pte & PTE_P)
80107761:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107764:	8b 00                	mov    (%eax),%eax
80107766:	83 e0 01             	and    $0x1,%eax
80107769:	85 c0                	test   %eax,%eax
8010776b:	74 0d                	je     8010777a <mappages+0x60>
      panic("remap");
8010776d:	83 ec 0c             	sub    $0xc,%esp
80107770:	68 90 a9 10 80       	push   $0x8010a990
80107775:	e8 2f 8e ff ff       	call   801005a9 <panic>
    *pte = pa | perm | PTE_P;
8010777a:	8b 45 18             	mov    0x18(%ebp),%eax
8010777d:	0b 45 14             	or     0x14(%ebp),%eax
80107780:	83 c8 01             	or     $0x1,%eax
80107783:	89 c2                	mov    %eax,%edx
80107785:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107788:	89 10                	mov    %edx,(%eax)
    if(a == last)
8010778a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010778d:	3b 45 f0             	cmp    -0x10(%ebp),%eax
80107790:	74 10                	je     801077a2 <mappages+0x88>
      break;
    a += PGSIZE;
80107792:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
    pa += PGSIZE;
80107799:	81 45 14 00 10 00 00 	addl   $0x1000,0x14(%ebp)
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
801077a0:	eb 9c                	jmp    8010773e <mappages+0x24>
      break;
801077a2:	90                   	nop
  }
  return 0;
801077a3:	b8 00 00 00 00       	mov    $0x0,%eax
}
801077a8:	c9                   	leave
801077a9:	c3                   	ret

801077aa <setupkvm>:
};

// Set up kernel part of a page table.
pde_t*
setupkvm(void)
{
801077aa:	55                   	push   %ebp
801077ab:	89 e5                	mov    %esp,%ebp
801077ad:	53                   	push   %ebx
801077ae:	83 ec 24             	sub    $0x24,%esp
  pde_t *pgdir;
  struct kmap *k;
  k = kmap;
801077b1:	c7 45 f4 80 f4 10 80 	movl   $0x8010f480,-0xc(%ebp)
  struct kmap vram = { (void*)(DEVSPACE - gpu.vram_size),gpu.pvram_addr,gpu.pvram_addr+gpu.vram_size, PTE_W};
801077b8:	a1 90 9d 11 80       	mov    0x80119d90,%eax
801077bd:	ba 00 00 00 fe       	mov    $0xfe000000,%edx
801077c2:	29 c2                	sub    %eax,%edx
801077c4:	89 d0                	mov    %edx,%eax
801077c6:	89 45 e0             	mov    %eax,-0x20(%ebp)
801077c9:	a1 88 9d 11 80       	mov    0x80119d88,%eax
801077ce:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801077d1:	8b 15 88 9d 11 80    	mov    0x80119d88,%edx
801077d7:	a1 90 9d 11 80       	mov    0x80119d90,%eax
801077dc:	01 d0                	add    %edx,%eax
801077de:	89 45 e8             	mov    %eax,-0x18(%ebp)
801077e1:	c7 45 ec 02 00 00 00 	movl   $0x2,-0x14(%ebp)
  k[3] = vram;
801077e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801077eb:	83 c0 30             	add    $0x30,%eax
801077ee:	8b 55 e0             	mov    -0x20(%ebp),%edx
801077f1:	89 10                	mov    %edx,(%eax)
801077f3:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801077f6:	89 50 04             	mov    %edx,0x4(%eax)
801077f9:	8b 55 e8             	mov    -0x18(%ebp),%edx
801077fc:	89 50 08             	mov    %edx,0x8(%eax)
801077ff:	8b 55 ec             	mov    -0x14(%ebp),%edx
80107802:	89 50 0c             	mov    %edx,0xc(%eax)
  if((pgdir = (pde_t*)kalloc()) == 0){
80107805:	e8 62 b4 ff ff       	call   80102c6c <kalloc>
8010780a:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010780d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107811:	75 07                	jne    8010781a <setupkvm+0x70>
    return 0;
80107813:	b8 00 00 00 00       	mov    $0x0,%eax
80107818:	eb 78                	jmp    80107892 <setupkvm+0xe8>
  }
  memset(pgdir, 0, PGSIZE);
8010781a:	83 ec 04             	sub    $0x4,%esp
8010781d:	68 00 10 00 00       	push   $0x1000
80107822:	6a 00                	push   $0x0
80107824:	ff 75 f0             	push   -0x10(%ebp)
80107827:	e8 0c d6 ff ff       	call   80104e38 <memset>
8010782c:	83 c4 10             	add    $0x10,%esp
  if (P2V(PHYSTOP) > (void*)DEVSPACE)
    panic("PHYSTOP too high");
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
8010782f:	c7 45 f4 80 f4 10 80 	movl   $0x8010f480,-0xc(%ebp)
80107836:	eb 4e                	jmp    80107886 <setupkvm+0xdc>
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80107838:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010783b:	8b 48 0c             	mov    0xc(%eax),%ecx
                (uint)k->phys_start, k->perm) < 0) {
8010783e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107841:	8b 50 04             	mov    0x4(%eax),%edx
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80107844:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107847:	8b 58 08             	mov    0x8(%eax),%ebx
8010784a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010784d:	8b 40 04             	mov    0x4(%eax),%eax
80107850:	29 c3                	sub    %eax,%ebx
80107852:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107855:	8b 00                	mov    (%eax),%eax
80107857:	83 ec 0c             	sub    $0xc,%esp
8010785a:	51                   	push   %ecx
8010785b:	52                   	push   %edx
8010785c:	53                   	push   %ebx
8010785d:	50                   	push   %eax
8010785e:	ff 75 f0             	push   -0x10(%ebp)
80107861:	e8 b4 fe ff ff       	call   8010771a <mappages>
80107866:	83 c4 20             	add    $0x20,%esp
80107869:	85 c0                	test   %eax,%eax
8010786b:	79 15                	jns    80107882 <setupkvm+0xd8>
      freevm(pgdir);
8010786d:	83 ec 0c             	sub    $0xc,%esp
80107870:	ff 75 f0             	push   -0x10(%ebp)
80107873:	e8 f5 04 00 00       	call   80107d6d <freevm>
80107878:	83 c4 10             	add    $0x10,%esp
      return 0;
8010787b:	b8 00 00 00 00       	mov    $0x0,%eax
80107880:	eb 10                	jmp    80107892 <setupkvm+0xe8>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80107882:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80107886:	81 7d f4 e0 f4 10 80 	cmpl   $0x8010f4e0,-0xc(%ebp)
8010788d:	72 a9                	jb     80107838 <setupkvm+0x8e>
    }
  return pgdir;
8010788f:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80107892:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80107895:	c9                   	leave
80107896:	c3                   	ret

80107897 <kvmalloc>:

// Allocate one page table for the machine for the kernel address
// space for scheduler processes.
void
kvmalloc(void)
{
80107897:	55                   	push   %ebp
80107898:	89 e5                	mov    %esp,%ebp
8010789a:	83 ec 08             	sub    $0x8,%esp
  kpgdir = setupkvm();
8010789d:	e8 08 ff ff ff       	call   801077aa <setupkvm>
801078a2:	a3 bc 9a 11 80       	mov    %eax,0x80119abc
  switchkvm();
801078a7:	e8 03 00 00 00       	call   801078af <switchkvm>
}
801078ac:	90                   	nop
801078ad:	c9                   	leave
801078ae:	c3                   	ret

801078af <switchkvm>:

// Switch h/w page table register to the kernel-only page table,
// for when no process is running.
void
switchkvm(void)
{
801078af:	55                   	push   %ebp
801078b0:	89 e5                	mov    %esp,%ebp
  lcr3(V2P(kpgdir));   // switch to the kernel page table
801078b2:	a1 bc 9a 11 80       	mov    0x80119abc,%eax
801078b7:	05 00 00 00 80       	add    $0x80000000,%eax
801078bc:	50                   	push   %eax
801078bd:	e8 60 fa ff ff       	call   80107322 <lcr3>
801078c2:	83 c4 04             	add    $0x4,%esp
}
801078c5:	90                   	nop
801078c6:	c9                   	leave
801078c7:	c3                   	ret

801078c8 <switchuvm>:

// Switch TSS and h/w page table to correspond to process p.
void
switchuvm(struct proc *p)
{
801078c8:	55                   	push   %ebp
801078c9:	89 e5                	mov    %esp,%ebp
801078cb:	56                   	push   %esi
801078cc:	53                   	push   %ebx
801078cd:	83 ec 10             	sub    $0x10,%esp
  if(p == 0)
801078d0:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801078d4:	75 0d                	jne    801078e3 <switchuvm+0x1b>
    panic("switchuvm: no process");
801078d6:	83 ec 0c             	sub    $0xc,%esp
801078d9:	68 96 a9 10 80       	push   $0x8010a996
801078de:	e8 c6 8c ff ff       	call   801005a9 <panic>
  if(p->kstack == 0)
801078e3:	8b 45 08             	mov    0x8(%ebp),%eax
801078e6:	8b 40 08             	mov    0x8(%eax),%eax
801078e9:	85 c0                	test   %eax,%eax
801078eb:	75 0d                	jne    801078fa <switchuvm+0x32>
    panic("switchuvm: no kstack");
801078ed:	83 ec 0c             	sub    $0xc,%esp
801078f0:	68 ac a9 10 80       	push   $0x8010a9ac
801078f5:	e8 af 8c ff ff       	call   801005a9 <panic>
  if(p->pgdir == 0)
801078fa:	8b 45 08             	mov    0x8(%ebp),%eax
801078fd:	8b 40 04             	mov    0x4(%eax),%eax
80107900:	85 c0                	test   %eax,%eax
80107902:	75 0d                	jne    80107911 <switchuvm+0x49>
    panic("switchuvm: no pgdir");
80107904:	83 ec 0c             	sub    $0xc,%esp
80107907:	68 c1 a9 10 80       	push   $0x8010a9c1
8010790c:	e8 98 8c ff ff       	call   801005a9 <panic>

  pushcli();
80107911:	e8 17 d4 ff ff       	call   80104d2d <pushcli>
  mycpu()->gdt[SEG_TSS] = SEG16(STS_T32A, &mycpu()->ts,
80107916:	e8 61 c5 ff ff       	call   80103e7c <mycpu>
8010791b:	89 c3                	mov    %eax,%ebx
8010791d:	e8 5a c5 ff ff       	call   80103e7c <mycpu>
80107922:	83 c0 08             	add    $0x8,%eax
80107925:	89 c6                	mov    %eax,%esi
80107927:	e8 50 c5 ff ff       	call   80103e7c <mycpu>
8010792c:	83 c0 08             	add    $0x8,%eax
8010792f:	c1 e8 10             	shr    $0x10,%eax
80107932:	88 45 f7             	mov    %al,-0x9(%ebp)
80107935:	e8 42 c5 ff ff       	call   80103e7c <mycpu>
8010793a:	83 c0 08             	add    $0x8,%eax
8010793d:	c1 e8 18             	shr    $0x18,%eax
80107940:	89 c2                	mov    %eax,%edx
80107942:	66 c7 83 98 00 00 00 	movw   $0x67,0x98(%ebx)
80107949:	67 00 
8010794b:	66 89 b3 9a 00 00 00 	mov    %si,0x9a(%ebx)
80107952:	0f b6 45 f7          	movzbl -0x9(%ebp),%eax
80107956:	88 83 9c 00 00 00    	mov    %al,0x9c(%ebx)
8010795c:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107963:	83 e0 f0             	and    $0xfffffff0,%eax
80107966:	83 c8 09             	or     $0x9,%eax
80107969:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
8010796f:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107976:	83 c8 10             	or     $0x10,%eax
80107979:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
8010797f:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107986:	83 e0 9f             	and    $0xffffff9f,%eax
80107989:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
8010798f:	0f b6 83 9d 00 00 00 	movzbl 0x9d(%ebx),%eax
80107996:	83 c8 80             	or     $0xffffff80,%eax
80107999:	88 83 9d 00 00 00    	mov    %al,0x9d(%ebx)
8010799f:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
801079a6:	83 e0 f0             	and    $0xfffffff0,%eax
801079a9:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
801079af:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
801079b6:	83 e0 ef             	and    $0xffffffef,%eax
801079b9:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
801079bf:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
801079c6:	83 e0 df             	and    $0xffffffdf,%eax
801079c9:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
801079cf:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
801079d6:	83 c8 40             	or     $0x40,%eax
801079d9:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
801079df:	0f b6 83 9e 00 00 00 	movzbl 0x9e(%ebx),%eax
801079e6:	83 e0 7f             	and    $0x7f,%eax
801079e9:	88 83 9e 00 00 00    	mov    %al,0x9e(%ebx)
801079ef:	88 93 9f 00 00 00    	mov    %dl,0x9f(%ebx)
                                sizeof(mycpu()->ts)-1, 0);
  mycpu()->gdt[SEG_TSS].s = 0;
801079f5:	e8 82 c4 ff ff       	call   80103e7c <mycpu>
801079fa:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107a01:	83 e2 ef             	and    $0xffffffef,%edx
80107a04:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
  mycpu()->ts.ss0 = SEG_KDATA << 3;
80107a0a:	e8 6d c4 ff ff       	call   80103e7c <mycpu>
80107a0f:	66 c7 40 10 10 00    	movw   $0x10,0x10(%eax)
  mycpu()->ts.esp0 = (uint)p->kstack + KSTACKSIZE;
80107a15:	8b 45 08             	mov    0x8(%ebp),%eax
80107a18:	8b 40 08             	mov    0x8(%eax),%eax
80107a1b:	89 c3                	mov    %eax,%ebx
80107a1d:	e8 5a c4 ff ff       	call   80103e7c <mycpu>
80107a22:	8d 93 00 10 00 00    	lea    0x1000(%ebx),%edx
80107a28:	89 50 0c             	mov    %edx,0xc(%eax)
  // setting IOPL=0 in eflags *and* iomb beyond the tss segment limit
  // forbids I/O instructions (e.g., inb and outb) from user space
  mycpu()->ts.iomb = (ushort) 0xFFFF;
80107a2b:	e8 4c c4 ff ff       	call   80103e7c <mycpu>
80107a30:	66 c7 40 6e ff ff    	movw   $0xffff,0x6e(%eax)
  ltr(SEG_TSS << 3);
80107a36:	83 ec 0c             	sub    $0xc,%esp
80107a39:	6a 28                	push   $0x28
80107a3b:	e8 cb f8 ff ff       	call   8010730b <ltr>
80107a40:	83 c4 10             	add    $0x10,%esp
  lcr3(V2P(p->pgdir));  // switch to process's address space
80107a43:	8b 45 08             	mov    0x8(%ebp),%eax
80107a46:	8b 40 04             	mov    0x4(%eax),%eax
80107a49:	05 00 00 00 80       	add    $0x80000000,%eax
80107a4e:	83 ec 0c             	sub    $0xc,%esp
80107a51:	50                   	push   %eax
80107a52:	e8 cb f8 ff ff       	call   80107322 <lcr3>
80107a57:	83 c4 10             	add    $0x10,%esp
  popcli();
80107a5a:	e8 1b d3 ff ff       	call   80104d7a <popcli>
}
80107a5f:	90                   	nop
80107a60:	8d 65 f8             	lea    -0x8(%ebp),%esp
80107a63:	5b                   	pop    %ebx
80107a64:	5e                   	pop    %esi
80107a65:	5d                   	pop    %ebp
80107a66:	c3                   	ret

80107a67 <inituvm>:

// Load the initcode into address 0 of pgdir.
// sz must be less than a page.
void
inituvm(pde_t *pgdir, char *init, uint sz)
{
80107a67:	55                   	push   %ebp
80107a68:	89 e5                	mov    %esp,%ebp
80107a6a:	83 ec 18             	sub    $0x18,%esp
  char *mem;

  if(sz >= PGSIZE)
80107a6d:	81 7d 10 ff 0f 00 00 	cmpl   $0xfff,0x10(%ebp)
80107a74:	76 0d                	jbe    80107a83 <inituvm+0x1c>
    panic("inituvm: more than a page");
80107a76:	83 ec 0c             	sub    $0xc,%esp
80107a79:	68 d5 a9 10 80       	push   $0x8010a9d5
80107a7e:	e8 26 8b ff ff       	call   801005a9 <panic>
  mem = kalloc();
80107a83:	e8 e4 b1 ff ff       	call   80102c6c <kalloc>
80107a88:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(mem, 0, PGSIZE);
80107a8b:	83 ec 04             	sub    $0x4,%esp
80107a8e:	68 00 10 00 00       	push   $0x1000
80107a93:	6a 00                	push   $0x0
80107a95:	ff 75 f4             	push   -0xc(%ebp)
80107a98:	e8 9b d3 ff ff       	call   80104e38 <memset>
80107a9d:	83 c4 10             	add    $0x10,%esp
  mappages(pgdir, 0, PGSIZE, V2P(mem), PTE_W|PTE_U);
80107aa0:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107aa3:	05 00 00 00 80       	add    $0x80000000,%eax
80107aa8:	83 ec 0c             	sub    $0xc,%esp
80107aab:	6a 06                	push   $0x6
80107aad:	50                   	push   %eax
80107aae:	68 00 10 00 00       	push   $0x1000
80107ab3:	6a 00                	push   $0x0
80107ab5:	ff 75 08             	push   0x8(%ebp)
80107ab8:	e8 5d fc ff ff       	call   8010771a <mappages>
80107abd:	83 c4 20             	add    $0x20,%esp
  memmove(mem, init, sz);
80107ac0:	83 ec 04             	sub    $0x4,%esp
80107ac3:	ff 75 10             	push   0x10(%ebp)
80107ac6:	ff 75 0c             	push   0xc(%ebp)
80107ac9:	ff 75 f4             	push   -0xc(%ebp)
80107acc:	e8 26 d4 ff ff       	call   80104ef7 <memmove>
80107ad1:	83 c4 10             	add    $0x10,%esp
}
80107ad4:	90                   	nop
80107ad5:	c9                   	leave
80107ad6:	c3                   	ret

80107ad7 <loaduvm>:

// Load a program segment into pgdir.  addr must be page-aligned
// and the pages from addr to addr+sz must already be mapped.
int
loaduvm(pde_t *pgdir, char *addr, struct inode *ip, uint offset, uint sz)
{
80107ad7:	55                   	push   %ebp
80107ad8:	89 e5                	mov    %esp,%ebp
80107ada:	83 ec 18             	sub    $0x18,%esp
  uint i, pa, n;
  pte_t *pte;

  if((uint) addr % PGSIZE != 0)
80107add:	8b 45 0c             	mov    0xc(%ebp),%eax
80107ae0:	25 ff 0f 00 00       	and    $0xfff,%eax
80107ae5:	85 c0                	test   %eax,%eax
80107ae7:	74 0d                	je     80107af6 <loaduvm+0x1f>
    panic("loaduvm: addr must be page aligned");
80107ae9:	83 ec 0c             	sub    $0xc,%esp
80107aec:	68 f0 a9 10 80       	push   $0x8010a9f0
80107af1:	e8 b3 8a ff ff       	call   801005a9 <panic>
  for(i = 0; i < sz; i += PGSIZE){
80107af6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80107afd:	e9 8f 00 00 00       	jmp    80107b91 <loaduvm+0xba>
    if((pte = walkpgdir(pgdir, addr+i, 0)) == 0)
80107b02:	8b 55 0c             	mov    0xc(%ebp),%edx
80107b05:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b08:	01 d0                	add    %edx,%eax
80107b0a:	83 ec 04             	sub    $0x4,%esp
80107b0d:	6a 00                	push   $0x0
80107b0f:	50                   	push   %eax
80107b10:	ff 75 08             	push   0x8(%ebp)
80107b13:	e8 6c fb ff ff       	call   80107684 <walkpgdir>
80107b18:	83 c4 10             	add    $0x10,%esp
80107b1b:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107b1e:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107b22:	75 0d                	jne    80107b31 <loaduvm+0x5a>
      panic("loaduvm: address should exist");
80107b24:	83 ec 0c             	sub    $0xc,%esp
80107b27:	68 13 aa 10 80       	push   $0x8010aa13
80107b2c:	e8 78 8a ff ff       	call   801005a9 <panic>
    pa = PTE_ADDR(*pte);
80107b31:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107b34:	8b 00                	mov    (%eax),%eax
80107b36:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107b3b:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(sz - i < PGSIZE)
80107b3e:	8b 45 18             	mov    0x18(%ebp),%eax
80107b41:	2b 45 f4             	sub    -0xc(%ebp),%eax
80107b44:	3d ff 0f 00 00       	cmp    $0xfff,%eax
80107b49:	77 0b                	ja     80107b56 <loaduvm+0x7f>
      n = sz - i;
80107b4b:	8b 45 18             	mov    0x18(%ebp),%eax
80107b4e:	2b 45 f4             	sub    -0xc(%ebp),%eax
80107b51:	89 45 f0             	mov    %eax,-0x10(%ebp)
80107b54:	eb 07                	jmp    80107b5d <loaduvm+0x86>
    else
      n = PGSIZE;
80107b56:	c7 45 f0 00 10 00 00 	movl   $0x1000,-0x10(%ebp)
    if(readi(ip, P2V(pa), offset+i, n) != n)
80107b5d:	8b 55 14             	mov    0x14(%ebp),%edx
80107b60:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b63:	01 d0                	add    %edx,%eax
80107b65:	8b 55 e8             	mov    -0x18(%ebp),%edx
80107b68:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80107b6e:	ff 75 f0             	push   -0x10(%ebp)
80107b71:	50                   	push   %eax
80107b72:	52                   	push   %edx
80107b73:	ff 75 10             	push   0x10(%ebp)
80107b76:	e8 63 a3 ff ff       	call   80101ede <readi>
80107b7b:	83 c4 10             	add    $0x10,%esp
80107b7e:	39 45 f0             	cmp    %eax,-0x10(%ebp)
80107b81:	74 07                	je     80107b8a <loaduvm+0xb3>
      return -1;
80107b83:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107b88:	eb 18                	jmp    80107ba2 <loaduvm+0xcb>
  for(i = 0; i < sz; i += PGSIZE){
80107b8a:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107b91:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b94:	3b 45 18             	cmp    0x18(%ebp),%eax
80107b97:	0f 82 65 ff ff ff    	jb     80107b02 <loaduvm+0x2b>
  }
  return 0;
80107b9d:	b8 00 00 00 00       	mov    $0x0,%eax
}
80107ba2:	c9                   	leave
80107ba3:	c3                   	ret

80107ba4 <allocuvm>:

// Allocate page tables and physical memory to grow process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
int
allocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
80107ba4:	55                   	push   %ebp
80107ba5:	89 e5                	mov    %esp,%ebp
80107ba7:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  uint a;

  if(newsz >= KERNBASE)
80107baa:	8b 45 10             	mov    0x10(%ebp),%eax
80107bad:	85 c0                	test   %eax,%eax
80107baf:	79 0a                	jns    80107bbb <allocuvm+0x17>
    return 0;
80107bb1:	b8 00 00 00 00       	mov    $0x0,%eax
80107bb6:	e9 ec 00 00 00       	jmp    80107ca7 <allocuvm+0x103>
  if(newsz < oldsz)
80107bbb:	8b 45 10             	mov    0x10(%ebp),%eax
80107bbe:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107bc1:	73 08                	jae    80107bcb <allocuvm+0x27>
    return oldsz;
80107bc3:	8b 45 0c             	mov    0xc(%ebp),%eax
80107bc6:	e9 dc 00 00 00       	jmp    80107ca7 <allocuvm+0x103>

  a = PGROUNDUP(oldsz);
80107bcb:	8b 45 0c             	mov    0xc(%ebp),%eax
80107bce:	05 ff 0f 00 00       	add    $0xfff,%eax
80107bd3:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107bd8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a < newsz; a += PGSIZE){
80107bdb:	e9 b8 00 00 00       	jmp    80107c98 <allocuvm+0xf4>
    mem = kalloc();
80107be0:	e8 87 b0 ff ff       	call   80102c6c <kalloc>
80107be5:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(mem == 0){
80107be8:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107bec:	75 2e                	jne    80107c1c <allocuvm+0x78>
      cprintf("allocuvm out of memory\n");
80107bee:	83 ec 0c             	sub    $0xc,%esp
80107bf1:	68 31 aa 10 80       	push   $0x8010aa31
80107bf6:	e8 f9 87 ff ff       	call   801003f4 <cprintf>
80107bfb:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80107bfe:	83 ec 04             	sub    $0x4,%esp
80107c01:	ff 75 0c             	push   0xc(%ebp)
80107c04:	ff 75 10             	push   0x10(%ebp)
80107c07:	ff 75 08             	push   0x8(%ebp)
80107c0a:	e8 9a 00 00 00       	call   80107ca9 <deallocuvm>
80107c0f:	83 c4 10             	add    $0x10,%esp
      return 0;
80107c12:	b8 00 00 00 00       	mov    $0x0,%eax
80107c17:	e9 8b 00 00 00       	jmp    80107ca7 <allocuvm+0x103>
    }
    memset(mem, 0, PGSIZE);
80107c1c:	83 ec 04             	sub    $0x4,%esp
80107c1f:	68 00 10 00 00       	push   $0x1000
80107c24:	6a 00                	push   $0x0
80107c26:	ff 75 f0             	push   -0x10(%ebp)
80107c29:	e8 0a d2 ff ff       	call   80104e38 <memset>
80107c2e:	83 c4 10             	add    $0x10,%esp
    if(mappages(pgdir, (char*)a, PGSIZE, V2P(mem), PTE_W|PTE_U) < 0){
80107c31:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107c34:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80107c3a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c3d:	83 ec 0c             	sub    $0xc,%esp
80107c40:	6a 06                	push   $0x6
80107c42:	52                   	push   %edx
80107c43:	68 00 10 00 00       	push   $0x1000
80107c48:	50                   	push   %eax
80107c49:	ff 75 08             	push   0x8(%ebp)
80107c4c:	e8 c9 fa ff ff       	call   8010771a <mappages>
80107c51:	83 c4 20             	add    $0x20,%esp
80107c54:	85 c0                	test   %eax,%eax
80107c56:	79 39                	jns    80107c91 <allocuvm+0xed>
      cprintf("allocuvm out of memory (2)\n");
80107c58:	83 ec 0c             	sub    $0xc,%esp
80107c5b:	68 49 aa 10 80       	push   $0x8010aa49
80107c60:	e8 8f 87 ff ff       	call   801003f4 <cprintf>
80107c65:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80107c68:	83 ec 04             	sub    $0x4,%esp
80107c6b:	ff 75 0c             	push   0xc(%ebp)
80107c6e:	ff 75 10             	push   0x10(%ebp)
80107c71:	ff 75 08             	push   0x8(%ebp)
80107c74:	e8 30 00 00 00       	call   80107ca9 <deallocuvm>
80107c79:	83 c4 10             	add    $0x10,%esp
      kfree(mem);
80107c7c:	83 ec 0c             	sub    $0xc,%esp
80107c7f:	ff 75 f0             	push   -0x10(%ebp)
80107c82:	e8 4b af ff ff       	call   80102bd2 <kfree>
80107c87:	83 c4 10             	add    $0x10,%esp
      return 0;
80107c8a:	b8 00 00 00 00       	mov    $0x0,%eax
80107c8f:	eb 16                	jmp    80107ca7 <allocuvm+0x103>
  for(; a < newsz; a += PGSIZE){
80107c91:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107c98:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c9b:	3b 45 10             	cmp    0x10(%ebp),%eax
80107c9e:	0f 82 3c ff ff ff    	jb     80107be0 <allocuvm+0x3c>
    }
  }
  return newsz;
80107ca4:	8b 45 10             	mov    0x10(%ebp),%eax
}
80107ca7:	c9                   	leave
80107ca8:	c3                   	ret

80107ca9 <deallocuvm>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
int
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
80107ca9:	55                   	push   %ebp
80107caa:	89 e5                	mov    %esp,%ebp
80107cac:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;
  uint a, pa;

  if(newsz >= oldsz)
80107caf:	8b 45 10             	mov    0x10(%ebp),%eax
80107cb2:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107cb5:	72 08                	jb     80107cbf <deallocuvm+0x16>
    return oldsz;
80107cb7:	8b 45 0c             	mov    0xc(%ebp),%eax
80107cba:	e9 ac 00 00 00       	jmp    80107d6b <deallocuvm+0xc2>

  a = PGROUNDUP(newsz);
80107cbf:	8b 45 10             	mov    0x10(%ebp),%eax
80107cc2:	05 ff 0f 00 00       	add    $0xfff,%eax
80107cc7:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107ccc:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a  < oldsz; a += PGSIZE){
80107ccf:	e9 88 00 00 00       	jmp    80107d5c <deallocuvm+0xb3>
    pte = walkpgdir(pgdir, (char*)a, 0);
80107cd4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cd7:	83 ec 04             	sub    $0x4,%esp
80107cda:	6a 00                	push   $0x0
80107cdc:	50                   	push   %eax
80107cdd:	ff 75 08             	push   0x8(%ebp)
80107ce0:	e8 9f f9 ff ff       	call   80107684 <walkpgdir>
80107ce5:	83 c4 10             	add    $0x10,%esp
80107ce8:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(!pte)
80107ceb:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107cef:	75 16                	jne    80107d07 <deallocuvm+0x5e>
      a = PGADDR(PDX(a) + 1, 0, 0) - PGSIZE;
80107cf1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cf4:	c1 e8 16             	shr    $0x16,%eax
80107cf7:	83 c0 01             	add    $0x1,%eax
80107cfa:	c1 e0 16             	shl    $0x16,%eax
80107cfd:	2d 00 10 00 00       	sub    $0x1000,%eax
80107d02:	89 45 f4             	mov    %eax,-0xc(%ebp)
80107d05:	eb 4e                	jmp    80107d55 <deallocuvm+0xac>
    else if((*pte & PTE_P) != 0){
80107d07:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107d0a:	8b 00                	mov    (%eax),%eax
80107d0c:	83 e0 01             	and    $0x1,%eax
80107d0f:	85 c0                	test   %eax,%eax
80107d11:	74 42                	je     80107d55 <deallocuvm+0xac>
      pa = PTE_ADDR(*pte);
80107d13:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107d16:	8b 00                	mov    (%eax),%eax
80107d18:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107d1d:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(pa == 0)
80107d20:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107d24:	75 0d                	jne    80107d33 <deallocuvm+0x8a>
        panic("kfree");
80107d26:	83 ec 0c             	sub    $0xc,%esp
80107d29:	68 65 aa 10 80       	push   $0x8010aa65
80107d2e:	e8 76 88 ff ff       	call   801005a9 <panic>
      char *v = P2V(pa);
80107d33:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107d36:	05 00 00 00 80       	add    $0x80000000,%eax
80107d3b:	89 45 e8             	mov    %eax,-0x18(%ebp)
      kfree(v);
80107d3e:	83 ec 0c             	sub    $0xc,%esp
80107d41:	ff 75 e8             	push   -0x18(%ebp)
80107d44:	e8 89 ae ff ff       	call   80102bd2 <kfree>
80107d49:	83 c4 10             	add    $0x10,%esp
      *pte = 0;
80107d4c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107d4f:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; a  < oldsz; a += PGSIZE){
80107d55:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107d5c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d5f:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107d62:	0f 82 6c ff ff ff    	jb     80107cd4 <deallocuvm+0x2b>
    }
  }
  return newsz;
80107d68:	8b 45 10             	mov    0x10(%ebp),%eax
}
80107d6b:	c9                   	leave
80107d6c:	c3                   	ret

80107d6d <freevm>:

// Free a page table and all the physical memory pages
// in the user part.
void
freevm(pde_t *pgdir)
{
80107d6d:	55                   	push   %ebp
80107d6e:	89 e5                	mov    %esp,%ebp
80107d70:	83 ec 18             	sub    $0x18,%esp
  uint i;

  if(pgdir == 0)
80107d73:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80107d77:	75 0d                	jne    80107d86 <freevm+0x19>
    panic("freevm: no pgdir");
80107d79:	83 ec 0c             	sub    $0xc,%esp
80107d7c:	68 6b aa 10 80       	push   $0x8010aa6b
80107d81:	e8 23 88 ff ff       	call   801005a9 <panic>
  deallocuvm(pgdir, KERNBASE, 0);
80107d86:	83 ec 04             	sub    $0x4,%esp
80107d89:	6a 00                	push   $0x0
80107d8b:	68 00 00 00 80       	push   $0x80000000
80107d90:	ff 75 08             	push   0x8(%ebp)
80107d93:	e8 11 ff ff ff       	call   80107ca9 <deallocuvm>
80107d98:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
80107d9b:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80107da2:	eb 48                	jmp    80107dec <freevm+0x7f>
    if(pgdir[i] & PTE_P){
80107da4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107da7:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107dae:	8b 45 08             	mov    0x8(%ebp),%eax
80107db1:	01 d0                	add    %edx,%eax
80107db3:	8b 00                	mov    (%eax),%eax
80107db5:	83 e0 01             	and    $0x1,%eax
80107db8:	85 c0                	test   %eax,%eax
80107dba:	74 2c                	je     80107de8 <freevm+0x7b>
      char * v = P2V(PTE_ADDR(pgdir[i]));
80107dbc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dbf:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107dc6:	8b 45 08             	mov    0x8(%ebp),%eax
80107dc9:	01 d0                	add    %edx,%eax
80107dcb:	8b 00                	mov    (%eax),%eax
80107dcd:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107dd2:	05 00 00 00 80       	add    $0x80000000,%eax
80107dd7:	89 45 f0             	mov    %eax,-0x10(%ebp)
      kfree(v);
80107dda:	83 ec 0c             	sub    $0xc,%esp
80107ddd:	ff 75 f0             	push   -0x10(%ebp)
80107de0:	e8 ed ad ff ff       	call   80102bd2 <kfree>
80107de5:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
80107de8:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80107dec:	81 7d f4 ff 03 00 00 	cmpl   $0x3ff,-0xc(%ebp)
80107df3:	76 af                	jbe    80107da4 <freevm+0x37>
    }
  }
  kfree((char*)pgdir);
80107df5:	83 ec 0c             	sub    $0xc,%esp
80107df8:	ff 75 08             	push   0x8(%ebp)
80107dfb:	e8 d2 ad ff ff       	call   80102bd2 <kfree>
80107e00:	83 c4 10             	add    $0x10,%esp
}
80107e03:	90                   	nop
80107e04:	c9                   	leave
80107e05:	c3                   	ret

80107e06 <clearpteu>:

// Clear PTE_U on a page. Used to create an inaccessible
// page beneath the user stack.
void
clearpteu(pde_t *pgdir, char *uva)
{
80107e06:	55                   	push   %ebp
80107e07:	89 e5                	mov    %esp,%ebp
80107e09:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80107e0c:	83 ec 04             	sub    $0x4,%esp
80107e0f:	6a 00                	push   $0x0
80107e11:	ff 75 0c             	push   0xc(%ebp)
80107e14:	ff 75 08             	push   0x8(%ebp)
80107e17:	e8 68 f8 ff ff       	call   80107684 <walkpgdir>
80107e1c:	83 c4 10             	add    $0x10,%esp
80107e1f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(pte == 0)
80107e22:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80107e26:	75 0d                	jne    80107e35 <clearpteu+0x2f>
    panic("clearpteu");
80107e28:	83 ec 0c             	sub    $0xc,%esp
80107e2b:	68 7c aa 10 80       	push   $0x8010aa7c
80107e30:	e8 74 87 ff ff       	call   801005a9 <panic>
  *pte &= ~PTE_U;
80107e35:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e38:	8b 00                	mov    (%eax),%eax
80107e3a:	83 e0 fb             	and    $0xfffffffb,%eax
80107e3d:	89 c2                	mov    %eax,%edx
80107e3f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e42:	89 10                	mov    %edx,(%eax)
}
80107e44:	90                   	nop
80107e45:	c9                   	leave
80107e46:	c3                   	ret

80107e47 <copyuvm>:

// Given a parent process's page table, create a copy
// of it for a child.
pde_t*
copyuvm(pde_t *pgdir, uint sz)
{
80107e47:	55                   	push   %ebp
80107e48:	89 e5                	mov    %esp,%ebp
80107e4a:	83 ec 28             	sub    $0x28,%esp
  pde_t *d;
  pte_t *pte;
  uint pa, i, flags;
  char *mem;

  if((d = setupkvm()) == 0)
80107e4d:	e8 58 f9 ff ff       	call   801077aa <setupkvm>
80107e52:	89 45 f0             	mov    %eax,-0x10(%ebp)
80107e55:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80107e59:	75 0a                	jne    80107e65 <copyuvm+0x1e>
    return 0;
80107e5b:	b8 00 00 00 00       	mov    $0x0,%eax
80107e60:	e9 eb 00 00 00       	jmp    80107f50 <copyuvm+0x109>
  for(i = 0; i < sz; i += PGSIZE){
80107e65:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80107e6c:	e9 b7 00 00 00       	jmp    80107f28 <copyuvm+0xe1>
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
80107e71:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e74:	83 ec 04             	sub    $0x4,%esp
80107e77:	6a 00                	push   $0x0
80107e79:	50                   	push   %eax
80107e7a:	ff 75 08             	push   0x8(%ebp)
80107e7d:	e8 02 f8 ff ff       	call   80107684 <walkpgdir>
80107e82:	83 c4 10             	add    $0x10,%esp
80107e85:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107e88:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107e8c:	75 0d                	jne    80107e9b <copyuvm+0x54>
      panic("copyuvm: pte should exist");
80107e8e:	83 ec 0c             	sub    $0xc,%esp
80107e91:	68 86 aa 10 80       	push   $0x8010aa86
80107e96:	e8 0e 87 ff ff       	call   801005a9 <panic>
    if(!(*pte & PTE_P))
80107e9b:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107e9e:	8b 00                	mov    (%eax),%eax
80107ea0:	83 e0 01             	and    $0x1,%eax
80107ea3:	85 c0                	test   %eax,%eax
80107ea5:	75 0d                	jne    80107eb4 <copyuvm+0x6d>
      panic("copyuvm: page not present");
80107ea7:	83 ec 0c             	sub    $0xc,%esp
80107eaa:	68 a0 aa 10 80       	push   $0x8010aaa0
80107eaf:	e8 f5 86 ff ff       	call   801005a9 <panic>
    pa = PTE_ADDR(*pte);
80107eb4:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107eb7:	8b 00                	mov    (%eax),%eax
80107eb9:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107ebe:	89 45 e8             	mov    %eax,-0x18(%ebp)
    flags = PTE_FLAGS(*pte);
80107ec1:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107ec4:	8b 00                	mov    (%eax),%eax
80107ec6:	25 ff 0f 00 00       	and    $0xfff,%eax
80107ecb:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if((mem = kalloc()) == 0)
80107ece:	e8 99 ad ff ff       	call   80102c6c <kalloc>
80107ed3:	89 45 e0             	mov    %eax,-0x20(%ebp)
80107ed6:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80107eda:	74 5d                	je     80107f39 <copyuvm+0xf2>
      goto bad;
    memmove(mem, (char*)P2V(pa), PGSIZE);
80107edc:	8b 45 e8             	mov    -0x18(%ebp),%eax
80107edf:	05 00 00 00 80       	add    $0x80000000,%eax
80107ee4:	83 ec 04             	sub    $0x4,%esp
80107ee7:	68 00 10 00 00       	push   $0x1000
80107eec:	50                   	push   %eax
80107eed:	ff 75 e0             	push   -0x20(%ebp)
80107ef0:	e8 02 d0 ff ff       	call   80104ef7 <memmove>
80107ef5:	83 c4 10             	add    $0x10,%esp
    if(mappages(d, (void*)i, PGSIZE, V2P(mem), flags) < 0)
80107ef8:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80107efb:	8b 45 e0             	mov    -0x20(%ebp),%eax
80107efe:	8d 88 00 00 00 80    	lea    -0x80000000(%eax),%ecx
80107f04:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f07:	83 ec 0c             	sub    $0xc,%esp
80107f0a:	52                   	push   %edx
80107f0b:	51                   	push   %ecx
80107f0c:	68 00 10 00 00       	push   $0x1000
80107f11:	50                   	push   %eax
80107f12:	ff 75 f0             	push   -0x10(%ebp)
80107f15:	e8 00 f8 ff ff       	call   8010771a <mappages>
80107f1a:	83 c4 20             	add    $0x20,%esp
80107f1d:	85 c0                	test   %eax,%eax
80107f1f:	78 1b                	js     80107f3c <copyuvm+0xf5>
  for(i = 0; i < sz; i += PGSIZE){
80107f21:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80107f28:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f2b:	3b 45 0c             	cmp    0xc(%ebp),%eax
80107f2e:	0f 82 3d ff ff ff    	jb     80107e71 <copyuvm+0x2a>
      goto bad;
  }
  return d;
80107f34:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107f37:	eb 17                	jmp    80107f50 <copyuvm+0x109>
      goto bad;
80107f39:	90                   	nop
80107f3a:	eb 01                	jmp    80107f3d <copyuvm+0xf6>
      goto bad;
80107f3c:	90                   	nop

bad:
  freevm(d);
80107f3d:	83 ec 0c             	sub    $0xc,%esp
80107f40:	ff 75 f0             	push   -0x10(%ebp)
80107f43:	e8 25 fe ff ff       	call   80107d6d <freevm>
80107f48:	83 c4 10             	add    $0x10,%esp
  return 0;
80107f4b:	b8 00 00 00 00       	mov    $0x0,%eax
}
80107f50:	c9                   	leave
80107f51:	c3                   	ret

80107f52 <uva2ka>:

//PAGEBREAK!
// Map user virtual address to kernel address.
char*
uva2ka(pde_t *pgdir, char *uva)
{
80107f52:	55                   	push   %ebp
80107f53:	89 e5                	mov    %esp,%ebp
80107f55:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80107f58:	83 ec 04             	sub    $0x4,%esp
80107f5b:	6a 00                	push   $0x0
80107f5d:	ff 75 0c             	push   0xc(%ebp)
80107f60:	ff 75 08             	push   0x8(%ebp)
80107f63:	e8 1c f7 ff ff       	call   80107684 <walkpgdir>
80107f68:	83 c4 10             	add    $0x10,%esp
80107f6b:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((*pte & PTE_P) == 0)
80107f6e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f71:	8b 00                	mov    (%eax),%eax
80107f73:	83 e0 01             	and    $0x1,%eax
80107f76:	85 c0                	test   %eax,%eax
80107f78:	75 07                	jne    80107f81 <uva2ka+0x2f>
    return 0;
80107f7a:	b8 00 00 00 00       	mov    $0x0,%eax
80107f7f:	eb 22                	jmp    80107fa3 <uva2ka+0x51>
  if((*pte & PTE_U) == 0)
80107f81:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f84:	8b 00                	mov    (%eax),%eax
80107f86:	83 e0 04             	and    $0x4,%eax
80107f89:	85 c0                	test   %eax,%eax
80107f8b:	75 07                	jne    80107f94 <uva2ka+0x42>
    return 0;
80107f8d:	b8 00 00 00 00       	mov    $0x0,%eax
80107f92:	eb 0f                	jmp    80107fa3 <uva2ka+0x51>
  return (char*)P2V(PTE_ADDR(*pte));
80107f94:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f97:	8b 00                	mov    (%eax),%eax
80107f99:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107f9e:	05 00 00 00 80       	add    $0x80000000,%eax
}
80107fa3:	c9                   	leave
80107fa4:	c3                   	ret

80107fa5 <copyout>:
// Copy len bytes from p to user address va in page table pgdir.
// Most useful when pgdir is not the current page table.
// uva2ka ensures this only works for PTE_U pages.
int
copyout(pde_t *pgdir, uint va, void *p, uint len)
{
80107fa5:	55                   	push   %ebp
80107fa6:	89 e5                	mov    %esp,%ebp
80107fa8:	83 ec 18             	sub    $0x18,%esp
  char *buf, *pa0;
  uint n, va0;

  buf = (char*)p;
80107fab:	8b 45 10             	mov    0x10(%ebp),%eax
80107fae:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(len > 0){
80107fb1:	eb 7f                	jmp    80108032 <copyout+0x8d>
    va0 = (uint)PGROUNDDOWN(va);
80107fb3:	8b 45 0c             	mov    0xc(%ebp),%eax
80107fb6:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107fbb:	89 45 ec             	mov    %eax,-0x14(%ebp)
    pa0 = uva2ka(pgdir, (char*)va0);
80107fbe:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107fc1:	83 ec 08             	sub    $0x8,%esp
80107fc4:	50                   	push   %eax
80107fc5:	ff 75 08             	push   0x8(%ebp)
80107fc8:	e8 85 ff ff ff       	call   80107f52 <uva2ka>
80107fcd:	83 c4 10             	add    $0x10,%esp
80107fd0:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(pa0 == 0)
80107fd3:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80107fd7:	75 07                	jne    80107fe0 <copyout+0x3b>
      return -1;
80107fd9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107fde:	eb 61                	jmp    80108041 <copyout+0x9c>
    n = PGSIZE - (va - va0);
80107fe0:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107fe3:	2b 45 0c             	sub    0xc(%ebp),%eax
80107fe6:	05 00 10 00 00       	add    $0x1000,%eax
80107feb:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(n > len)
80107fee:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107ff1:	39 45 14             	cmp    %eax,0x14(%ebp)
80107ff4:	73 06                	jae    80107ffc <copyout+0x57>
      n = len;
80107ff6:	8b 45 14             	mov    0x14(%ebp),%eax
80107ff9:	89 45 f0             	mov    %eax,-0x10(%ebp)
    memmove(pa0 + (va - va0), buf, n);
80107ffc:	8b 45 0c             	mov    0xc(%ebp),%eax
80107fff:	2b 45 ec             	sub    -0x14(%ebp),%eax
80108002:	89 c2                	mov    %eax,%edx
80108004:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108007:	01 d0                	add    %edx,%eax
80108009:	83 ec 04             	sub    $0x4,%esp
8010800c:	ff 75 f0             	push   -0x10(%ebp)
8010800f:	ff 75 f4             	push   -0xc(%ebp)
80108012:	50                   	push   %eax
80108013:	e8 df ce ff ff       	call   80104ef7 <memmove>
80108018:	83 c4 10             	add    $0x10,%esp
    len -= n;
8010801b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010801e:	29 45 14             	sub    %eax,0x14(%ebp)
    buf += n;
80108021:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108024:	01 45 f4             	add    %eax,-0xc(%ebp)
    va = va0 + PGSIZE;
80108027:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010802a:	05 00 10 00 00       	add    $0x1000,%eax
8010802f:	89 45 0c             	mov    %eax,0xc(%ebp)
  while(len > 0){
80108032:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
80108036:	0f 85 77 ff ff ff    	jne    80107fb3 <copyout+0xe>
  }
  return 0;
8010803c:	b8 00 00 00 00       	mov    $0x0,%eax
}
80108041:	c9                   	leave
80108042:	c3                   	ret

80108043 <mpinit_uefi>:

struct cpu cpus[NCPU];
int ncpu;
uchar ioapicid;
void mpinit_uefi(void)
{
80108043:	55                   	push   %ebp
80108044:	89 e5                	mov    %esp,%ebp
80108046:	83 ec 20             	sub    $0x20,%esp
  struct boot_param *boot_param = (struct boot_param *)P2V_WO(BOOTPARAM);
80108049:	c7 45 f8 00 00 05 80 	movl   $0x80050000,-0x8(%ebp)
  struct uefi_madt *madt = (struct uefi_madt*)(P2V_WO(boot_param->madt_addr));
80108050:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108053:	8b 40 08             	mov    0x8(%eax),%eax
80108056:	05 00 00 00 80       	add    $0x80000000,%eax
8010805b:	89 45 f4             	mov    %eax,-0xc(%ebp)

  uint i=sizeof(struct uefi_madt);
8010805e:	c7 45 fc 2c 00 00 00 	movl   $0x2c,-0x4(%ebp)
  struct uefi_lapic *lapic_entry;
  struct uefi_ioapic *ioapic;
  struct uefi_iso *iso;
  struct uefi_non_maskable_intr *non_mask_intr; 
  
  lapic = (uint *)(madt->lapic_addr);
80108065:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108068:	8b 40 24             	mov    0x24(%eax),%eax
8010806b:	a3 40 71 11 80       	mov    %eax,0x80117140
  ncpu = 0;
80108070:	c7 05 80 9d 11 80 00 	movl   $0x0,0x80119d80
80108077:	00 00 00 

  while(i<madt->len){
8010807a:	e9 bd 00 00 00       	jmp    8010813c <mpinit_uefi+0xf9>
    uchar *entry_type = ((uchar *)madt)+i;
8010807f:	8b 55 f4             	mov    -0xc(%ebp),%edx
80108082:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108085:	01 d0                	add    %edx,%eax
80108087:	89 45 f0             	mov    %eax,-0x10(%ebp)
    switch(*entry_type){
8010808a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010808d:	0f b6 00             	movzbl (%eax),%eax
80108090:	0f b6 c0             	movzbl %al,%eax
80108093:	83 f8 05             	cmp    $0x5,%eax
80108096:	0f 87 a0 00 00 00    	ja     8010813c <mpinit_uefi+0xf9>
8010809c:	8b 04 85 bc aa 10 80 	mov    -0x7fef5544(,%eax,4),%eax
801080a3:	ff e0                	jmp    *%eax
      case 0:
        lapic_entry = (struct uefi_lapic *)entry_type;
801080a5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801080a8:	89 45 e0             	mov    %eax,-0x20(%ebp)
        if(ncpu < NCPU) {
801080ab:	a1 80 9d 11 80       	mov    0x80119d80,%eax
801080b0:	83 f8 03             	cmp    $0x3,%eax
801080b3:	7f 28                	jg     801080dd <mpinit_uefi+0x9a>
          cpus[ncpu].apicid = lapic_entry->lapic_id;
801080b5:	8b 15 80 9d 11 80    	mov    0x80119d80,%edx
801080bb:	8b 45 e0             	mov    -0x20(%ebp),%eax
801080be:	0f b6 40 03          	movzbl 0x3(%eax),%eax
801080c2:	69 d2 b0 00 00 00    	imul   $0xb0,%edx,%edx
801080c8:	81 c2 c0 9a 11 80    	add    $0x80119ac0,%edx
801080ce:	88 02                	mov    %al,(%edx)
          ncpu++;
801080d0:	a1 80 9d 11 80       	mov    0x80119d80,%eax
801080d5:	83 c0 01             	add    $0x1,%eax
801080d8:	a3 80 9d 11 80       	mov    %eax,0x80119d80
        }
        i += lapic_entry->record_len;
801080dd:	8b 45 e0             	mov    -0x20(%ebp),%eax
801080e0:	0f b6 40 01          	movzbl 0x1(%eax),%eax
801080e4:	0f b6 c0             	movzbl %al,%eax
801080e7:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
801080ea:	eb 50                	jmp    8010813c <mpinit_uefi+0xf9>

      case 1:
        ioapic = (struct uefi_ioapic *)entry_type;
801080ec:	8b 45 f0             	mov    -0x10(%ebp),%eax
801080ef:	89 45 e4             	mov    %eax,-0x1c(%ebp)
        ioapicid = ioapic->ioapic_id;
801080f2:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801080f5:	0f b6 40 02          	movzbl 0x2(%eax),%eax
801080f9:	a2 84 9d 11 80       	mov    %al,0x80119d84
        i += ioapic->record_len;
801080fe:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108101:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80108105:	0f b6 c0             	movzbl %al,%eax
80108108:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
8010810b:	eb 2f                	jmp    8010813c <mpinit_uefi+0xf9>

      case 2:
        iso = (struct uefi_iso *)entry_type;
8010810d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108110:	89 45 e8             	mov    %eax,-0x18(%ebp)
        i += iso->record_len;
80108113:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108116:	0f b6 40 01          	movzbl 0x1(%eax),%eax
8010811a:	0f b6 c0             	movzbl %al,%eax
8010811d:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
80108120:	eb 1a                	jmp    8010813c <mpinit_uefi+0xf9>

      case 4:
        non_mask_intr = (struct uefi_non_maskable_intr *)entry_type;
80108122:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108125:	89 45 ec             	mov    %eax,-0x14(%ebp)
        i += non_mask_intr->record_len;
80108128:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010812b:	0f b6 40 01          	movzbl 0x1(%eax),%eax
8010812f:	0f b6 c0             	movzbl %al,%eax
80108132:	01 45 fc             	add    %eax,-0x4(%ebp)
        break;
80108135:	eb 05                	jmp    8010813c <mpinit_uefi+0xf9>

      case 5:
        i = i + 0xC;
80108137:	83 45 fc 0c          	addl   $0xc,-0x4(%ebp)
        break;
8010813b:	90                   	nop
  while(i<madt->len){
8010813c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010813f:	8b 40 04             	mov    0x4(%eax),%eax
80108142:	39 45 fc             	cmp    %eax,-0x4(%ebp)
80108145:	0f 82 34 ff ff ff    	jb     8010807f <mpinit_uefi+0x3c>
    }
  }

}
8010814b:	90                   	nop
8010814c:	90                   	nop
8010814d:	c9                   	leave
8010814e:	c3                   	ret

8010814f <inb>:
{
8010814f:	55                   	push   %ebp
80108150:	89 e5                	mov    %esp,%ebp
80108152:	83 ec 14             	sub    $0x14,%esp
80108155:	8b 45 08             	mov    0x8(%ebp),%eax
80108158:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010815c:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80108160:	89 c2                	mov    %eax,%edx
80108162:	ec                   	in     (%dx),%al
80108163:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80108166:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
8010816a:	c9                   	leave
8010816b:	c3                   	ret

8010816c <outb>:
{
8010816c:	55                   	push   %ebp
8010816d:	89 e5                	mov    %esp,%ebp
8010816f:	83 ec 08             	sub    $0x8,%esp
80108172:	8b 55 08             	mov    0x8(%ebp),%edx
80108175:	8b 45 0c             	mov    0xc(%ebp),%eax
80108178:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
8010817c:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010817f:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80108183:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80108187:	ee                   	out    %al,(%dx)
}
80108188:	90                   	nop
80108189:	c9                   	leave
8010818a:	c3                   	ret

8010818b <uart_debug>:
#include "proc.h"
#include "x86.h"

#define COM1    0x3f8

void uart_debug(char p){
8010818b:	55                   	push   %ebp
8010818c:	89 e5                	mov    %esp,%ebp
8010818e:	83 ec 28             	sub    $0x28,%esp
80108191:	8b 45 08             	mov    0x8(%ebp),%eax
80108194:	88 45 e4             	mov    %al,-0x1c(%ebp)
    // Turn off the FIFO
  outb(COM1+2, 0);
80108197:	6a 00                	push   $0x0
80108199:	68 fa 03 00 00       	push   $0x3fa
8010819e:	e8 c9 ff ff ff       	call   8010816c <outb>
801081a3:	83 c4 08             	add    $0x8,%esp

  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
801081a6:	68 80 00 00 00       	push   $0x80
801081ab:	68 fb 03 00 00       	push   $0x3fb
801081b0:	e8 b7 ff ff ff       	call   8010816c <outb>
801081b5:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
801081b8:	6a 0c                	push   $0xc
801081ba:	68 f8 03 00 00       	push   $0x3f8
801081bf:	e8 a8 ff ff ff       	call   8010816c <outb>
801081c4:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
801081c7:	6a 00                	push   $0x0
801081c9:	68 f9 03 00 00       	push   $0x3f9
801081ce:	e8 99 ff ff ff       	call   8010816c <outb>
801081d3:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
801081d6:	6a 03                	push   $0x3
801081d8:	68 fb 03 00 00       	push   $0x3fb
801081dd:	e8 8a ff ff ff       	call   8010816c <outb>
801081e2:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
801081e5:	6a 00                	push   $0x0
801081e7:	68 fc 03 00 00       	push   $0x3fc
801081ec:	e8 7b ff ff ff       	call   8010816c <outb>
801081f1:	83 c4 08             	add    $0x8,%esp

  for(int i=0;i<128 && !(inb(COM1+5) & 0x20); i++) microdelay(10);
801081f4:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801081fb:	eb 11                	jmp    8010820e <uart_debug+0x83>
801081fd:	83 ec 0c             	sub    $0xc,%esp
80108200:	6a 0a                	push   $0xa
80108202:	e8 f6 ad ff ff       	call   80102ffd <microdelay>
80108207:	83 c4 10             	add    $0x10,%esp
8010820a:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010820e:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
80108212:	7f 1a                	jg     8010822e <uart_debug+0xa3>
80108214:	83 ec 0c             	sub    $0xc,%esp
80108217:	68 fd 03 00 00       	push   $0x3fd
8010821c:	e8 2e ff ff ff       	call   8010814f <inb>
80108221:	83 c4 10             	add    $0x10,%esp
80108224:	0f b6 c0             	movzbl %al,%eax
80108227:	83 e0 20             	and    $0x20,%eax
8010822a:	85 c0                	test   %eax,%eax
8010822c:	74 cf                	je     801081fd <uart_debug+0x72>
  outb(COM1+0, p);
8010822e:	0f b6 45 e4          	movzbl -0x1c(%ebp),%eax
80108232:	0f b6 c0             	movzbl %al,%eax
80108235:	83 ec 08             	sub    $0x8,%esp
80108238:	50                   	push   %eax
80108239:	68 f8 03 00 00       	push   $0x3f8
8010823e:	e8 29 ff ff ff       	call   8010816c <outb>
80108243:	83 c4 10             	add    $0x10,%esp
}
80108246:	90                   	nop
80108247:	c9                   	leave
80108248:	c3                   	ret

80108249 <uart_debugs>:

void uart_debugs(char *p){
80108249:	55                   	push   %ebp
8010824a:	89 e5                	mov    %esp,%ebp
8010824c:	83 ec 08             	sub    $0x8,%esp
  while(*p){
8010824f:	eb 1b                	jmp    8010826c <uart_debugs+0x23>
    uart_debug(*p++);
80108251:	8b 45 08             	mov    0x8(%ebp),%eax
80108254:	8d 50 01             	lea    0x1(%eax),%edx
80108257:	89 55 08             	mov    %edx,0x8(%ebp)
8010825a:	0f b6 00             	movzbl (%eax),%eax
8010825d:	0f be c0             	movsbl %al,%eax
80108260:	83 ec 0c             	sub    $0xc,%esp
80108263:	50                   	push   %eax
80108264:	e8 22 ff ff ff       	call   8010818b <uart_debug>
80108269:	83 c4 10             	add    $0x10,%esp
  while(*p){
8010826c:	8b 45 08             	mov    0x8(%ebp),%eax
8010826f:	0f b6 00             	movzbl (%eax),%eax
80108272:	84 c0                	test   %al,%al
80108274:	75 db                	jne    80108251 <uart_debugs+0x8>
  }
}
80108276:	90                   	nop
80108277:	90                   	nop
80108278:	c9                   	leave
80108279:	c3                   	ret

8010827a <graphic_init>:
 * i%4 = 2 : red
 * i%4 = 3 : black
 */

struct gpu gpu;
void graphic_init(){
8010827a:	55                   	push   %ebp
8010827b:	89 e5                	mov    %esp,%ebp
8010827d:	83 ec 10             	sub    $0x10,%esp
  struct boot_param *boot_param = (struct boot_param *)P2V_WO(BOOTPARAM);
80108280:	c7 45 fc 00 00 05 80 	movl   $0x80050000,-0x4(%ebp)
  gpu.pvram_addr = boot_param->graphic_config.frame_base;
80108287:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010828a:	8b 50 14             	mov    0x14(%eax),%edx
8010828d:	8b 40 10             	mov    0x10(%eax),%eax
80108290:	a3 88 9d 11 80       	mov    %eax,0x80119d88
  gpu.vram_size = boot_param->graphic_config.frame_size;
80108295:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108298:	8b 50 1c             	mov    0x1c(%eax),%edx
8010829b:	8b 40 18             	mov    0x18(%eax),%eax
8010829e:	a3 90 9d 11 80       	mov    %eax,0x80119d90
  gpu.vvram_addr = DEVSPACE - gpu.vram_size;
801082a3:	a1 90 9d 11 80       	mov    0x80119d90,%eax
801082a8:	ba 00 00 00 fe       	mov    $0xfe000000,%edx
801082ad:	29 c2                	sub    %eax,%edx
801082af:	89 15 8c 9d 11 80    	mov    %edx,0x80119d8c
  gpu.horizontal_resolution = (uint)(boot_param->graphic_config.horizontal_resolution & 0xFFFFFFFF);
801082b5:	8b 45 fc             	mov    -0x4(%ebp),%eax
801082b8:	8b 50 24             	mov    0x24(%eax),%edx
801082bb:	8b 40 20             	mov    0x20(%eax),%eax
801082be:	a3 94 9d 11 80       	mov    %eax,0x80119d94
  gpu.vertical_resolution = (uint)(boot_param->graphic_config.vertical_resolution & 0xFFFFFFFF);
801082c3:	8b 45 fc             	mov    -0x4(%ebp),%eax
801082c6:	8b 50 2c             	mov    0x2c(%eax),%edx
801082c9:	8b 40 28             	mov    0x28(%eax),%eax
801082cc:	a3 98 9d 11 80       	mov    %eax,0x80119d98
  gpu.pixels_per_line = (uint)(boot_param->graphic_config.pixels_per_line & 0xFFFFFFFF);
801082d1:	8b 45 fc             	mov    -0x4(%ebp),%eax
801082d4:	8b 50 34             	mov    0x34(%eax),%edx
801082d7:	8b 40 30             	mov    0x30(%eax),%eax
801082da:	a3 9c 9d 11 80       	mov    %eax,0x80119d9c
}
801082df:	90                   	nop
801082e0:	c9                   	leave
801082e1:	c3                   	ret

801082e2 <graphic_draw_pixel>:

void graphic_draw_pixel(int x,int y,struct graphic_pixel * buffer){
801082e2:	55                   	push   %ebp
801082e3:	89 e5                	mov    %esp,%ebp
801082e5:	83 ec 10             	sub    $0x10,%esp
  int pixel_addr = (sizeof(struct graphic_pixel))*(y*gpu.pixels_per_line + x);
801082e8:	8b 15 9c 9d 11 80    	mov    0x80119d9c,%edx
801082ee:	8b 45 0c             	mov    0xc(%ebp),%eax
801082f1:	0f af d0             	imul   %eax,%edx
801082f4:	8b 45 08             	mov    0x8(%ebp),%eax
801082f7:	01 d0                	add    %edx,%eax
801082f9:	c1 e0 02             	shl    $0x2,%eax
801082fc:	89 45 fc             	mov    %eax,-0x4(%ebp)
  struct graphic_pixel *pixel = (struct graphic_pixel *)(gpu.vvram_addr + pixel_addr);
801082ff:	8b 15 8c 9d 11 80    	mov    0x80119d8c,%edx
80108305:	8b 45 fc             	mov    -0x4(%ebp),%eax
80108308:	01 d0                	add    %edx,%eax
8010830a:	89 45 f8             	mov    %eax,-0x8(%ebp)
  pixel->blue = buffer->blue;
8010830d:	8b 45 10             	mov    0x10(%ebp),%eax
80108310:	0f b6 10             	movzbl (%eax),%edx
80108313:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108316:	88 10                	mov    %dl,(%eax)
  pixel->green = buffer->green;
80108318:	8b 45 10             	mov    0x10(%ebp),%eax
8010831b:	0f b6 50 01          	movzbl 0x1(%eax),%edx
8010831f:	8b 45 f8             	mov    -0x8(%ebp),%eax
80108322:	88 50 01             	mov    %dl,0x1(%eax)
  pixel->red = buffer->red;
80108325:	8b 45 10             	mov    0x10(%ebp),%eax
80108328:	0f b6 50 02          	movzbl 0x2(%eax),%edx
8010832c:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010832f:	88 50 02             	mov    %dl,0x2(%eax)
}
80108332:	90                   	nop
80108333:	c9                   	leave
80108334:	c3                   	ret

80108335 <graphic_scroll_up>:

void graphic_scroll_up(int height){
80108335:	55                   	push   %ebp
80108336:	89 e5                	mov    %esp,%ebp
80108338:	83 ec 18             	sub    $0x18,%esp
  int addr_diff = (sizeof(struct graphic_pixel))*gpu.pixels_per_line*height;
8010833b:	8b 15 9c 9d 11 80    	mov    0x80119d9c,%edx
80108341:	8b 45 08             	mov    0x8(%ebp),%eax
80108344:	0f af c2             	imul   %edx,%eax
80108347:	c1 e0 02             	shl    $0x2,%eax
8010834a:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memmove((unsigned int *)gpu.vvram_addr,(unsigned int *)(gpu.vvram_addr + addr_diff),gpu.vram_size - addr_diff);
8010834d:	8b 15 90 9d 11 80    	mov    0x80119d90,%edx
80108353:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108356:	29 c2                	sub    %eax,%edx
80108358:	8b 0d 8c 9d 11 80    	mov    0x80119d8c,%ecx
8010835e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108361:	01 c8                	add    %ecx,%eax
80108363:	89 c1                	mov    %eax,%ecx
80108365:	a1 8c 9d 11 80       	mov    0x80119d8c,%eax
8010836a:	83 ec 04             	sub    $0x4,%esp
8010836d:	52                   	push   %edx
8010836e:	51                   	push   %ecx
8010836f:	50                   	push   %eax
80108370:	e8 82 cb ff ff       	call   80104ef7 <memmove>
80108375:	83 c4 10             	add    $0x10,%esp
  memset((unsigned int *)(gpu.vvram_addr + gpu.vram_size - addr_diff),0,addr_diff);
80108378:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010837b:	8b 0d 8c 9d 11 80    	mov    0x80119d8c,%ecx
80108381:	8b 15 90 9d 11 80    	mov    0x80119d90,%edx
80108387:	01 d1                	add    %edx,%ecx
80108389:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010838c:	29 d1                	sub    %edx,%ecx
8010838e:	89 ca                	mov    %ecx,%edx
80108390:	83 ec 04             	sub    $0x4,%esp
80108393:	50                   	push   %eax
80108394:	6a 00                	push   $0x0
80108396:	52                   	push   %edx
80108397:	e8 9c ca ff ff       	call   80104e38 <memset>
8010839c:	83 c4 10             	add    $0x10,%esp
}
8010839f:	90                   	nop
801083a0:	c9                   	leave
801083a1:	c3                   	ret

801083a2 <font_render>:
#include "font.h"


struct graphic_pixel black_pixel = {0x0,0x0,0x0,0x0};
struct graphic_pixel white_pixel = {0xFF,0xFF,0xFF,0x0};
void font_render(int x,int y,int index){
801083a2:	55                   	push   %ebp
801083a3:	89 e5                	mov    %esp,%ebp
801083a5:	53                   	push   %ebx
801083a6:	83 ec 14             	sub    $0x14,%esp
  int bin;
  for(int i=0;i<30;i++){
801083a9:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801083b0:	e9 b1 00 00 00       	jmp    80108466 <font_render+0xc4>
    for(int j=14;j>-1;j--){
801083b5:	c7 45 f0 0e 00 00 00 	movl   $0xe,-0x10(%ebp)
801083bc:	e9 97 00 00 00       	jmp    80108458 <font_render+0xb6>
      bin = (font_bin[index-0x20][i])&(1 << j);
801083c1:	8b 45 10             	mov    0x10(%ebp),%eax
801083c4:	83 e8 20             	sub    $0x20,%eax
801083c7:	6b d0 1e             	imul   $0x1e,%eax,%edx
801083ca:	8b 45 f4             	mov    -0xc(%ebp),%eax
801083cd:	01 d0                	add    %edx,%eax
801083cf:	0f b7 84 00 e0 aa 10 	movzwl -0x7fef5520(%eax,%eax,1),%eax
801083d6:	80 
801083d7:	0f b7 d0             	movzwl %ax,%edx
801083da:	8b 45 f0             	mov    -0x10(%ebp),%eax
801083dd:	bb 01 00 00 00       	mov    $0x1,%ebx
801083e2:	89 c1                	mov    %eax,%ecx
801083e4:	d3 e3                	shl    %cl,%ebx
801083e6:	89 d8                	mov    %ebx,%eax
801083e8:	21 d0                	and    %edx,%eax
801083ea:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(bin == (1 << j)){
801083ed:	8b 45 f0             	mov    -0x10(%ebp),%eax
801083f0:	ba 01 00 00 00       	mov    $0x1,%edx
801083f5:	89 c1                	mov    %eax,%ecx
801083f7:	d3 e2                	shl    %cl,%edx
801083f9:	89 d0                	mov    %edx,%eax
801083fb:	39 45 ec             	cmp    %eax,-0x14(%ebp)
801083fe:	75 2b                	jne    8010842b <font_render+0x89>
        graphic_draw_pixel(x+(14-j),y+i,&white_pixel);
80108400:	8b 55 0c             	mov    0xc(%ebp),%edx
80108403:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108406:	01 c2                	add    %eax,%edx
80108408:	b8 0e 00 00 00       	mov    $0xe,%eax
8010840d:	2b 45 f0             	sub    -0x10(%ebp),%eax
80108410:	89 c1                	mov    %eax,%ecx
80108412:	8b 45 08             	mov    0x8(%ebp),%eax
80108415:	01 c8                	add    %ecx,%eax
80108417:	83 ec 04             	sub    $0x4,%esp
8010841a:	68 e0 f4 10 80       	push   $0x8010f4e0
8010841f:	52                   	push   %edx
80108420:	50                   	push   %eax
80108421:	e8 bc fe ff ff       	call   801082e2 <graphic_draw_pixel>
80108426:	83 c4 10             	add    $0x10,%esp
80108429:	eb 29                	jmp    80108454 <font_render+0xb2>
      } else {
        graphic_draw_pixel(x+(14-j),y+i,&black_pixel);
8010842b:	8b 55 0c             	mov    0xc(%ebp),%edx
8010842e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108431:	01 c2                	add    %eax,%edx
80108433:	b8 0e 00 00 00       	mov    $0xe,%eax
80108438:	2b 45 f0             	sub    -0x10(%ebp),%eax
8010843b:	89 c1                	mov    %eax,%ecx
8010843d:	8b 45 08             	mov    0x8(%ebp),%eax
80108440:	01 c8                	add    %ecx,%eax
80108442:	83 ec 04             	sub    $0x4,%esp
80108445:	68 a0 9d 11 80       	push   $0x80119da0
8010844a:	52                   	push   %edx
8010844b:	50                   	push   %eax
8010844c:	e8 91 fe ff ff       	call   801082e2 <graphic_draw_pixel>
80108451:	83 c4 10             	add    $0x10,%esp
    for(int j=14;j>-1;j--){
80108454:	83 6d f0 01          	subl   $0x1,-0x10(%ebp)
80108458:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010845c:	0f 89 5f ff ff ff    	jns    801083c1 <font_render+0x1f>
  for(int i=0;i<30;i++){
80108462:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80108466:	83 7d f4 1d          	cmpl   $0x1d,-0xc(%ebp)
8010846a:	0f 8e 45 ff ff ff    	jle    801083b5 <font_render+0x13>
      }
    }
  }
}
80108470:	90                   	nop
80108471:	90                   	nop
80108472:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108475:	c9                   	leave
80108476:	c3                   	ret

80108477 <font_render_string>:

void font_render_string(char *string,int row){
80108477:	55                   	push   %ebp
80108478:	89 e5                	mov    %esp,%ebp
8010847a:	53                   	push   %ebx
8010847b:	83 ec 14             	sub    $0x14,%esp
  int i = 0;
8010847e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  while(string[i] && i < 52){
80108485:	eb 33                	jmp    801084ba <font_render_string+0x43>
    font_render(i*15+2,row*30,string[i]);
80108487:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010848a:	8b 45 08             	mov    0x8(%ebp),%eax
8010848d:	01 d0                	add    %edx,%eax
8010848f:	0f b6 00             	movzbl (%eax),%eax
80108492:	0f be d8             	movsbl %al,%ebx
80108495:	8b 45 0c             	mov    0xc(%ebp),%eax
80108498:	6b c8 1e             	imul   $0x1e,%eax,%ecx
8010849b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010849e:	89 d0                	mov    %edx,%eax
801084a0:	c1 e0 04             	shl    $0x4,%eax
801084a3:	29 d0                	sub    %edx,%eax
801084a5:	83 c0 02             	add    $0x2,%eax
801084a8:	83 ec 04             	sub    $0x4,%esp
801084ab:	53                   	push   %ebx
801084ac:	51                   	push   %ecx
801084ad:	50                   	push   %eax
801084ae:	e8 ef fe ff ff       	call   801083a2 <font_render>
801084b3:	83 c4 10             	add    $0x10,%esp
    i++;
801084b6:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
  while(string[i] && i < 52){
801084ba:	8b 55 f4             	mov    -0xc(%ebp),%edx
801084bd:	8b 45 08             	mov    0x8(%ebp),%eax
801084c0:	01 d0                	add    %edx,%eax
801084c2:	0f b6 00             	movzbl (%eax),%eax
801084c5:	84 c0                	test   %al,%al
801084c7:	74 06                	je     801084cf <font_render_string+0x58>
801084c9:	83 7d f4 33          	cmpl   $0x33,-0xc(%ebp)
801084cd:	7e b8                	jle    80108487 <font_render_string+0x10>
  }
}
801084cf:	90                   	nop
801084d0:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801084d3:	c9                   	leave
801084d4:	c3                   	ret

801084d5 <pci_init>:
#include "pci.h"
#include "defs.h"
#include "types.h"
#include "i8254.h"

void pci_init(){
801084d5:	55                   	push   %ebp
801084d6:	89 e5                	mov    %esp,%ebp
801084d8:	53                   	push   %ebx
801084d9:	83 ec 14             	sub    $0x14,%esp
  uint data;
  for(int i=0;i<256;i++){
801084dc:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801084e3:	eb 6b                	jmp    80108550 <pci_init+0x7b>
    for(int j=0;j<32;j++){
801084e5:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801084ec:	eb 58                	jmp    80108546 <pci_init+0x71>
      for(int k=0;k<8;k++){
801084ee:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
801084f5:	eb 45                	jmp    8010853c <pci_init+0x67>
      pci_access_config(i,j,k,0,&data);
801084f7:	8b 4d ec             	mov    -0x14(%ebp),%ecx
801084fa:	8b 55 f0             	mov    -0x10(%ebp),%edx
801084fd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108500:	83 ec 0c             	sub    $0xc,%esp
80108503:	8d 5d e8             	lea    -0x18(%ebp),%ebx
80108506:	53                   	push   %ebx
80108507:	6a 00                	push   $0x0
80108509:	51                   	push   %ecx
8010850a:	52                   	push   %edx
8010850b:	50                   	push   %eax
8010850c:	e8 b0 00 00 00       	call   801085c1 <pci_access_config>
80108511:	83 c4 20             	add    $0x20,%esp
      if((data&0xFFFF) != 0xFFFF){
80108514:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108517:	0f b7 c0             	movzwl %ax,%eax
8010851a:	3d ff ff 00 00       	cmp    $0xffff,%eax
8010851f:	74 17                	je     80108538 <pci_init+0x63>
        pci_init_device(i,j,k);
80108521:	8b 4d ec             	mov    -0x14(%ebp),%ecx
80108524:	8b 55 f0             	mov    -0x10(%ebp),%edx
80108527:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010852a:	83 ec 04             	sub    $0x4,%esp
8010852d:	51                   	push   %ecx
8010852e:	52                   	push   %edx
8010852f:	50                   	push   %eax
80108530:	e8 37 01 00 00       	call   8010866c <pci_init_device>
80108535:	83 c4 10             	add    $0x10,%esp
      for(int k=0;k<8;k++){
80108538:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
8010853c:	83 7d ec 07          	cmpl   $0x7,-0x14(%ebp)
80108540:	7e b5                	jle    801084f7 <pci_init+0x22>
    for(int j=0;j<32;j++){
80108542:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80108546:	83 7d f0 1f          	cmpl   $0x1f,-0x10(%ebp)
8010854a:	7e a2                	jle    801084ee <pci_init+0x19>
  for(int i=0;i<256;i++){
8010854c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80108550:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80108557:	7e 8c                	jle    801084e5 <pci_init+0x10>
      }
      }
    }
  }
}
80108559:	90                   	nop
8010855a:	90                   	nop
8010855b:	8b 5d fc             	mov    -0x4(%ebp),%ebx
8010855e:	c9                   	leave
8010855f:	c3                   	ret

80108560 <pci_write_config>:

void pci_write_config(uint config){
80108560:	55                   	push   %ebp
80108561:	89 e5                	mov    %esp,%ebp
  asm("mov $0xCF8,%%edx\n\t"
80108563:	8b 45 08             	mov    0x8(%ebp),%eax
80108566:	ba f8 0c 00 00       	mov    $0xcf8,%edx
8010856b:	89 c0                	mov    %eax,%eax
8010856d:	ef                   	out    %eax,(%dx)
      "mov %0,%%eax\n\t"
      "out %%eax,%%dx\n\t"
      : :"r"(config));
}
8010856e:	90                   	nop
8010856f:	5d                   	pop    %ebp
80108570:	c3                   	ret

80108571 <pci_write_data>:

void pci_write_data(uint config){
80108571:	55                   	push   %ebp
80108572:	89 e5                	mov    %esp,%ebp
  asm("mov $0xCFC,%%edx\n\t"
80108574:	8b 45 08             	mov    0x8(%ebp),%eax
80108577:	ba fc 0c 00 00       	mov    $0xcfc,%edx
8010857c:	89 c0                	mov    %eax,%eax
8010857e:	ef                   	out    %eax,(%dx)
      "mov %0,%%eax\n\t"
      "out %%eax,%%dx\n\t"
      : :"r"(config));
}
8010857f:	90                   	nop
80108580:	5d                   	pop    %ebp
80108581:	c3                   	ret

80108582 <pci_read_config>:
uint pci_read_config(){
80108582:	55                   	push   %ebp
80108583:	89 e5                	mov    %esp,%ebp
80108585:	83 ec 18             	sub    $0x18,%esp
  uint data;
  asm("mov $0xCFC,%%edx\n\t"
80108588:	ba fc 0c 00 00       	mov    $0xcfc,%edx
8010858d:	ed                   	in     (%dx),%eax
8010858e:	89 45 f4             	mov    %eax,-0xc(%ebp)
      "in %%dx,%%eax\n\t"
      "mov %%eax,%0"
      :"=m"(data):);
  microdelay(200);
80108591:	83 ec 0c             	sub    $0xc,%esp
80108594:	68 c8 00 00 00       	push   $0xc8
80108599:	e8 5f aa ff ff       	call   80102ffd <microdelay>
8010859e:	83 c4 10             	add    $0x10,%esp
  return data;
801085a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801085a4:	c9                   	leave
801085a5:	c3                   	ret

801085a6 <pci_test>:


void pci_test(){
801085a6:	55                   	push   %ebp
801085a7:	89 e5                	mov    %esp,%ebp
801085a9:	83 ec 10             	sub    $0x10,%esp
  uint data = 0x80001804;
801085ac:	c7 45 fc 04 18 00 80 	movl   $0x80001804,-0x4(%ebp)
  pci_write_config(data);
801085b3:	ff 75 fc             	push   -0x4(%ebp)
801085b6:	e8 a5 ff ff ff       	call   80108560 <pci_write_config>
801085bb:	83 c4 04             	add    $0x4,%esp
}
801085be:	90                   	nop
801085bf:	c9                   	leave
801085c0:	c3                   	ret

801085c1 <pci_access_config>:

void pci_access_config(uint bus_num,uint device_num,uint function_num,uint reg_addr,uint *data){
801085c1:	55                   	push   %ebp
801085c2:	89 e5                	mov    %esp,%ebp
801085c4:	83 ec 18             	sub    $0x18,%esp
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
801085c7:	8b 45 08             	mov    0x8(%ebp),%eax
801085ca:	c1 e0 10             	shl    $0x10,%eax
801085cd:	25 00 00 ff 00       	and    $0xff0000,%eax
801085d2:	89 c2                	mov    %eax,%edx
801085d4:	8b 45 0c             	mov    0xc(%ebp),%eax
801085d7:	c1 e0 0b             	shl    $0xb,%eax
801085da:	0f b7 c0             	movzwl %ax,%eax
801085dd:	09 c2                	or     %eax,%edx
801085df:	8b 45 10             	mov    0x10(%ebp),%eax
801085e2:	c1 e0 08             	shl    $0x8,%eax
801085e5:	25 00 07 00 00       	and    $0x700,%eax
801085ea:	09 c2                	or     %eax,%edx
    (reg_addr & 0xFC) | 0x80000000;
801085ec:	8b 45 14             	mov    0x14(%ebp),%eax
801085ef:	25 fc 00 00 00       	and    $0xfc,%eax
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
801085f4:	09 d0                	or     %edx,%eax
801085f6:	0d 00 00 00 80       	or     $0x80000000,%eax
801085fb:	89 45 f4             	mov    %eax,-0xc(%ebp)
  pci_write_config(config_addr);
801085fe:	ff 75 f4             	push   -0xc(%ebp)
80108601:	e8 5a ff ff ff       	call   80108560 <pci_write_config>
80108606:	83 c4 04             	add    $0x4,%esp
  *data = pci_read_config();
80108609:	e8 74 ff ff ff       	call   80108582 <pci_read_config>
8010860e:	8b 55 18             	mov    0x18(%ebp),%edx
80108611:	89 02                	mov    %eax,(%edx)
}
80108613:	90                   	nop
80108614:	c9                   	leave
80108615:	c3                   	ret

80108616 <pci_write_config_register>:

void pci_write_config_register(uint bus_num,uint device_num,uint function_num,uint reg_addr,uint data){
80108616:	55                   	push   %ebp
80108617:	89 e5                	mov    %esp,%ebp
80108619:	83 ec 10             	sub    $0x10,%esp
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
8010861c:	8b 45 08             	mov    0x8(%ebp),%eax
8010861f:	c1 e0 10             	shl    $0x10,%eax
80108622:	25 00 00 ff 00       	and    $0xff0000,%eax
80108627:	89 c2                	mov    %eax,%edx
80108629:	8b 45 0c             	mov    0xc(%ebp),%eax
8010862c:	c1 e0 0b             	shl    $0xb,%eax
8010862f:	0f b7 c0             	movzwl %ax,%eax
80108632:	09 c2                	or     %eax,%edx
80108634:	8b 45 10             	mov    0x10(%ebp),%eax
80108637:	c1 e0 08             	shl    $0x8,%eax
8010863a:	25 00 07 00 00       	and    $0x700,%eax
8010863f:	09 c2                	or     %eax,%edx
    (reg_addr & 0xFC) | 0x80000000;
80108641:	8b 45 14             	mov    0x14(%ebp),%eax
80108644:	25 fc 00 00 00       	and    $0xfc,%eax
  uint config_addr = ((bus_num & 0xFF)<<16) | ((device_num & 0x1F)<<11) | ((function_num & 0x7)<<8) |
80108649:	09 d0                	or     %edx,%eax
8010864b:	0d 00 00 00 80       	or     $0x80000000,%eax
80108650:	89 45 fc             	mov    %eax,-0x4(%ebp)
  pci_write_config(config_addr);
80108653:	ff 75 fc             	push   -0x4(%ebp)
80108656:	e8 05 ff ff ff       	call   80108560 <pci_write_config>
8010865b:	83 c4 04             	add    $0x4,%esp
  pci_write_data(data);
8010865e:	ff 75 18             	push   0x18(%ebp)
80108661:	e8 0b ff ff ff       	call   80108571 <pci_write_data>
80108666:	83 c4 04             	add    $0x4,%esp
}
80108669:	90                   	nop
8010866a:	c9                   	leave
8010866b:	c3                   	ret

8010866c <pci_init_device>:

struct pci_dev dev;
void pci_init_device(uint bus_num,uint device_num,uint function_num){
8010866c:	55                   	push   %ebp
8010866d:	89 e5                	mov    %esp,%ebp
8010866f:	53                   	push   %ebx
80108670:	83 ec 14             	sub    $0x14,%esp
  uint data;
  dev.bus_num = bus_num;
80108673:	8b 45 08             	mov    0x8(%ebp),%eax
80108676:	a2 a4 9d 11 80       	mov    %al,0x80119da4
  dev.device_num = device_num;
8010867b:	8b 45 0c             	mov    0xc(%ebp),%eax
8010867e:	a2 a5 9d 11 80       	mov    %al,0x80119da5
  dev.function_num = function_num;
80108683:	8b 45 10             	mov    0x10(%ebp),%eax
80108686:	a2 a6 9d 11 80       	mov    %al,0x80119da6
  cprintf("PCI Device Found Bus:0x%x Device:0x%x Function:%x\n",bus_num,device_num,function_num);
8010868b:	ff 75 10             	push   0x10(%ebp)
8010868e:	ff 75 0c             	push   0xc(%ebp)
80108691:	ff 75 08             	push   0x8(%ebp)
80108694:	68 24 c1 10 80       	push   $0x8010c124
80108699:	e8 56 7d ff ff       	call   801003f4 <cprintf>
8010869e:	83 c4 10             	add    $0x10,%esp
  
  pci_access_config(bus_num,device_num,function_num,0,&data);
801086a1:	83 ec 0c             	sub    $0xc,%esp
801086a4:	8d 45 ec             	lea    -0x14(%ebp),%eax
801086a7:	50                   	push   %eax
801086a8:	6a 00                	push   $0x0
801086aa:	ff 75 10             	push   0x10(%ebp)
801086ad:	ff 75 0c             	push   0xc(%ebp)
801086b0:	ff 75 08             	push   0x8(%ebp)
801086b3:	e8 09 ff ff ff       	call   801085c1 <pci_access_config>
801086b8:	83 c4 20             	add    $0x20,%esp
  uint device_id = data>>16;
801086bb:	8b 45 ec             	mov    -0x14(%ebp),%eax
801086be:	c1 e8 10             	shr    $0x10,%eax
801086c1:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint vendor_id = data&0xFFFF;
801086c4:	8b 45 ec             	mov    -0x14(%ebp),%eax
801086c7:	25 ff ff 00 00       	and    $0xffff,%eax
801086cc:	89 45 f0             	mov    %eax,-0x10(%ebp)
  dev.device_id = device_id;
801086cf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801086d2:	a3 a8 9d 11 80       	mov    %eax,0x80119da8
  dev.vendor_id = vendor_id;
801086d7:	8b 45 f0             	mov    -0x10(%ebp),%eax
801086da:	a3 ac 9d 11 80       	mov    %eax,0x80119dac
  cprintf("  Device ID:0x%x  Vendor ID:0x%x\n",device_id,vendor_id);
801086df:	83 ec 04             	sub    $0x4,%esp
801086e2:	ff 75 f0             	push   -0x10(%ebp)
801086e5:	ff 75 f4             	push   -0xc(%ebp)
801086e8:	68 58 c1 10 80       	push   $0x8010c158
801086ed:	e8 02 7d ff ff       	call   801003f4 <cprintf>
801086f2:	83 c4 10             	add    $0x10,%esp
  
  pci_access_config(bus_num,device_num,function_num,0x8,&data);
801086f5:	83 ec 0c             	sub    $0xc,%esp
801086f8:	8d 45 ec             	lea    -0x14(%ebp),%eax
801086fb:	50                   	push   %eax
801086fc:	6a 08                	push   $0x8
801086fe:	ff 75 10             	push   0x10(%ebp)
80108701:	ff 75 0c             	push   0xc(%ebp)
80108704:	ff 75 08             	push   0x8(%ebp)
80108707:	e8 b5 fe ff ff       	call   801085c1 <pci_access_config>
8010870c:	83 c4 20             	add    $0x20,%esp
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
8010870f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108712:	0f b6 c8             	movzbl %al,%ecx
      data>>24,(data>>16)&0xFF,(data>>8)&0xFF,data&0xFF);
80108715:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108718:	c1 e8 08             	shr    $0x8,%eax
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
8010871b:	0f b6 d0             	movzbl %al,%edx
      data>>24,(data>>16)&0xFF,(data>>8)&0xFF,data&0xFF);
8010871e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108721:	c1 e8 10             	shr    $0x10,%eax
  cprintf("  Base Class:0x%x  Sub Class:0x%x  Interface:0x%x  Revision ID:0x%x\n",
80108724:	0f b6 c0             	movzbl %al,%eax
80108727:	8b 5d ec             	mov    -0x14(%ebp),%ebx
8010872a:	c1 eb 18             	shr    $0x18,%ebx
8010872d:	83 ec 0c             	sub    $0xc,%esp
80108730:	51                   	push   %ecx
80108731:	52                   	push   %edx
80108732:	50                   	push   %eax
80108733:	53                   	push   %ebx
80108734:	68 7c c1 10 80       	push   $0x8010c17c
80108739:	e8 b6 7c ff ff       	call   801003f4 <cprintf>
8010873e:	83 c4 20             	add    $0x20,%esp
  dev.base_class = data>>24;
80108741:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108744:	c1 e8 18             	shr    $0x18,%eax
80108747:	a2 b0 9d 11 80       	mov    %al,0x80119db0
  dev.sub_class = (data>>16)&0xFF;
8010874c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010874f:	c1 e8 10             	shr    $0x10,%eax
80108752:	a2 b1 9d 11 80       	mov    %al,0x80119db1
  dev.interface = (data>>8)&0xFF;
80108757:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010875a:	c1 e8 08             	shr    $0x8,%eax
8010875d:	a2 b2 9d 11 80       	mov    %al,0x80119db2
  dev.revision_id = data&0xFF;
80108762:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108765:	a2 b3 9d 11 80       	mov    %al,0x80119db3
  
  pci_access_config(bus_num,device_num,function_num,0x10,&data);
8010876a:	83 ec 0c             	sub    $0xc,%esp
8010876d:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108770:	50                   	push   %eax
80108771:	6a 10                	push   $0x10
80108773:	ff 75 10             	push   0x10(%ebp)
80108776:	ff 75 0c             	push   0xc(%ebp)
80108779:	ff 75 08             	push   0x8(%ebp)
8010877c:	e8 40 fe ff ff       	call   801085c1 <pci_access_config>
80108781:	83 c4 20             	add    $0x20,%esp
  dev.bar0 = data;
80108784:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108787:	a3 b4 9d 11 80       	mov    %eax,0x80119db4
  pci_access_config(bus_num,device_num,function_num,0x14,&data);
8010878c:	83 ec 0c             	sub    $0xc,%esp
8010878f:	8d 45 ec             	lea    -0x14(%ebp),%eax
80108792:	50                   	push   %eax
80108793:	6a 14                	push   $0x14
80108795:	ff 75 10             	push   0x10(%ebp)
80108798:	ff 75 0c             	push   0xc(%ebp)
8010879b:	ff 75 08             	push   0x8(%ebp)
8010879e:	e8 1e fe ff ff       	call   801085c1 <pci_access_config>
801087a3:	83 c4 20             	add    $0x20,%esp
  dev.bar1 = data;
801087a6:	8b 45 ec             	mov    -0x14(%ebp),%eax
801087a9:	a3 b8 9d 11 80       	mov    %eax,0x80119db8
  if(device_id == I8254_DEVICE_ID && vendor_id == I8254_VENDOR_ID){
801087ae:	81 7d f4 0e 10 00 00 	cmpl   $0x100e,-0xc(%ebp)
801087b5:	75 5a                	jne    80108811 <pci_init_device+0x1a5>
801087b7:	81 7d f0 86 80 00 00 	cmpl   $0x8086,-0x10(%ebp)
801087be:	75 51                	jne    80108811 <pci_init_device+0x1a5>
    cprintf("E1000 Ethernet NIC Found\n");
801087c0:	83 ec 0c             	sub    $0xc,%esp
801087c3:	68 c1 c1 10 80       	push   $0x8010c1c1
801087c8:	e8 27 7c ff ff       	call   801003f4 <cprintf>
801087cd:	83 c4 10             	add    $0x10,%esp
    pci_access_config(bus_num,device_num,function_num,0xF0,&data);
801087d0:	83 ec 0c             	sub    $0xc,%esp
801087d3:	8d 45 ec             	lea    -0x14(%ebp),%eax
801087d6:	50                   	push   %eax
801087d7:	68 f0 00 00 00       	push   $0xf0
801087dc:	ff 75 10             	push   0x10(%ebp)
801087df:	ff 75 0c             	push   0xc(%ebp)
801087e2:	ff 75 08             	push   0x8(%ebp)
801087e5:	e8 d7 fd ff ff       	call   801085c1 <pci_access_config>
801087ea:	83 c4 20             	add    $0x20,%esp
    cprintf("Message Control:%x\n",data);
801087ed:	8b 45 ec             	mov    -0x14(%ebp),%eax
801087f0:	83 ec 08             	sub    $0x8,%esp
801087f3:	50                   	push   %eax
801087f4:	68 db c1 10 80       	push   $0x8010c1db
801087f9:	e8 f6 7b ff ff       	call   801003f4 <cprintf>
801087fe:	83 c4 10             	add    $0x10,%esp
    i8254_init(&dev);
80108801:	83 ec 0c             	sub    $0xc,%esp
80108804:	68 a4 9d 11 80       	push   $0x80119da4
80108809:	e8 09 00 00 00       	call   80108817 <i8254_init>
8010880e:	83 c4 10             	add    $0x10,%esp
  }
}
80108811:	90                   	nop
80108812:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108815:	c9                   	leave
80108816:	c3                   	ret

80108817 <i8254_init>:

uint base_addr;
uchar mac_addr[6] = {0};
uchar my_ip[4] = {10,0,1,10}; 
uint *intr_addr;
void i8254_init(struct pci_dev *dev){
80108817:	55                   	push   %ebp
80108818:	89 e5                	mov    %esp,%ebp
8010881a:	53                   	push   %ebx
8010881b:	83 ec 14             	sub    $0x14,%esp
  uint cmd_reg;
  //Enable Bus Master
  pci_access_config(dev->bus_num,dev->device_num,dev->function_num,0x04,&cmd_reg);
8010881e:	8b 45 08             	mov    0x8(%ebp),%eax
80108821:	0f b6 40 02          	movzbl 0x2(%eax),%eax
80108825:	0f b6 c8             	movzbl %al,%ecx
80108828:	8b 45 08             	mov    0x8(%ebp),%eax
8010882b:	0f b6 40 01          	movzbl 0x1(%eax),%eax
8010882f:	0f b6 d0             	movzbl %al,%edx
80108832:	8b 45 08             	mov    0x8(%ebp),%eax
80108835:	0f b6 00             	movzbl (%eax),%eax
80108838:	0f b6 c0             	movzbl %al,%eax
8010883b:	83 ec 0c             	sub    $0xc,%esp
8010883e:	8d 5d ec             	lea    -0x14(%ebp),%ebx
80108841:	53                   	push   %ebx
80108842:	6a 04                	push   $0x4
80108844:	51                   	push   %ecx
80108845:	52                   	push   %edx
80108846:	50                   	push   %eax
80108847:	e8 75 fd ff ff       	call   801085c1 <pci_access_config>
8010884c:	83 c4 20             	add    $0x20,%esp
  cmd_reg = cmd_reg | PCI_CMD_BUS_MASTER;
8010884f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108852:	83 c8 04             	or     $0x4,%eax
80108855:	89 45 ec             	mov    %eax,-0x14(%ebp)
  pci_write_config_register(dev->bus_num,dev->device_num,dev->function_num,0x04,cmd_reg);
80108858:	8b 5d ec             	mov    -0x14(%ebp),%ebx
8010885b:	8b 45 08             	mov    0x8(%ebp),%eax
8010885e:	0f b6 40 02          	movzbl 0x2(%eax),%eax
80108862:	0f b6 c8             	movzbl %al,%ecx
80108865:	8b 45 08             	mov    0x8(%ebp),%eax
80108868:	0f b6 40 01          	movzbl 0x1(%eax),%eax
8010886c:	0f b6 d0             	movzbl %al,%edx
8010886f:	8b 45 08             	mov    0x8(%ebp),%eax
80108872:	0f b6 00             	movzbl (%eax),%eax
80108875:	0f b6 c0             	movzbl %al,%eax
80108878:	83 ec 0c             	sub    $0xc,%esp
8010887b:	53                   	push   %ebx
8010887c:	6a 04                	push   $0x4
8010887e:	51                   	push   %ecx
8010887f:	52                   	push   %edx
80108880:	50                   	push   %eax
80108881:	e8 90 fd ff ff       	call   80108616 <pci_write_config_register>
80108886:	83 c4 20             	add    $0x20,%esp
  
  base_addr = PCI_P2V(dev->bar0);
80108889:	8b 45 08             	mov    0x8(%ebp),%eax
8010888c:	8b 40 10             	mov    0x10(%eax),%eax
8010888f:	05 00 00 00 40       	add    $0x40000000,%eax
80108894:	a3 bc 9d 11 80       	mov    %eax,0x80119dbc
  uint *ctrl = (uint *)base_addr;
80108899:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
8010889e:	89 45 f4             	mov    %eax,-0xc(%ebp)
  //Disable Interrupts
  uint *imc = (uint *)(base_addr+0xD8);
801088a1:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
801088a6:	05 d8 00 00 00       	add    $0xd8,%eax
801088ab:	89 45 f0             	mov    %eax,-0x10(%ebp)
  *imc = 0xFFFFFFFF;
801088ae:	8b 45 f0             	mov    -0x10(%ebp),%eax
801088b1:	c7 00 ff ff ff ff    	movl   $0xffffffff,(%eax)
  
  //Reset NIC
  *ctrl = *ctrl | I8254_CTRL_RST;
801088b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801088ba:	8b 00                	mov    (%eax),%eax
801088bc:	0d 00 00 00 04       	or     $0x4000000,%eax
801088c1:	89 c2                	mov    %eax,%edx
801088c3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801088c6:	89 10                	mov    %edx,(%eax)

  //Enable Interrupts
  *imc = 0xFFFFFFFF;
801088c8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801088cb:	c7 00 ff ff ff ff    	movl   $0xffffffff,(%eax)

  //Enable Link
  *ctrl |= I8254_CTRL_SLU;
801088d1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801088d4:	8b 00                	mov    (%eax),%eax
801088d6:	83 c8 40             	or     $0x40,%eax
801088d9:	89 c2                	mov    %eax,%edx
801088db:	8b 45 f4             	mov    -0xc(%ebp),%eax
801088de:	89 10                	mov    %edx,(%eax)
  
  //General Configuration
  *ctrl &= (~I8254_CTRL_PHY_RST | ~I8254_CTRL_VME | ~I8254_CTRL_ILOS);
801088e0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801088e3:	8b 10                	mov    (%eax),%edx
801088e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801088e8:	89 10                	mov    %edx,(%eax)
  cprintf("E1000 General Configuration Done\n");
801088ea:	83 ec 0c             	sub    $0xc,%esp
801088ed:	68 f0 c1 10 80       	push   $0x8010c1f0
801088f2:	e8 fd 7a ff ff       	call   801003f4 <cprintf>
801088f7:	83 c4 10             	add    $0x10,%esp
  intr_addr = (uint *)kalloc();
801088fa:	e8 6d a3 ff ff       	call   80102c6c <kalloc>
801088ff:	a3 c8 9d 11 80       	mov    %eax,0x80119dc8
  *intr_addr = 0;
80108904:	a1 c8 9d 11 80       	mov    0x80119dc8,%eax
80108909:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  cprintf("INTR_ADDR:%x\n",intr_addr);
8010890f:	a1 c8 9d 11 80       	mov    0x80119dc8,%eax
80108914:	83 ec 08             	sub    $0x8,%esp
80108917:	50                   	push   %eax
80108918:	68 12 c2 10 80       	push   $0x8010c212
8010891d:	e8 d2 7a ff ff       	call   801003f4 <cprintf>
80108922:	83 c4 10             	add    $0x10,%esp
  i8254_init_recv();
80108925:	e8 50 00 00 00       	call   8010897a <i8254_init_recv>
  i8254_init_send();
8010892a:	e8 69 03 00 00       	call   80108c98 <i8254_init_send>
  cprintf("IP Address %d.%d.%d.%d\n",
      my_ip[0],
      my_ip[1],
      my_ip[2],
      my_ip[3]);
8010892f:	0f b6 05 e7 f4 10 80 	movzbl 0x8010f4e7,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108936:	0f b6 d8             	movzbl %al,%ebx
      my_ip[2],
80108939:	0f b6 05 e6 f4 10 80 	movzbl 0x8010f4e6,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108940:	0f b6 c8             	movzbl %al,%ecx
      my_ip[1],
80108943:	0f b6 05 e5 f4 10 80 	movzbl 0x8010f4e5,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
8010894a:	0f b6 d0             	movzbl %al,%edx
      my_ip[0],
8010894d:	0f b6 05 e4 f4 10 80 	movzbl 0x8010f4e4,%eax
  cprintf("IP Address %d.%d.%d.%d\n",
80108954:	0f b6 c0             	movzbl %al,%eax
80108957:	83 ec 0c             	sub    $0xc,%esp
8010895a:	53                   	push   %ebx
8010895b:	51                   	push   %ecx
8010895c:	52                   	push   %edx
8010895d:	50                   	push   %eax
8010895e:	68 20 c2 10 80       	push   $0x8010c220
80108963:	e8 8c 7a ff ff       	call   801003f4 <cprintf>
80108968:	83 c4 20             	add    $0x20,%esp
  *imc = 0x0;
8010896b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010896e:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
}
80108974:	90                   	nop
80108975:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108978:	c9                   	leave
80108979:	c3                   	ret

8010897a <i8254_init_recv>:

void i8254_init_recv(){
8010897a:	55                   	push   %ebp
8010897b:	89 e5                	mov    %esp,%ebp
8010897d:	57                   	push   %edi
8010897e:	56                   	push   %esi
8010897f:	53                   	push   %ebx
80108980:	83 ec 6c             	sub    $0x6c,%esp
  
  uint data_l = i8254_read_eeprom(0x0);
80108983:	83 ec 0c             	sub    $0xc,%esp
80108986:	6a 00                	push   $0x0
80108988:	e8 e8 04 00 00       	call   80108e75 <i8254_read_eeprom>
8010898d:	83 c4 10             	add    $0x10,%esp
80108990:	89 45 d8             	mov    %eax,-0x28(%ebp)
  mac_addr[0] = data_l&0xFF;
80108993:	8b 45 d8             	mov    -0x28(%ebp),%eax
80108996:	a2 c0 9d 11 80       	mov    %al,0x80119dc0
  mac_addr[1] = data_l>>8;
8010899b:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010899e:	c1 e8 08             	shr    $0x8,%eax
801089a1:	a2 c1 9d 11 80       	mov    %al,0x80119dc1
  uint data_m = i8254_read_eeprom(0x1);
801089a6:	83 ec 0c             	sub    $0xc,%esp
801089a9:	6a 01                	push   $0x1
801089ab:	e8 c5 04 00 00       	call   80108e75 <i8254_read_eeprom>
801089b0:	83 c4 10             	add    $0x10,%esp
801089b3:	89 45 d4             	mov    %eax,-0x2c(%ebp)
  mac_addr[2] = data_m&0xFF;
801089b6:	8b 45 d4             	mov    -0x2c(%ebp),%eax
801089b9:	a2 c2 9d 11 80       	mov    %al,0x80119dc2
  mac_addr[3] = data_m>>8;
801089be:	8b 45 d4             	mov    -0x2c(%ebp),%eax
801089c1:	c1 e8 08             	shr    $0x8,%eax
801089c4:	a2 c3 9d 11 80       	mov    %al,0x80119dc3
  uint data_h = i8254_read_eeprom(0x2);
801089c9:	83 ec 0c             	sub    $0xc,%esp
801089cc:	6a 02                	push   $0x2
801089ce:	e8 a2 04 00 00       	call   80108e75 <i8254_read_eeprom>
801089d3:	83 c4 10             	add    $0x10,%esp
801089d6:	89 45 d0             	mov    %eax,-0x30(%ebp)
  mac_addr[4] = data_h&0xFF;
801089d9:	8b 45 d0             	mov    -0x30(%ebp),%eax
801089dc:	a2 c4 9d 11 80       	mov    %al,0x80119dc4
  mac_addr[5] = data_h>>8;
801089e1:	8b 45 d0             	mov    -0x30(%ebp),%eax
801089e4:	c1 e8 08             	shr    $0x8,%eax
801089e7:	a2 c5 9d 11 80       	mov    %al,0x80119dc5
      mac_addr[0],
      mac_addr[1],
      mac_addr[2],
      mac_addr[3],
      mac_addr[4],
      mac_addr[5]);
801089ec:	0f b6 05 c5 9d 11 80 	movzbl 0x80119dc5,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
801089f3:	0f b6 f8             	movzbl %al,%edi
      mac_addr[4],
801089f6:	0f b6 05 c4 9d 11 80 	movzbl 0x80119dc4,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
801089fd:	0f b6 f0             	movzbl %al,%esi
      mac_addr[3],
80108a00:	0f b6 05 c3 9d 11 80 	movzbl 0x80119dc3,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108a07:	0f b6 d8             	movzbl %al,%ebx
      mac_addr[2],
80108a0a:	0f b6 05 c2 9d 11 80 	movzbl 0x80119dc2,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108a11:	0f b6 c8             	movzbl %al,%ecx
      mac_addr[1],
80108a14:	0f b6 05 c1 9d 11 80 	movzbl 0x80119dc1,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108a1b:	0f b6 d0             	movzbl %al,%edx
      mac_addr[0],
80108a1e:	0f b6 05 c0 9d 11 80 	movzbl 0x80119dc0,%eax
  cprintf("MAC Address %x:%x:%x:%x:%x:%x\n",
80108a25:	0f b6 c0             	movzbl %al,%eax
80108a28:	83 ec 04             	sub    $0x4,%esp
80108a2b:	57                   	push   %edi
80108a2c:	56                   	push   %esi
80108a2d:	53                   	push   %ebx
80108a2e:	51                   	push   %ecx
80108a2f:	52                   	push   %edx
80108a30:	50                   	push   %eax
80108a31:	68 38 c2 10 80       	push   $0x8010c238
80108a36:	e8 b9 79 ff ff       	call   801003f4 <cprintf>
80108a3b:	83 c4 20             	add    $0x20,%esp

  uint *ral = (uint *)(base_addr + 0x5400);
80108a3e:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108a43:	05 00 54 00 00       	add    $0x5400,%eax
80108a48:	89 45 cc             	mov    %eax,-0x34(%ebp)
  uint *rah = (uint *)(base_addr + 0x5404);
80108a4b:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108a50:	05 04 54 00 00       	add    $0x5404,%eax
80108a55:	89 45 c8             	mov    %eax,-0x38(%ebp)

  *ral = (data_l | (data_m << 16));
80108a58:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108a5b:	c1 e0 10             	shl    $0x10,%eax
80108a5e:	0b 45 d8             	or     -0x28(%ebp),%eax
80108a61:	89 c2                	mov    %eax,%edx
80108a63:	8b 45 cc             	mov    -0x34(%ebp),%eax
80108a66:	89 10                	mov    %edx,(%eax)
  *rah = (data_h | I8254_RAH_AS_DEST | I8254_RAH_AV);
80108a68:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108a6b:	0d 00 00 00 80       	or     $0x80000000,%eax
80108a70:	89 c2                	mov    %eax,%edx
80108a72:	8b 45 c8             	mov    -0x38(%ebp),%eax
80108a75:	89 10                	mov    %edx,(%eax)

  uint *mta = (uint *)(base_addr + 0x5200);
80108a77:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108a7c:	05 00 52 00 00       	add    $0x5200,%eax
80108a81:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  for(int i=0;i<128;i++){
80108a84:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80108a8b:	eb 19                	jmp    80108aa6 <i8254_init_recv+0x12c>
    mta[i] = 0;
80108a8d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108a90:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80108a97:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80108a9a:	01 d0                	add    %edx,%eax
80108a9c:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(int i=0;i<128;i++){
80108aa2:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80108aa6:	83 7d e4 7f          	cmpl   $0x7f,-0x1c(%ebp)
80108aaa:	7e e1                	jle    80108a8d <i8254_init_recv+0x113>
  }

  uint *ims = (uint *)(base_addr + 0xD0);
80108aac:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108ab1:	05 d0 00 00 00       	add    $0xd0,%eax
80108ab6:	89 45 c0             	mov    %eax,-0x40(%ebp)
  *ims = (I8254_IMS_RXT0 | I8254_IMS_RXDMT0 | I8254_IMS_RXSEQ | I8254_IMS_LSC | I8254_IMS_RXO);
80108ab9:	8b 45 c0             	mov    -0x40(%ebp),%eax
80108abc:	c7 00 dc 00 00 00    	movl   $0xdc,(%eax)
  uint *ics = (uint *)(base_addr + 0xC8);
80108ac2:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108ac7:	05 c8 00 00 00       	add    $0xc8,%eax
80108acc:	89 45 bc             	mov    %eax,-0x44(%ebp)
  *ics = (I8254_IMS_RXT0 | I8254_IMS_RXDMT0 | I8254_IMS_RXSEQ | I8254_IMS_LSC | I8254_IMS_RXO);
80108acf:	8b 45 bc             	mov    -0x44(%ebp),%eax
80108ad2:	c7 00 dc 00 00 00    	movl   $0xdc,(%eax)



  uint *rxdctl = (uint *)(base_addr + 0x2828);
80108ad8:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108add:	05 28 28 00 00       	add    $0x2828,%eax
80108ae2:	89 45 b8             	mov    %eax,-0x48(%ebp)
  *rxdctl = 0;
80108ae5:	8b 45 b8             	mov    -0x48(%ebp),%eax
80108ae8:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  uint *rctl = (uint *)(base_addr + 0x100);
80108aee:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108af3:	05 00 01 00 00       	add    $0x100,%eax
80108af8:	89 45 b4             	mov    %eax,-0x4c(%ebp)
  *rctl = (I8254_RCTL_UPE | I8254_RCTL_MPE | I8254_RCTL_BAM | I8254_RCTL_BSIZE | I8254_RCTL_SECRC);
80108afb:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108afe:	c7 00 18 80 00 04    	movl   $0x4008018,(%eax)

  uint recv_desc_addr = (uint)kalloc();
80108b04:	e8 63 a1 ff ff       	call   80102c6c <kalloc>
80108b09:	89 45 b0             	mov    %eax,-0x50(%ebp)
  uint *rdbal = (uint *)(base_addr + 0x2800);
80108b0c:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108b11:	05 00 28 00 00       	add    $0x2800,%eax
80108b16:	89 45 ac             	mov    %eax,-0x54(%ebp)
  uint *rdbah = (uint *)(base_addr + 0x2804);
80108b19:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108b1e:	05 04 28 00 00       	add    $0x2804,%eax
80108b23:	89 45 a8             	mov    %eax,-0x58(%ebp)
  uint *rdlen = (uint *)(base_addr + 0x2808);
80108b26:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108b2b:	05 08 28 00 00       	add    $0x2808,%eax
80108b30:	89 45 a4             	mov    %eax,-0x5c(%ebp)
  uint *rdh = (uint *)(base_addr + 0x2810);
80108b33:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108b38:	05 10 28 00 00       	add    $0x2810,%eax
80108b3d:	89 45 a0             	mov    %eax,-0x60(%ebp)
  uint *rdt = (uint *)(base_addr + 0x2818);
80108b40:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108b45:	05 18 28 00 00       	add    $0x2818,%eax
80108b4a:	89 45 9c             	mov    %eax,-0x64(%ebp)

  *rdbal = V2P(recv_desc_addr);
80108b4d:	8b 45 b0             	mov    -0x50(%ebp),%eax
80108b50:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80108b56:	8b 45 ac             	mov    -0x54(%ebp),%eax
80108b59:	89 10                	mov    %edx,(%eax)
  *rdbah = 0;
80108b5b:	8b 45 a8             	mov    -0x58(%ebp),%eax
80108b5e:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *rdlen = sizeof(struct i8254_recv_desc)*I8254_RECV_DESC_NUM;
80108b64:	8b 45 a4             	mov    -0x5c(%ebp),%eax
80108b67:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  *rdh = 0;
80108b6d:	8b 45 a0             	mov    -0x60(%ebp),%eax
80108b70:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *rdt = I8254_RECV_DESC_NUM;
80108b76:	8b 45 9c             	mov    -0x64(%ebp),%eax
80108b79:	c7 00 00 01 00 00    	movl   $0x100,(%eax)

  struct i8254_recv_desc *recv_desc = (struct i8254_recv_desc *)recv_desc_addr;
80108b7f:	8b 45 b0             	mov    -0x50(%ebp),%eax
80108b82:	89 45 98             	mov    %eax,-0x68(%ebp)
  for(int i=0;i<I8254_RECV_DESC_NUM;i++){
80108b85:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
80108b8c:	eb 73                	jmp    80108c01 <i8254_init_recv+0x287>
    recv_desc[i].padding = 0;
80108b8e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108b91:	c1 e0 04             	shl    $0x4,%eax
80108b94:	89 c2                	mov    %eax,%edx
80108b96:	8b 45 98             	mov    -0x68(%ebp),%eax
80108b99:	01 d0                	add    %edx,%eax
80108b9b:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
    recv_desc[i].len = 0;
80108ba2:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108ba5:	c1 e0 04             	shl    $0x4,%eax
80108ba8:	89 c2                	mov    %eax,%edx
80108baa:	8b 45 98             	mov    -0x68(%ebp),%eax
80108bad:	01 d0                	add    %edx,%eax
80108baf:	66 c7 40 08 00 00    	movw   $0x0,0x8(%eax)
    recv_desc[i].chk_sum = 0;
80108bb5:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108bb8:	c1 e0 04             	shl    $0x4,%eax
80108bbb:	89 c2                	mov    %eax,%edx
80108bbd:	8b 45 98             	mov    -0x68(%ebp),%eax
80108bc0:	01 d0                	add    %edx,%eax
80108bc2:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
    recv_desc[i].status = 0;
80108bc8:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108bcb:	c1 e0 04             	shl    $0x4,%eax
80108bce:	89 c2                	mov    %eax,%edx
80108bd0:	8b 45 98             	mov    -0x68(%ebp),%eax
80108bd3:	01 d0                	add    %edx,%eax
80108bd5:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    recv_desc[i].errors = 0;
80108bd9:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108bdc:	c1 e0 04             	shl    $0x4,%eax
80108bdf:	89 c2                	mov    %eax,%edx
80108be1:	8b 45 98             	mov    -0x68(%ebp),%eax
80108be4:	01 d0                	add    %edx,%eax
80108be6:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    recv_desc[i].special = 0;
80108bea:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108bed:	c1 e0 04             	shl    $0x4,%eax
80108bf0:	89 c2                	mov    %eax,%edx
80108bf2:	8b 45 98             	mov    -0x68(%ebp),%eax
80108bf5:	01 d0                	add    %edx,%eax
80108bf7:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
  for(int i=0;i<I8254_RECV_DESC_NUM;i++){
80108bfd:	83 45 e0 01          	addl   $0x1,-0x20(%ebp)
80108c01:	81 7d e0 ff 00 00 00 	cmpl   $0xff,-0x20(%ebp)
80108c08:	7e 84                	jle    80108b8e <i8254_init_recv+0x214>
  }

  for(int i=0;i<(I8254_RECV_DESC_NUM)/2;i++){
80108c0a:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
80108c11:	eb 57                	jmp    80108c6a <i8254_init_recv+0x2f0>
    uint buf_addr = (uint)kalloc();
80108c13:	e8 54 a0 ff ff       	call   80102c6c <kalloc>
80108c18:	89 45 94             	mov    %eax,-0x6c(%ebp)
    if(buf_addr == 0){
80108c1b:	83 7d 94 00          	cmpl   $0x0,-0x6c(%ebp)
80108c1f:	75 12                	jne    80108c33 <i8254_init_recv+0x2b9>
      cprintf("failed to allocate buffer area\n");
80108c21:	83 ec 0c             	sub    $0xc,%esp
80108c24:	68 58 c2 10 80       	push   $0x8010c258
80108c29:	e8 c6 77 ff ff       	call   801003f4 <cprintf>
80108c2e:	83 c4 10             	add    $0x10,%esp
      break;
80108c31:	eb 3d                	jmp    80108c70 <i8254_init_recv+0x2f6>
    }
    recv_desc[i].buf_addr = V2P(buf_addr);
80108c33:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108c36:	c1 e0 04             	shl    $0x4,%eax
80108c39:	89 c2                	mov    %eax,%edx
80108c3b:	8b 45 98             	mov    -0x68(%ebp),%eax
80108c3e:	01 d0                	add    %edx,%eax
80108c40:	8b 55 94             	mov    -0x6c(%ebp),%edx
80108c43:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80108c49:	89 10                	mov    %edx,(%eax)
    recv_desc[i+1].buf_addr = V2P(buf_addr + 0x800);
80108c4b:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108c4e:	83 c0 01             	add    $0x1,%eax
80108c51:	c1 e0 04             	shl    $0x4,%eax
80108c54:	89 c2                	mov    %eax,%edx
80108c56:	8b 45 98             	mov    -0x68(%ebp),%eax
80108c59:	01 d0                	add    %edx,%eax
80108c5b:	8b 55 94             	mov    -0x6c(%ebp),%edx
80108c5e:	81 ea 00 f8 ff 7f    	sub    $0x7ffff800,%edx
80108c64:	89 10                	mov    %edx,(%eax)
  for(int i=0;i<(I8254_RECV_DESC_NUM)/2;i++){
80108c66:	83 45 dc 01          	addl   $0x1,-0x24(%ebp)
80108c6a:	83 7d dc 7f          	cmpl   $0x7f,-0x24(%ebp)
80108c6e:	7e a3                	jle    80108c13 <i8254_init_recv+0x299>
  }

  *rctl |= I8254_RCTL_EN;
80108c70:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108c73:	8b 00                	mov    (%eax),%eax
80108c75:	83 c8 02             	or     $0x2,%eax
80108c78:	89 c2                	mov    %eax,%edx
80108c7a:	8b 45 b4             	mov    -0x4c(%ebp),%eax
80108c7d:	89 10                	mov    %edx,(%eax)
  cprintf("E1000 Recieve Initialize Done\n");
80108c7f:	83 ec 0c             	sub    $0xc,%esp
80108c82:	68 78 c2 10 80       	push   $0x8010c278
80108c87:	e8 68 77 ff ff       	call   801003f4 <cprintf>
80108c8c:	83 c4 10             	add    $0x10,%esp
}
80108c8f:	90                   	nop
80108c90:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108c93:	5b                   	pop    %ebx
80108c94:	5e                   	pop    %esi
80108c95:	5f                   	pop    %edi
80108c96:	5d                   	pop    %ebp
80108c97:	c3                   	ret

80108c98 <i8254_init_send>:

void i8254_init_send(){
80108c98:	55                   	push   %ebp
80108c99:	89 e5                	mov    %esp,%ebp
80108c9b:	83 ec 48             	sub    $0x48,%esp
  uint *txdctl = (uint *)(base_addr + 0x3828);
80108c9e:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108ca3:	05 28 38 00 00       	add    $0x3828,%eax
80108ca8:	89 45 ec             	mov    %eax,-0x14(%ebp)
  *txdctl = (I8254_TXDCTL_WTHRESH | I8254_TXDCTL_GRAN_DESC);
80108cab:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108cae:	c7 00 00 00 01 01    	movl   $0x1010000,(%eax)

  uint tx_desc_addr = (uint)kalloc();
80108cb4:	e8 b3 9f ff ff       	call   80102c6c <kalloc>
80108cb9:	89 45 e8             	mov    %eax,-0x18(%ebp)
  uint *tdbal = (uint *)(base_addr + 0x3800);
80108cbc:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108cc1:	05 00 38 00 00       	add    $0x3800,%eax
80108cc6:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  uint *tdbah = (uint *)(base_addr + 0x3804);
80108cc9:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108cce:	05 04 38 00 00       	add    $0x3804,%eax
80108cd3:	89 45 e0             	mov    %eax,-0x20(%ebp)
  uint *tdlen = (uint *)(base_addr + 0x3808);
80108cd6:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108cdb:	05 08 38 00 00       	add    $0x3808,%eax
80108ce0:	89 45 dc             	mov    %eax,-0x24(%ebp)

  *tdbal = V2P(tx_desc_addr);
80108ce3:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108ce6:	8d 90 00 00 00 80    	lea    -0x80000000(%eax),%edx
80108cec:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108cef:	89 10                	mov    %edx,(%eax)
  *tdbah = 0;
80108cf1:	8b 45 e0             	mov    -0x20(%ebp),%eax
80108cf4:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *tdlen = sizeof(struct i8254_send_desc)*I8254_SEND_DESC_NUM;
80108cfa:	8b 45 dc             	mov    -0x24(%ebp),%eax
80108cfd:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  uint *tdh = (uint *)(base_addr + 0x3810);
80108d03:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108d08:	05 10 38 00 00       	add    $0x3810,%eax
80108d0d:	89 45 d8             	mov    %eax,-0x28(%ebp)
  uint *tdt = (uint *)(base_addr + 0x3818);
80108d10:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108d15:	05 18 38 00 00       	add    $0x3818,%eax
80108d1a:	89 45 d4             	mov    %eax,-0x2c(%ebp)
  
  *tdh = 0;
80108d1d:	8b 45 d8             	mov    -0x28(%ebp),%eax
80108d20:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  *tdt = 0;
80108d26:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80108d29:	c7 00 00 00 00 00    	movl   $0x0,(%eax)

  struct i8254_send_desc *send_desc = (struct i8254_send_desc *)tx_desc_addr;
80108d2f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108d32:	89 45 d0             	mov    %eax,-0x30(%ebp)
  for(int i=0;i<I8254_SEND_DESC_NUM;i++){
80108d35:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108d3c:	e9 82 00 00 00       	jmp    80108dc3 <i8254_init_send+0x12b>
    send_desc[i].padding = 0;
80108d41:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108d44:	c1 e0 04             	shl    $0x4,%eax
80108d47:	89 c2                	mov    %eax,%edx
80108d49:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d4c:	01 d0                	add    %edx,%eax
80108d4e:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
    send_desc[i].len = 0;
80108d55:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108d58:	c1 e0 04             	shl    $0x4,%eax
80108d5b:	89 c2                	mov    %eax,%edx
80108d5d:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d60:	01 d0                	add    %edx,%eax
80108d62:	66 c7 40 08 00 00    	movw   $0x0,0x8(%eax)
    send_desc[i].cso = 0;
80108d68:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108d6b:	c1 e0 04             	shl    $0x4,%eax
80108d6e:	89 c2                	mov    %eax,%edx
80108d70:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d73:	01 d0                	add    %edx,%eax
80108d75:	c6 40 0a 00          	movb   $0x0,0xa(%eax)
    send_desc[i].cmd = 0;
80108d79:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108d7c:	c1 e0 04             	shl    $0x4,%eax
80108d7f:	89 c2                	mov    %eax,%edx
80108d81:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d84:	01 d0                	add    %edx,%eax
80108d86:	c6 40 0b 00          	movb   $0x0,0xb(%eax)
    send_desc[i].sta = 0;
80108d8a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108d8d:	c1 e0 04             	shl    $0x4,%eax
80108d90:	89 c2                	mov    %eax,%edx
80108d92:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108d95:	01 d0                	add    %edx,%eax
80108d97:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    send_desc[i].css = 0;
80108d9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108d9e:	c1 e0 04             	shl    $0x4,%eax
80108da1:	89 c2                	mov    %eax,%edx
80108da3:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108da6:	01 d0                	add    %edx,%eax
80108da8:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    send_desc[i].special = 0;
80108dac:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108daf:	c1 e0 04             	shl    $0x4,%eax
80108db2:	89 c2                	mov    %eax,%edx
80108db4:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108db7:	01 d0                	add    %edx,%eax
80108db9:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
  for(int i=0;i<I8254_SEND_DESC_NUM;i++){
80108dbf:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80108dc3:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80108dca:	0f 8e 71 ff ff ff    	jle    80108d41 <i8254_init_send+0xa9>
  }

  for(int i=0;i<(I8254_SEND_DESC_NUM)/2;i++){
80108dd0:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80108dd7:	eb 57                	jmp    80108e30 <i8254_init_send+0x198>
    uint buf_addr = (uint)kalloc();
80108dd9:	e8 8e 9e ff ff       	call   80102c6c <kalloc>
80108dde:	89 45 cc             	mov    %eax,-0x34(%ebp)
    if(buf_addr == 0){
80108de1:	83 7d cc 00          	cmpl   $0x0,-0x34(%ebp)
80108de5:	75 12                	jne    80108df9 <i8254_init_send+0x161>
      cprintf("failed to allocate buffer area\n");
80108de7:	83 ec 0c             	sub    $0xc,%esp
80108dea:	68 58 c2 10 80       	push   $0x8010c258
80108def:	e8 00 76 ff ff       	call   801003f4 <cprintf>
80108df4:	83 c4 10             	add    $0x10,%esp
      break;
80108df7:	eb 3d                	jmp    80108e36 <i8254_init_send+0x19e>
    }
    send_desc[i].buf_addr = V2P(buf_addr);
80108df9:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108dfc:	c1 e0 04             	shl    $0x4,%eax
80108dff:	89 c2                	mov    %eax,%edx
80108e01:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108e04:	01 d0                	add    %edx,%eax
80108e06:	8b 55 cc             	mov    -0x34(%ebp),%edx
80108e09:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80108e0f:	89 10                	mov    %edx,(%eax)
    send_desc[i+1].buf_addr = V2P(buf_addr + 0x800);
80108e11:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108e14:	83 c0 01             	add    $0x1,%eax
80108e17:	c1 e0 04             	shl    $0x4,%eax
80108e1a:	89 c2                	mov    %eax,%edx
80108e1c:	8b 45 d0             	mov    -0x30(%ebp),%eax
80108e1f:	01 d0                	add    %edx,%eax
80108e21:	8b 55 cc             	mov    -0x34(%ebp),%edx
80108e24:	81 ea 00 f8 ff 7f    	sub    $0x7ffff800,%edx
80108e2a:	89 10                	mov    %edx,(%eax)
  for(int i=0;i<(I8254_SEND_DESC_NUM)/2;i++){
80108e2c:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80108e30:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
80108e34:	7e a3                	jle    80108dd9 <i8254_init_send+0x141>
  }

  uint *tctl = (uint *)(base_addr + 0x400);
80108e36:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108e3b:	05 00 04 00 00       	add    $0x400,%eax
80108e40:	89 45 c8             	mov    %eax,-0x38(%ebp)
  *tctl = (I8254_TCTL_EN | I8254_TCTL_PSP | I8254_TCTL_COLD | I8254_TCTL_CT);
80108e43:	8b 45 c8             	mov    -0x38(%ebp),%eax
80108e46:	c7 00 fa 00 04 00    	movl   $0x400fa,(%eax)

  uint *tipg = (uint *)(base_addr + 0x410);
80108e4c:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108e51:	05 10 04 00 00       	add    $0x410,%eax
80108e56:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  *tipg = (10 | (10<<10) | (10<<20));
80108e59:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80108e5c:	c7 00 0a 28 a0 00    	movl   $0xa0280a,(%eax)
  cprintf("E1000 Transmit Initialize Done\n");
80108e62:	83 ec 0c             	sub    $0xc,%esp
80108e65:	68 98 c2 10 80       	push   $0x8010c298
80108e6a:	e8 85 75 ff ff       	call   801003f4 <cprintf>
80108e6f:	83 c4 10             	add    $0x10,%esp

}
80108e72:	90                   	nop
80108e73:	c9                   	leave
80108e74:	c3                   	ret

80108e75 <i8254_read_eeprom>:
uint i8254_read_eeprom(uint addr){
80108e75:	55                   	push   %ebp
80108e76:	89 e5                	mov    %esp,%ebp
80108e78:	83 ec 18             	sub    $0x18,%esp
  uint *eerd = (uint *)(base_addr + 0x14);
80108e7b:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108e80:	83 c0 14             	add    $0x14,%eax
80108e83:	89 45 f4             	mov    %eax,-0xc(%ebp)
  *eerd = (((addr & 0xFF) << 8) | 1);
80108e86:	8b 45 08             	mov    0x8(%ebp),%eax
80108e89:	c1 e0 08             	shl    $0x8,%eax
80108e8c:	0f b7 c0             	movzwl %ax,%eax
80108e8f:	83 c8 01             	or     $0x1,%eax
80108e92:	89 c2                	mov    %eax,%edx
80108e94:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108e97:	89 10                	mov    %edx,(%eax)
  while(1){
    cprintf("");
80108e99:	83 ec 0c             	sub    $0xc,%esp
80108e9c:	68 b8 c2 10 80       	push   $0x8010c2b8
80108ea1:	e8 4e 75 ff ff       	call   801003f4 <cprintf>
80108ea6:	83 c4 10             	add    $0x10,%esp
    volatile uint data = *eerd;
80108ea9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108eac:	8b 00                	mov    (%eax),%eax
80108eae:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if((data & (1<<4)) != 0){
80108eb1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108eb4:	83 e0 10             	and    $0x10,%eax
80108eb7:	85 c0                	test   %eax,%eax
80108eb9:	75 02                	jne    80108ebd <i8254_read_eeprom+0x48>
  while(1){
80108ebb:	eb dc                	jmp    80108e99 <i8254_read_eeprom+0x24>
      break;
80108ebd:	90                   	nop
    }
  }

  return (*eerd >> 16) & 0xFFFF;
80108ebe:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108ec1:	8b 00                	mov    (%eax),%eax
80108ec3:	c1 e8 10             	shr    $0x10,%eax
}
80108ec6:	c9                   	leave
80108ec7:	c3                   	ret

80108ec8 <i8254_recv>:
void i8254_recv(){
80108ec8:	55                   	push   %ebp
80108ec9:	89 e5                	mov    %esp,%ebp
80108ecb:	83 ec 28             	sub    $0x28,%esp
  uint *rdh = (uint *)(base_addr + 0x2810);
80108ece:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108ed3:	05 10 28 00 00       	add    $0x2810,%eax
80108ed8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint *rdt = (uint *)(base_addr + 0x2818);
80108edb:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108ee0:	05 18 28 00 00       	add    $0x2818,%eax
80108ee5:	89 45 f0             	mov    %eax,-0x10(%ebp)
//  uint *torl = (uint *)(base_addr + 0x40C0);
//  uint *tpr = (uint *)(base_addr + 0x40D0);
//  uint *icr = (uint *)(base_addr + 0xC0);
  uint *rdbal = (uint *)(base_addr + 0x2800);
80108ee8:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108eed:	05 00 28 00 00       	add    $0x2800,%eax
80108ef2:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct i8254_recv_desc *recv_desc = (struct i8254_recv_desc *)(P2V(*rdbal));
80108ef5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108ef8:	8b 00                	mov    (%eax),%eax
80108efa:	05 00 00 00 80       	add    $0x80000000,%eax
80108eff:	89 45 e8             	mov    %eax,-0x18(%ebp)
  while(1){
    int rx_available = (I8254_RECV_DESC_NUM - *rdt + *rdh)%I8254_RECV_DESC_NUM;
80108f02:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108f05:	8b 10                	mov    (%eax),%edx
80108f07:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f0a:	8b 00                	mov    (%eax),%eax
80108f0c:	29 c2                	sub    %eax,%edx
80108f0e:	89 d0                	mov    %edx,%eax
80108f10:	25 ff 00 00 00       	and    $0xff,%eax
80108f15:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(rx_available > 0){
80108f18:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80108f1c:	7e 37                	jle    80108f55 <i8254_recv+0x8d>
      uint buffer_addr = P2V_WO(recv_desc[*rdt].buf_addr);
80108f1e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f21:	8b 00                	mov    (%eax),%eax
80108f23:	c1 e0 04             	shl    $0x4,%eax
80108f26:	89 c2                	mov    %eax,%edx
80108f28:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108f2b:	01 d0                	add    %edx,%eax
80108f2d:	8b 00                	mov    (%eax),%eax
80108f2f:	05 00 00 00 80       	add    $0x80000000,%eax
80108f34:	89 45 e0             	mov    %eax,-0x20(%ebp)
      *rdt = (*rdt + 1)%I8254_RECV_DESC_NUM;
80108f37:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f3a:	8b 00                	mov    (%eax),%eax
80108f3c:	83 c0 01             	add    $0x1,%eax
80108f3f:	0f b6 d0             	movzbl %al,%edx
80108f42:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f45:	89 10                	mov    %edx,(%eax)
      eth_proc(buffer_addr);
80108f47:	83 ec 0c             	sub    $0xc,%esp
80108f4a:	ff 75 e0             	push   -0x20(%ebp)
80108f4d:	e8 13 09 00 00       	call   80109865 <eth_proc>
80108f52:	83 c4 10             	add    $0x10,%esp
    }
    if(*rdt == *rdh) {
80108f55:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f58:	8b 10                	mov    (%eax),%edx
80108f5a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108f5d:	8b 00                	mov    (%eax),%eax
80108f5f:	39 c2                	cmp    %eax,%edx
80108f61:	75 9f                	jne    80108f02 <i8254_recv+0x3a>
      (*rdt)--;
80108f63:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f66:	8b 00                	mov    (%eax),%eax
80108f68:	8d 50 ff             	lea    -0x1(%eax),%edx
80108f6b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108f6e:	89 10                	mov    %edx,(%eax)
  while(1){
80108f70:	eb 90                	jmp    80108f02 <i8254_recv+0x3a>

80108f72 <i8254_send>:
    }
  }
}

int i8254_send(const uint pkt_addr,uint len){
80108f72:	55                   	push   %ebp
80108f73:	89 e5                	mov    %esp,%ebp
80108f75:	83 ec 28             	sub    $0x28,%esp
  uint *tdh = (uint *)(base_addr + 0x3810);
80108f78:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108f7d:	05 10 38 00 00       	add    $0x3810,%eax
80108f82:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint *tdt = (uint *)(base_addr + 0x3818);
80108f85:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108f8a:	05 18 38 00 00       	add    $0x3818,%eax
80108f8f:	89 45 f0             	mov    %eax,-0x10(%ebp)
  uint *tdbal = (uint *)(base_addr + 0x3800);
80108f92:	a1 bc 9d 11 80       	mov    0x80119dbc,%eax
80108f97:	05 00 38 00 00       	add    $0x3800,%eax
80108f9c:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct i8254_send_desc *txdesc = (struct i8254_send_desc *)P2V_WO(*tdbal);
80108f9f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108fa2:	8b 00                	mov    (%eax),%eax
80108fa4:	05 00 00 00 80       	add    $0x80000000,%eax
80108fa9:	89 45 e8             	mov    %eax,-0x18(%ebp)
  int tx_available = I8254_SEND_DESC_NUM - ((I8254_SEND_DESC_NUM - *tdh + *tdt) % I8254_SEND_DESC_NUM);
80108fac:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108faf:	8b 10                	mov    (%eax),%edx
80108fb1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108fb4:	8b 00                	mov    (%eax),%eax
80108fb6:	29 c2                	sub    %eax,%edx
80108fb8:	0f b6 c2             	movzbl %dl,%eax
80108fbb:	ba 00 01 00 00       	mov    $0x100,%edx
80108fc0:	29 c2                	sub    %eax,%edx
80108fc2:	89 55 e4             	mov    %edx,-0x1c(%ebp)
  uint index = *tdt%I8254_SEND_DESC_NUM;
80108fc5:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108fc8:	8b 00                	mov    (%eax),%eax
80108fca:	25 ff 00 00 00       	and    $0xff,%eax
80108fcf:	89 45 e0             	mov    %eax,-0x20(%ebp)
  if(tx_available > 0) {
80108fd2:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80108fd6:	0f 8e a8 00 00 00    	jle    80109084 <i8254_send+0x112>
    memmove(P2V_WO((void *)txdesc[index].buf_addr),(void *)pkt_addr,len);
80108fdc:	8b 45 08             	mov    0x8(%ebp),%eax
80108fdf:	8b 55 e0             	mov    -0x20(%ebp),%edx
80108fe2:	89 d1                	mov    %edx,%ecx
80108fe4:	c1 e1 04             	shl    $0x4,%ecx
80108fe7:	8b 55 e8             	mov    -0x18(%ebp),%edx
80108fea:	01 ca                	add    %ecx,%edx
80108fec:	8b 12                	mov    (%edx),%edx
80108fee:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80108ff4:	83 ec 04             	sub    $0x4,%esp
80108ff7:	ff 75 0c             	push   0xc(%ebp)
80108ffa:	50                   	push   %eax
80108ffb:	52                   	push   %edx
80108ffc:	e8 f6 be ff ff       	call   80104ef7 <memmove>
80109001:	83 c4 10             	add    $0x10,%esp
    txdesc[index].len = len;
80109004:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109007:	c1 e0 04             	shl    $0x4,%eax
8010900a:	89 c2                	mov    %eax,%edx
8010900c:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010900f:	01 d0                	add    %edx,%eax
80109011:	8b 55 0c             	mov    0xc(%ebp),%edx
80109014:	66 89 50 08          	mov    %dx,0x8(%eax)
    txdesc[index].sta = 0;
80109018:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010901b:	c1 e0 04             	shl    $0x4,%eax
8010901e:	89 c2                	mov    %eax,%edx
80109020:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109023:	01 d0                	add    %edx,%eax
80109025:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
    txdesc[index].css = 0;
80109029:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010902c:	c1 e0 04             	shl    $0x4,%eax
8010902f:	89 c2                	mov    %eax,%edx
80109031:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109034:	01 d0                	add    %edx,%eax
80109036:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
    txdesc[index].cmd = 0xb;
8010903a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010903d:	c1 e0 04             	shl    $0x4,%eax
80109040:	89 c2                	mov    %eax,%edx
80109042:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109045:	01 d0                	add    %edx,%eax
80109047:	c6 40 0b 0b          	movb   $0xb,0xb(%eax)
    txdesc[index].special = 0;
8010904b:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010904e:	c1 e0 04             	shl    $0x4,%eax
80109051:	89 c2                	mov    %eax,%edx
80109053:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109056:	01 d0                	add    %edx,%eax
80109058:	66 c7 40 0e 00 00    	movw   $0x0,0xe(%eax)
    txdesc[index].cso = 0;
8010905e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109061:	c1 e0 04             	shl    $0x4,%eax
80109064:	89 c2                	mov    %eax,%edx
80109066:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109069:	01 d0                	add    %edx,%eax
8010906b:	c6 40 0a 00          	movb   $0x0,0xa(%eax)
    *tdt = (*tdt + 1)%I8254_SEND_DESC_NUM;
8010906f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109072:	8b 00                	mov    (%eax),%eax
80109074:	83 c0 01             	add    $0x1,%eax
80109077:	0f b6 d0             	movzbl %al,%edx
8010907a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010907d:	89 10                	mov    %edx,(%eax)
    return len;
8010907f:	8b 45 0c             	mov    0xc(%ebp),%eax
80109082:	eb 05                	jmp    80109089 <i8254_send+0x117>
  }else{
    return -1;
80109084:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
  return 0;
}
80109089:	c9                   	leave
8010908a:	c3                   	ret

8010908b <i8254_intr>:

void i8254_intr(){
8010908b:	55                   	push   %ebp
8010908c:	89 e5                	mov    %esp,%ebp
  *intr_addr = 0xEEEEEE;
8010908e:	a1 c8 9d 11 80       	mov    0x80119dc8,%eax
80109093:	c7 00 ee ee ee 00    	movl   $0xeeeeee,(%eax)
}
80109099:	90                   	nop
8010909a:	5d                   	pop    %ebp
8010909b:	c3                   	ret

8010909c <arp_proc>:
extern uchar mac_addr[6];
extern uchar my_ip[4];

struct arp_entry arp_table[ARP_TABLE_MAX] = {0};

int arp_proc(uint buffer_addr){
8010909c:	55                   	push   %ebp
8010909d:	89 e5                	mov    %esp,%ebp
8010909f:	83 ec 18             	sub    $0x18,%esp
  struct arp_pkt *arp_p = (struct arp_pkt *)(buffer_addr);
801090a2:	8b 45 08             	mov    0x8(%ebp),%eax
801090a5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(arp_p->hrd_type != ARP_HARDWARE_TYPE) return -1;
801090a8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090ab:	0f b7 00             	movzwl (%eax),%eax
801090ae:	66 3d 00 01          	cmp    $0x100,%ax
801090b2:	74 0a                	je     801090be <arp_proc+0x22>
801090b4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801090b9:	e9 4f 01 00 00       	jmp    8010920d <arp_proc+0x171>
  if(arp_p->pro_type != ARP_PROTOCOL_TYPE) return -1;
801090be:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090c1:	0f b7 40 02          	movzwl 0x2(%eax),%eax
801090c5:	66 83 f8 08          	cmp    $0x8,%ax
801090c9:	74 0a                	je     801090d5 <arp_proc+0x39>
801090cb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801090d0:	e9 38 01 00 00       	jmp    8010920d <arp_proc+0x171>
  if(arp_p->hrd_len != 6) return -1;
801090d5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090d8:	0f b6 40 04          	movzbl 0x4(%eax),%eax
801090dc:	3c 06                	cmp    $0x6,%al
801090de:	74 0a                	je     801090ea <arp_proc+0x4e>
801090e0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801090e5:	e9 23 01 00 00       	jmp    8010920d <arp_proc+0x171>
  if(arp_p->pro_len != 4) return -1;
801090ea:	8b 45 f4             	mov    -0xc(%ebp),%eax
801090ed:	0f b6 40 05          	movzbl 0x5(%eax),%eax
801090f1:	3c 04                	cmp    $0x4,%al
801090f3:	74 0a                	je     801090ff <arp_proc+0x63>
801090f5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801090fa:	e9 0e 01 00 00       	jmp    8010920d <arp_proc+0x171>
  if(memcmp(my_ip,arp_p->dst_ip,4) != 0 && memcmp(my_ip,arp_p->src_ip,4) != 0) return -1;
801090ff:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109102:	83 c0 18             	add    $0x18,%eax
80109105:	83 ec 04             	sub    $0x4,%esp
80109108:	6a 04                	push   $0x4
8010910a:	50                   	push   %eax
8010910b:	68 e4 f4 10 80       	push   $0x8010f4e4
80109110:	e8 8a bd ff ff       	call   80104e9f <memcmp>
80109115:	83 c4 10             	add    $0x10,%esp
80109118:	85 c0                	test   %eax,%eax
8010911a:	74 27                	je     80109143 <arp_proc+0xa7>
8010911c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010911f:	83 c0 0e             	add    $0xe,%eax
80109122:	83 ec 04             	sub    $0x4,%esp
80109125:	6a 04                	push   $0x4
80109127:	50                   	push   %eax
80109128:	68 e4 f4 10 80       	push   $0x8010f4e4
8010912d:	e8 6d bd ff ff       	call   80104e9f <memcmp>
80109132:	83 c4 10             	add    $0x10,%esp
80109135:	85 c0                	test   %eax,%eax
80109137:	74 0a                	je     80109143 <arp_proc+0xa7>
80109139:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010913e:	e9 ca 00 00 00       	jmp    8010920d <arp_proc+0x171>
  if(arp_p->op == ARP_OPS_REQUEST && memcmp(my_ip,arp_p->dst_ip,4) == 0){
80109143:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109146:	0f b7 40 06          	movzwl 0x6(%eax),%eax
8010914a:	66 3d 00 01          	cmp    $0x100,%ax
8010914e:	75 69                	jne    801091b9 <arp_proc+0x11d>
80109150:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109153:	83 c0 18             	add    $0x18,%eax
80109156:	83 ec 04             	sub    $0x4,%esp
80109159:	6a 04                	push   $0x4
8010915b:	50                   	push   %eax
8010915c:	68 e4 f4 10 80       	push   $0x8010f4e4
80109161:	e8 39 bd ff ff       	call   80104e9f <memcmp>
80109166:	83 c4 10             	add    $0x10,%esp
80109169:	85 c0                	test   %eax,%eax
8010916b:	75 4c                	jne    801091b9 <arp_proc+0x11d>
    uint send = (uint)kalloc();
8010916d:	e8 fa 9a ff ff       	call   80102c6c <kalloc>
80109172:	89 45 f0             	mov    %eax,-0x10(%ebp)
    uint send_size=0;
80109175:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
    arp_reply_pkt_create(arp_p,send,&send_size);
8010917c:	83 ec 04             	sub    $0x4,%esp
8010917f:	8d 45 ec             	lea    -0x14(%ebp),%eax
80109182:	50                   	push   %eax
80109183:	ff 75 f0             	push   -0x10(%ebp)
80109186:	ff 75 f4             	push   -0xc(%ebp)
80109189:	e8 1f 04 00 00       	call   801095ad <arp_reply_pkt_create>
8010918e:	83 c4 10             	add    $0x10,%esp
    i8254_send(send,send_size);
80109191:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109194:	83 ec 08             	sub    $0x8,%esp
80109197:	50                   	push   %eax
80109198:	ff 75 f0             	push   -0x10(%ebp)
8010919b:	e8 d2 fd ff ff       	call   80108f72 <i8254_send>
801091a0:	83 c4 10             	add    $0x10,%esp
    kfree((char *)send);
801091a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801091a6:	83 ec 0c             	sub    $0xc,%esp
801091a9:	50                   	push   %eax
801091aa:	e8 23 9a ff ff       	call   80102bd2 <kfree>
801091af:	83 c4 10             	add    $0x10,%esp
    return ARP_CREATED_REPLY;
801091b2:	b8 02 00 00 00       	mov    $0x2,%eax
801091b7:	eb 54                	jmp    8010920d <arp_proc+0x171>
  }else if(arp_p->op == ARP_OPS_REPLY && memcmp(my_ip,arp_p->dst_ip,4) == 0){
801091b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801091bc:	0f b7 40 06          	movzwl 0x6(%eax),%eax
801091c0:	66 3d 00 02          	cmp    $0x200,%ax
801091c4:	75 42                	jne    80109208 <arp_proc+0x16c>
801091c6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801091c9:	83 c0 18             	add    $0x18,%eax
801091cc:	83 ec 04             	sub    $0x4,%esp
801091cf:	6a 04                	push   $0x4
801091d1:	50                   	push   %eax
801091d2:	68 e4 f4 10 80       	push   $0x8010f4e4
801091d7:	e8 c3 bc ff ff       	call   80104e9f <memcmp>
801091dc:	83 c4 10             	add    $0x10,%esp
801091df:	85 c0                	test   %eax,%eax
801091e1:	75 25                	jne    80109208 <arp_proc+0x16c>
    cprintf("ARP TABLE UPDATED\n");
801091e3:	83 ec 0c             	sub    $0xc,%esp
801091e6:	68 bc c2 10 80       	push   $0x8010c2bc
801091eb:	e8 04 72 ff ff       	call   801003f4 <cprintf>
801091f0:	83 c4 10             	add    $0x10,%esp
    arp_table_update(arp_p);
801091f3:	83 ec 0c             	sub    $0xc,%esp
801091f6:	ff 75 f4             	push   -0xc(%ebp)
801091f9:	e8 af 01 00 00       	call   801093ad <arp_table_update>
801091fe:	83 c4 10             	add    $0x10,%esp
    return ARP_UPDATED_TABLE;
80109201:	b8 01 00 00 00       	mov    $0x1,%eax
80109206:	eb 05                	jmp    8010920d <arp_proc+0x171>
  }else{
    return -1;
80109208:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
}
8010920d:	c9                   	leave
8010920e:	c3                   	ret

8010920f <arp_scan>:

void arp_scan(){
8010920f:	55                   	push   %ebp
80109210:	89 e5                	mov    %esp,%ebp
80109212:	83 ec 18             	sub    $0x18,%esp
  uint send_size;
  for(int i=0;i<256;i++){
80109215:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010921c:	eb 6f                	jmp    8010928d <arp_scan+0x7e>
    uint send = (uint)kalloc();
8010921e:	e8 49 9a ff ff       	call   80102c6c <kalloc>
80109223:	89 45 ec             	mov    %eax,-0x14(%ebp)
    arp_broadcast(send,&send_size,i);
80109226:	83 ec 04             	sub    $0x4,%esp
80109229:	ff 75 f4             	push   -0xc(%ebp)
8010922c:	8d 45 e8             	lea    -0x18(%ebp),%eax
8010922f:	50                   	push   %eax
80109230:	ff 75 ec             	push   -0x14(%ebp)
80109233:	e8 62 00 00 00       	call   8010929a <arp_broadcast>
80109238:	83 c4 10             	add    $0x10,%esp
    uint res = i8254_send(send,send_size);
8010923b:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010923e:	83 ec 08             	sub    $0x8,%esp
80109241:	50                   	push   %eax
80109242:	ff 75 ec             	push   -0x14(%ebp)
80109245:	e8 28 fd ff ff       	call   80108f72 <i8254_send>
8010924a:	83 c4 10             	add    $0x10,%esp
8010924d:	89 45 f0             	mov    %eax,-0x10(%ebp)
    while(res == -1){
80109250:	eb 22                	jmp    80109274 <arp_scan+0x65>
      microdelay(1);
80109252:	83 ec 0c             	sub    $0xc,%esp
80109255:	6a 01                	push   $0x1
80109257:	e8 a1 9d ff ff       	call   80102ffd <microdelay>
8010925c:	83 c4 10             	add    $0x10,%esp
      res = i8254_send(send,send_size);
8010925f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109262:	83 ec 08             	sub    $0x8,%esp
80109265:	50                   	push   %eax
80109266:	ff 75 ec             	push   -0x14(%ebp)
80109269:	e8 04 fd ff ff       	call   80108f72 <i8254_send>
8010926e:	83 c4 10             	add    $0x10,%esp
80109271:	89 45 f0             	mov    %eax,-0x10(%ebp)
    while(res == -1){
80109274:	83 7d f0 ff          	cmpl   $0xffffffff,-0x10(%ebp)
80109278:	74 d8                	je     80109252 <arp_scan+0x43>
    }
    kfree((char *)send);
8010927a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010927d:	83 ec 0c             	sub    $0xc,%esp
80109280:	50                   	push   %eax
80109281:	e8 4c 99 ff ff       	call   80102bd2 <kfree>
80109286:	83 c4 10             	add    $0x10,%esp
  for(int i=0;i<256;i++){
80109289:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010928d:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80109294:	7e 88                	jle    8010921e <arp_scan+0xf>
  }
}
80109296:	90                   	nop
80109297:	90                   	nop
80109298:	c9                   	leave
80109299:	c3                   	ret

8010929a <arp_broadcast>:

void arp_broadcast(uint send,uint *send_size,uint ip){
8010929a:	55                   	push   %ebp
8010929b:	89 e5                	mov    %esp,%ebp
8010929d:	83 ec 28             	sub    $0x28,%esp
  uchar dst_ip[4] = {10,0,1,ip};
801092a0:	c6 45 ec 0a          	movb   $0xa,-0x14(%ebp)
801092a4:	c6 45 ed 00          	movb   $0x0,-0x13(%ebp)
801092a8:	c6 45 ee 01          	movb   $0x1,-0x12(%ebp)
801092ac:	8b 45 10             	mov    0x10(%ebp),%eax
801092af:	88 45 ef             	mov    %al,-0x11(%ebp)
  uchar dst_mac_eth[6] = {0xff,0xff,0xff,0xff,0xff,0xff};
801092b2:	c7 45 e6 ff ff ff ff 	movl   $0xffffffff,-0x1a(%ebp)
801092b9:	66 c7 45 ea ff ff    	movw   $0xffff,-0x16(%ebp)
  uchar dst_mac_arp[6] = {0,0,0,0,0,0};
801092bf:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
801092c6:	66 c7 45 e4 00 00    	movw   $0x0,-0x1c(%ebp)
  
  *send_size = sizeof(struct eth_pkt) + sizeof(struct arp_pkt);
801092cc:	8b 45 0c             	mov    0xc(%ebp),%eax
801092cf:	c7 00 2c 00 00 00    	movl   $0x2c,(%eax)

  struct eth_pkt *reply_eth = (struct eth_pkt *)send;
801092d5:	8b 45 08             	mov    0x8(%ebp),%eax
801092d8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct arp_pkt *reply_arp = (struct arp_pkt *)(send + sizeof(struct eth_pkt));
801092db:	8b 45 08             	mov    0x8(%ebp),%eax
801092de:	83 c0 0e             	add    $0xe,%eax
801092e1:	89 45 f0             	mov    %eax,-0x10(%ebp)
  
  reply_eth->type[0] = 0x08;
801092e4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801092e7:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  reply_eth->type[1] = 0x06;
801092eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801092ee:	c6 40 0d 06          	movb   $0x6,0xd(%eax)
  memmove(reply_eth->dst_mac,dst_mac_eth,6);
801092f2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801092f5:	83 ec 04             	sub    $0x4,%esp
801092f8:	6a 06                	push   $0x6
801092fa:	8d 55 e6             	lea    -0x1a(%ebp),%edx
801092fd:	52                   	push   %edx
801092fe:	50                   	push   %eax
801092ff:	e8 f3 bb ff ff       	call   80104ef7 <memmove>
80109304:	83 c4 10             	add    $0x10,%esp
  memmove(reply_eth->src_mac,mac_addr,6);
80109307:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010930a:	83 c0 06             	add    $0x6,%eax
8010930d:	83 ec 04             	sub    $0x4,%esp
80109310:	6a 06                	push   $0x6
80109312:	68 c0 9d 11 80       	push   $0x80119dc0
80109317:	50                   	push   %eax
80109318:	e8 da bb ff ff       	call   80104ef7 <memmove>
8010931d:	83 c4 10             	add    $0x10,%esp

  reply_arp->hrd_type = ARP_HARDWARE_TYPE;
80109320:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109323:	66 c7 00 00 01       	movw   $0x100,(%eax)
  reply_arp->pro_type = ARP_PROTOCOL_TYPE;
80109328:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010932b:	66 c7 40 02 08 00    	movw   $0x8,0x2(%eax)
  reply_arp->hrd_len = 6;
80109331:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109334:	c6 40 04 06          	movb   $0x6,0x4(%eax)
  reply_arp->pro_len = 4;
80109338:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010933b:	c6 40 05 04          	movb   $0x4,0x5(%eax)
  reply_arp->op = ARP_OPS_REQUEST;
8010933f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109342:	66 c7 40 06 00 01    	movw   $0x100,0x6(%eax)
  memmove(reply_arp->dst_mac,dst_mac_arp,6);
80109348:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010934b:	8d 50 12             	lea    0x12(%eax),%edx
8010934e:	83 ec 04             	sub    $0x4,%esp
80109351:	6a 06                	push   $0x6
80109353:	8d 45 e0             	lea    -0x20(%ebp),%eax
80109356:	50                   	push   %eax
80109357:	52                   	push   %edx
80109358:	e8 9a bb ff ff       	call   80104ef7 <memmove>
8010935d:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->dst_ip,dst_ip,4);
80109360:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109363:	8d 50 18             	lea    0x18(%eax),%edx
80109366:	83 ec 04             	sub    $0x4,%esp
80109369:	6a 04                	push   $0x4
8010936b:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010936e:	50                   	push   %eax
8010936f:	52                   	push   %edx
80109370:	e8 82 bb ff ff       	call   80104ef7 <memmove>
80109375:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_mac,mac_addr,6);
80109378:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010937b:	83 c0 08             	add    $0x8,%eax
8010937e:	83 ec 04             	sub    $0x4,%esp
80109381:	6a 06                	push   $0x6
80109383:	68 c0 9d 11 80       	push   $0x80119dc0
80109388:	50                   	push   %eax
80109389:	e8 69 bb ff ff       	call   80104ef7 <memmove>
8010938e:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_ip,my_ip,4);
80109391:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109394:	83 c0 0e             	add    $0xe,%eax
80109397:	83 ec 04             	sub    $0x4,%esp
8010939a:	6a 04                	push   $0x4
8010939c:	68 e4 f4 10 80       	push   $0x8010f4e4
801093a1:	50                   	push   %eax
801093a2:	e8 50 bb ff ff       	call   80104ef7 <memmove>
801093a7:	83 c4 10             	add    $0x10,%esp
}
801093aa:	90                   	nop
801093ab:	c9                   	leave
801093ac:	c3                   	ret

801093ad <arp_table_update>:

void arp_table_update(struct arp_pkt *recv_arp){
801093ad:	55                   	push   %ebp
801093ae:	89 e5                	mov    %esp,%ebp
801093b0:	83 ec 18             	sub    $0x18,%esp
  int index = arp_table_search(recv_arp->src_ip);
801093b3:	8b 45 08             	mov    0x8(%ebp),%eax
801093b6:	83 c0 0e             	add    $0xe,%eax
801093b9:	83 ec 0c             	sub    $0xc,%esp
801093bc:	50                   	push   %eax
801093bd:	e8 bc 00 00 00       	call   8010947e <arp_table_search>
801093c2:	83 c4 10             	add    $0x10,%esp
801093c5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(index > -1){
801093c8:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801093cc:	78 2d                	js     801093fb <arp_table_update+0x4e>
    memmove(arp_table[index].mac,recv_arp->src_mac,6);
801093ce:	8b 45 08             	mov    0x8(%ebp),%eax
801093d1:	8d 48 08             	lea    0x8(%eax),%ecx
801093d4:	8b 55 f4             	mov    -0xc(%ebp),%edx
801093d7:	89 d0                	mov    %edx,%eax
801093d9:	c1 e0 02             	shl    $0x2,%eax
801093dc:	01 d0                	add    %edx,%eax
801093de:	01 c0                	add    %eax,%eax
801093e0:	01 d0                	add    %edx,%eax
801093e2:	05 e0 9d 11 80       	add    $0x80119de0,%eax
801093e7:	83 c0 04             	add    $0x4,%eax
801093ea:	83 ec 04             	sub    $0x4,%esp
801093ed:	6a 06                	push   $0x6
801093ef:	51                   	push   %ecx
801093f0:	50                   	push   %eax
801093f1:	e8 01 bb ff ff       	call   80104ef7 <memmove>
801093f6:	83 c4 10             	add    $0x10,%esp
801093f9:	eb 70                	jmp    8010946b <arp_table_update+0xbe>
  }else{
    index += 1;
801093fb:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    index = -index;
801093ff:	f7 5d f4             	negl   -0xc(%ebp)
    memmove(arp_table[index].mac,recv_arp->src_mac,6);
80109402:	8b 45 08             	mov    0x8(%ebp),%eax
80109405:	8d 48 08             	lea    0x8(%eax),%ecx
80109408:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010940b:	89 d0                	mov    %edx,%eax
8010940d:	c1 e0 02             	shl    $0x2,%eax
80109410:	01 d0                	add    %edx,%eax
80109412:	01 c0                	add    %eax,%eax
80109414:	01 d0                	add    %edx,%eax
80109416:	05 e0 9d 11 80       	add    $0x80119de0,%eax
8010941b:	83 c0 04             	add    $0x4,%eax
8010941e:	83 ec 04             	sub    $0x4,%esp
80109421:	6a 06                	push   $0x6
80109423:	51                   	push   %ecx
80109424:	50                   	push   %eax
80109425:	e8 cd ba ff ff       	call   80104ef7 <memmove>
8010942a:	83 c4 10             	add    $0x10,%esp
    memmove(arp_table[index].ip,recv_arp->src_ip,4);
8010942d:	8b 45 08             	mov    0x8(%ebp),%eax
80109430:	8d 48 0e             	lea    0xe(%eax),%ecx
80109433:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109436:	89 d0                	mov    %edx,%eax
80109438:	c1 e0 02             	shl    $0x2,%eax
8010943b:	01 d0                	add    %edx,%eax
8010943d:	01 c0                	add    %eax,%eax
8010943f:	01 d0                	add    %edx,%eax
80109441:	05 e0 9d 11 80       	add    $0x80119de0,%eax
80109446:	83 ec 04             	sub    $0x4,%esp
80109449:	6a 04                	push   $0x4
8010944b:	51                   	push   %ecx
8010944c:	50                   	push   %eax
8010944d:	e8 a5 ba ff ff       	call   80104ef7 <memmove>
80109452:	83 c4 10             	add    $0x10,%esp
    arp_table[index].use = 1;
80109455:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109458:	89 d0                	mov    %edx,%eax
8010945a:	c1 e0 02             	shl    $0x2,%eax
8010945d:	01 d0                	add    %edx,%eax
8010945f:	01 c0                	add    %eax,%eax
80109461:	01 d0                	add    %edx,%eax
80109463:	05 ea 9d 11 80       	add    $0x80119dea,%eax
80109468:	c6 00 01             	movb   $0x1,(%eax)
  }
  print_arp_table(arp_table);
8010946b:	83 ec 0c             	sub    $0xc,%esp
8010946e:	68 e0 9d 11 80       	push   $0x80119de0
80109473:	e8 83 00 00 00       	call   801094fb <print_arp_table>
80109478:	83 c4 10             	add    $0x10,%esp
}
8010947b:	90                   	nop
8010947c:	c9                   	leave
8010947d:	c3                   	ret

8010947e <arp_table_search>:

int arp_table_search(uchar *ip){
8010947e:	55                   	push   %ebp
8010947f:	89 e5                	mov    %esp,%ebp
80109481:	83 ec 18             	sub    $0x18,%esp
  int empty=1;
80109484:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
  for(int i=0;i<ARP_TABLE_MAX;i++){
8010948b:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80109492:	eb 59                	jmp    801094ed <arp_table_search+0x6f>
    if(memcmp(arp_table[i].ip,ip,4) == 0){
80109494:	8b 55 f0             	mov    -0x10(%ebp),%edx
80109497:	89 d0                	mov    %edx,%eax
80109499:	c1 e0 02             	shl    $0x2,%eax
8010949c:	01 d0                	add    %edx,%eax
8010949e:	01 c0                	add    %eax,%eax
801094a0:	01 d0                	add    %edx,%eax
801094a2:	05 e0 9d 11 80       	add    $0x80119de0,%eax
801094a7:	83 ec 04             	sub    $0x4,%esp
801094aa:	6a 04                	push   $0x4
801094ac:	ff 75 08             	push   0x8(%ebp)
801094af:	50                   	push   %eax
801094b0:	e8 ea b9 ff ff       	call   80104e9f <memcmp>
801094b5:	83 c4 10             	add    $0x10,%esp
801094b8:	85 c0                	test   %eax,%eax
801094ba:	75 05                	jne    801094c1 <arp_table_search+0x43>
      return i;
801094bc:	8b 45 f0             	mov    -0x10(%ebp),%eax
801094bf:	eb 38                	jmp    801094f9 <arp_table_search+0x7b>
    }
    if(arp_table[i].use == 0 && empty == 1){
801094c1:	8b 55 f0             	mov    -0x10(%ebp),%edx
801094c4:	89 d0                	mov    %edx,%eax
801094c6:	c1 e0 02             	shl    $0x2,%eax
801094c9:	01 d0                	add    %edx,%eax
801094cb:	01 c0                	add    %eax,%eax
801094cd:	01 d0                	add    %edx,%eax
801094cf:	05 ea 9d 11 80       	add    $0x80119dea,%eax
801094d4:	0f b6 00             	movzbl (%eax),%eax
801094d7:	84 c0                	test   %al,%al
801094d9:	75 0e                	jne    801094e9 <arp_table_search+0x6b>
801094db:	83 7d f4 01          	cmpl   $0x1,-0xc(%ebp)
801094df:	75 08                	jne    801094e9 <arp_table_search+0x6b>
      empty = -i;
801094e1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801094e4:	f7 d8                	neg    %eax
801094e6:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(int i=0;i<ARP_TABLE_MAX;i++){
801094e9:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
801094ed:	83 7d f0 3f          	cmpl   $0x3f,-0x10(%ebp)
801094f1:	7e a1                	jle    80109494 <arp_table_search+0x16>
    }
  }
  return empty-1;
801094f3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801094f6:	83 e8 01             	sub    $0x1,%eax
}
801094f9:	c9                   	leave
801094fa:	c3                   	ret

801094fb <print_arp_table>:

void print_arp_table(){
801094fb:	55                   	push   %ebp
801094fc:	89 e5                	mov    %esp,%ebp
801094fe:	83 ec 18             	sub    $0x18,%esp
  for(int i=0;i < ARP_TABLE_MAX;i++){
80109501:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80109508:	e9 92 00 00 00       	jmp    8010959f <print_arp_table+0xa4>
    if(arp_table[i].use != 0){
8010950d:	8b 55 f4             	mov    -0xc(%ebp),%edx
80109510:	89 d0                	mov    %edx,%eax
80109512:	c1 e0 02             	shl    $0x2,%eax
80109515:	01 d0                	add    %edx,%eax
80109517:	01 c0                	add    %eax,%eax
80109519:	01 d0                	add    %edx,%eax
8010951b:	05 ea 9d 11 80       	add    $0x80119dea,%eax
80109520:	0f b6 00             	movzbl (%eax),%eax
80109523:	84 c0                	test   %al,%al
80109525:	74 74                	je     8010959b <print_arp_table+0xa0>
      cprintf("Entry Num: %d ",i);
80109527:	83 ec 08             	sub    $0x8,%esp
8010952a:	ff 75 f4             	push   -0xc(%ebp)
8010952d:	68 cf c2 10 80       	push   $0x8010c2cf
80109532:	e8 bd 6e ff ff       	call   801003f4 <cprintf>
80109537:	83 c4 10             	add    $0x10,%esp
      print_ipv4(arp_table[i].ip);
8010953a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010953d:	89 d0                	mov    %edx,%eax
8010953f:	c1 e0 02             	shl    $0x2,%eax
80109542:	01 d0                	add    %edx,%eax
80109544:	01 c0                	add    %eax,%eax
80109546:	01 d0                	add    %edx,%eax
80109548:	05 e0 9d 11 80       	add    $0x80119de0,%eax
8010954d:	83 ec 0c             	sub    $0xc,%esp
80109550:	50                   	push   %eax
80109551:	e8 54 02 00 00       	call   801097aa <print_ipv4>
80109556:	83 c4 10             	add    $0x10,%esp
      cprintf(" ");
80109559:	83 ec 0c             	sub    $0xc,%esp
8010955c:	68 de c2 10 80       	push   $0x8010c2de
80109561:	e8 8e 6e ff ff       	call   801003f4 <cprintf>
80109566:	83 c4 10             	add    $0x10,%esp
      print_mac(arp_table[i].mac);
80109569:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010956c:	89 d0                	mov    %edx,%eax
8010956e:	c1 e0 02             	shl    $0x2,%eax
80109571:	01 d0                	add    %edx,%eax
80109573:	01 c0                	add    %eax,%eax
80109575:	01 d0                	add    %edx,%eax
80109577:	05 e0 9d 11 80       	add    $0x80119de0,%eax
8010957c:	83 c0 04             	add    $0x4,%eax
8010957f:	83 ec 0c             	sub    $0xc,%esp
80109582:	50                   	push   %eax
80109583:	e8 70 02 00 00       	call   801097f8 <print_mac>
80109588:	83 c4 10             	add    $0x10,%esp
      cprintf("\n");
8010958b:	83 ec 0c             	sub    $0xc,%esp
8010958e:	68 e0 c2 10 80       	push   $0x8010c2e0
80109593:	e8 5c 6e ff ff       	call   801003f4 <cprintf>
80109598:	83 c4 10             	add    $0x10,%esp
  for(int i=0;i < ARP_TABLE_MAX;i++){
8010959b:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010959f:	83 7d f4 3f          	cmpl   $0x3f,-0xc(%ebp)
801095a3:	0f 8e 64 ff ff ff    	jle    8010950d <print_arp_table+0x12>
    }
  }
}
801095a9:	90                   	nop
801095aa:	90                   	nop
801095ab:	c9                   	leave
801095ac:	c3                   	ret

801095ad <arp_reply_pkt_create>:


void arp_reply_pkt_create(struct arp_pkt *arp_recv,uint send,uint *send_size){
801095ad:	55                   	push   %ebp
801095ae:	89 e5                	mov    %esp,%ebp
801095b0:	83 ec 18             	sub    $0x18,%esp
  *send_size = sizeof(struct eth_pkt) + sizeof(struct arp_pkt);
801095b3:	8b 45 10             	mov    0x10(%ebp),%eax
801095b6:	c7 00 2c 00 00 00    	movl   $0x2c,(%eax)
  
  struct eth_pkt *reply_eth = (struct eth_pkt *)send;
801095bc:	8b 45 0c             	mov    0xc(%ebp),%eax
801095bf:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct arp_pkt *reply_arp = (struct arp_pkt *)(send + sizeof(struct eth_pkt));
801095c2:	8b 45 0c             	mov    0xc(%ebp),%eax
801095c5:	83 c0 0e             	add    $0xe,%eax
801095c8:	89 45 f0             	mov    %eax,-0x10(%ebp)

  reply_eth->type[0] = 0x08;
801095cb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095ce:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  reply_eth->type[1] = 0x06;
801095d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095d5:	c6 40 0d 06          	movb   $0x6,0xd(%eax)
  memmove(reply_eth->dst_mac,arp_recv->src_mac,6);
801095d9:	8b 45 08             	mov    0x8(%ebp),%eax
801095dc:	8d 50 08             	lea    0x8(%eax),%edx
801095df:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095e2:	83 ec 04             	sub    $0x4,%esp
801095e5:	6a 06                	push   $0x6
801095e7:	52                   	push   %edx
801095e8:	50                   	push   %eax
801095e9:	e8 09 b9 ff ff       	call   80104ef7 <memmove>
801095ee:	83 c4 10             	add    $0x10,%esp
  memmove(reply_eth->src_mac,mac_addr,6);
801095f1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801095f4:	83 c0 06             	add    $0x6,%eax
801095f7:	83 ec 04             	sub    $0x4,%esp
801095fa:	6a 06                	push   $0x6
801095fc:	68 c0 9d 11 80       	push   $0x80119dc0
80109601:	50                   	push   %eax
80109602:	e8 f0 b8 ff ff       	call   80104ef7 <memmove>
80109607:	83 c4 10             	add    $0x10,%esp

  reply_arp->hrd_type = ARP_HARDWARE_TYPE;
8010960a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010960d:	66 c7 00 00 01       	movw   $0x100,(%eax)
  reply_arp->pro_type = ARP_PROTOCOL_TYPE;
80109612:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109615:	66 c7 40 02 08 00    	movw   $0x8,0x2(%eax)
  reply_arp->hrd_len = 6;
8010961b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010961e:	c6 40 04 06          	movb   $0x6,0x4(%eax)
  reply_arp->pro_len = 4;
80109622:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109625:	c6 40 05 04          	movb   $0x4,0x5(%eax)
  reply_arp->op = ARP_OPS_REPLY;
80109629:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010962c:	66 c7 40 06 00 02    	movw   $0x200,0x6(%eax)
  memmove(reply_arp->dst_mac,arp_recv->src_mac,6);
80109632:	8b 45 08             	mov    0x8(%ebp),%eax
80109635:	8d 50 08             	lea    0x8(%eax),%edx
80109638:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010963b:	83 c0 12             	add    $0x12,%eax
8010963e:	83 ec 04             	sub    $0x4,%esp
80109641:	6a 06                	push   $0x6
80109643:	52                   	push   %edx
80109644:	50                   	push   %eax
80109645:	e8 ad b8 ff ff       	call   80104ef7 <memmove>
8010964a:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->dst_ip,arp_recv->src_ip,4);
8010964d:	8b 45 08             	mov    0x8(%ebp),%eax
80109650:	8d 50 0e             	lea    0xe(%eax),%edx
80109653:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109656:	83 c0 18             	add    $0x18,%eax
80109659:	83 ec 04             	sub    $0x4,%esp
8010965c:	6a 04                	push   $0x4
8010965e:	52                   	push   %edx
8010965f:	50                   	push   %eax
80109660:	e8 92 b8 ff ff       	call   80104ef7 <memmove>
80109665:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_mac,mac_addr,6);
80109668:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010966b:	83 c0 08             	add    $0x8,%eax
8010966e:	83 ec 04             	sub    $0x4,%esp
80109671:	6a 06                	push   $0x6
80109673:	68 c0 9d 11 80       	push   $0x80119dc0
80109678:	50                   	push   %eax
80109679:	e8 79 b8 ff ff       	call   80104ef7 <memmove>
8010967e:	83 c4 10             	add    $0x10,%esp
  memmove(reply_arp->src_ip,my_ip,4);
80109681:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109684:	83 c0 0e             	add    $0xe,%eax
80109687:	83 ec 04             	sub    $0x4,%esp
8010968a:	6a 04                	push   $0x4
8010968c:	68 e4 f4 10 80       	push   $0x8010f4e4
80109691:	50                   	push   %eax
80109692:	e8 60 b8 ff ff       	call   80104ef7 <memmove>
80109697:	83 c4 10             	add    $0x10,%esp
}
8010969a:	90                   	nop
8010969b:	c9                   	leave
8010969c:	c3                   	ret

8010969d <print_arp_info>:

void print_arp_info(struct arp_pkt* arp_p){
8010969d:	55                   	push   %ebp
8010969e:	89 e5                	mov    %esp,%ebp
801096a0:	83 ec 08             	sub    $0x8,%esp
  cprintf("--------Source-------\n");
801096a3:	83 ec 0c             	sub    $0xc,%esp
801096a6:	68 e2 c2 10 80       	push   $0x8010c2e2
801096ab:	e8 44 6d ff ff       	call   801003f4 <cprintf>
801096b0:	83 c4 10             	add    $0x10,%esp
  print_ipv4(arp_p->src_ip);
801096b3:	8b 45 08             	mov    0x8(%ebp),%eax
801096b6:	83 c0 0e             	add    $0xe,%eax
801096b9:	83 ec 0c             	sub    $0xc,%esp
801096bc:	50                   	push   %eax
801096bd:	e8 e8 00 00 00       	call   801097aa <print_ipv4>
801096c2:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
801096c5:	83 ec 0c             	sub    $0xc,%esp
801096c8:	68 e0 c2 10 80       	push   $0x8010c2e0
801096cd:	e8 22 6d ff ff       	call   801003f4 <cprintf>
801096d2:	83 c4 10             	add    $0x10,%esp
  print_mac(arp_p->src_mac);
801096d5:	8b 45 08             	mov    0x8(%ebp),%eax
801096d8:	83 c0 08             	add    $0x8,%eax
801096db:	83 ec 0c             	sub    $0xc,%esp
801096de:	50                   	push   %eax
801096df:	e8 14 01 00 00       	call   801097f8 <print_mac>
801096e4:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
801096e7:	83 ec 0c             	sub    $0xc,%esp
801096ea:	68 e0 c2 10 80       	push   $0x8010c2e0
801096ef:	e8 00 6d ff ff       	call   801003f4 <cprintf>
801096f4:	83 c4 10             	add    $0x10,%esp
  cprintf("-----Destination-----\n");
801096f7:	83 ec 0c             	sub    $0xc,%esp
801096fa:	68 f9 c2 10 80       	push   $0x8010c2f9
801096ff:	e8 f0 6c ff ff       	call   801003f4 <cprintf>
80109704:	83 c4 10             	add    $0x10,%esp
  print_ipv4(arp_p->dst_ip);
80109707:	8b 45 08             	mov    0x8(%ebp),%eax
8010970a:	83 c0 18             	add    $0x18,%eax
8010970d:	83 ec 0c             	sub    $0xc,%esp
80109710:	50                   	push   %eax
80109711:	e8 94 00 00 00       	call   801097aa <print_ipv4>
80109716:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
80109719:	83 ec 0c             	sub    $0xc,%esp
8010971c:	68 e0 c2 10 80       	push   $0x8010c2e0
80109721:	e8 ce 6c ff ff       	call   801003f4 <cprintf>
80109726:	83 c4 10             	add    $0x10,%esp
  print_mac(arp_p->dst_mac);
80109729:	8b 45 08             	mov    0x8(%ebp),%eax
8010972c:	83 c0 12             	add    $0x12,%eax
8010972f:	83 ec 0c             	sub    $0xc,%esp
80109732:	50                   	push   %eax
80109733:	e8 c0 00 00 00       	call   801097f8 <print_mac>
80109738:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
8010973b:	83 ec 0c             	sub    $0xc,%esp
8010973e:	68 e0 c2 10 80       	push   $0x8010c2e0
80109743:	e8 ac 6c ff ff       	call   801003f4 <cprintf>
80109748:	83 c4 10             	add    $0x10,%esp
  cprintf("Operation: ");
8010974b:	83 ec 0c             	sub    $0xc,%esp
8010974e:	68 10 c3 10 80       	push   $0x8010c310
80109753:	e8 9c 6c ff ff       	call   801003f4 <cprintf>
80109758:	83 c4 10             	add    $0x10,%esp
  if(arp_p->op == ARP_OPS_REQUEST) cprintf("Request\n");
8010975b:	8b 45 08             	mov    0x8(%ebp),%eax
8010975e:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109762:	66 3d 00 01          	cmp    $0x100,%ax
80109766:	75 12                	jne    8010977a <print_arp_info+0xdd>
80109768:	83 ec 0c             	sub    $0xc,%esp
8010976b:	68 1c c3 10 80       	push   $0x8010c31c
80109770:	e8 7f 6c ff ff       	call   801003f4 <cprintf>
80109775:	83 c4 10             	add    $0x10,%esp
80109778:	eb 1d                	jmp    80109797 <print_arp_info+0xfa>
  else if(arp_p->op == ARP_OPS_REPLY) {
8010977a:	8b 45 08             	mov    0x8(%ebp),%eax
8010977d:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109781:	66 3d 00 02          	cmp    $0x200,%ax
80109785:	75 10                	jne    80109797 <print_arp_info+0xfa>
    cprintf("Reply\n");
80109787:	83 ec 0c             	sub    $0xc,%esp
8010978a:	68 25 c3 10 80       	push   $0x8010c325
8010978f:	e8 60 6c ff ff       	call   801003f4 <cprintf>
80109794:	83 c4 10             	add    $0x10,%esp
  }
  cprintf("\n");
80109797:	83 ec 0c             	sub    $0xc,%esp
8010979a:	68 e0 c2 10 80       	push   $0x8010c2e0
8010979f:	e8 50 6c ff ff       	call   801003f4 <cprintf>
801097a4:	83 c4 10             	add    $0x10,%esp
}
801097a7:	90                   	nop
801097a8:	c9                   	leave
801097a9:	c3                   	ret

801097aa <print_ipv4>:

void print_ipv4(uchar *ip){
801097aa:	55                   	push   %ebp
801097ab:	89 e5                	mov    %esp,%ebp
801097ad:	53                   	push   %ebx
801097ae:	83 ec 04             	sub    $0x4,%esp
  cprintf("IP address: %d.%d.%d.%d",ip[0],ip[1],ip[2],ip[3]);
801097b1:	8b 45 08             	mov    0x8(%ebp),%eax
801097b4:	83 c0 03             	add    $0x3,%eax
801097b7:	0f b6 00             	movzbl (%eax),%eax
801097ba:	0f b6 d8             	movzbl %al,%ebx
801097bd:	8b 45 08             	mov    0x8(%ebp),%eax
801097c0:	83 c0 02             	add    $0x2,%eax
801097c3:	0f b6 00             	movzbl (%eax),%eax
801097c6:	0f b6 c8             	movzbl %al,%ecx
801097c9:	8b 45 08             	mov    0x8(%ebp),%eax
801097cc:	83 c0 01             	add    $0x1,%eax
801097cf:	0f b6 00             	movzbl (%eax),%eax
801097d2:	0f b6 d0             	movzbl %al,%edx
801097d5:	8b 45 08             	mov    0x8(%ebp),%eax
801097d8:	0f b6 00             	movzbl (%eax),%eax
801097db:	0f b6 c0             	movzbl %al,%eax
801097de:	83 ec 0c             	sub    $0xc,%esp
801097e1:	53                   	push   %ebx
801097e2:	51                   	push   %ecx
801097e3:	52                   	push   %edx
801097e4:	50                   	push   %eax
801097e5:	68 2c c3 10 80       	push   $0x8010c32c
801097ea:	e8 05 6c ff ff       	call   801003f4 <cprintf>
801097ef:	83 c4 20             	add    $0x20,%esp
}
801097f2:	90                   	nop
801097f3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801097f6:	c9                   	leave
801097f7:	c3                   	ret

801097f8 <print_mac>:

void print_mac(uchar *mac){
801097f8:	55                   	push   %ebp
801097f9:	89 e5                	mov    %esp,%ebp
801097fb:	57                   	push   %edi
801097fc:	56                   	push   %esi
801097fd:	53                   	push   %ebx
801097fe:	83 ec 0c             	sub    $0xc,%esp
  cprintf("MAC address: %x:%x:%x:%x:%x:%x",mac[0],mac[1],mac[2],mac[3],mac[4],mac[5]);
80109801:	8b 45 08             	mov    0x8(%ebp),%eax
80109804:	83 c0 05             	add    $0x5,%eax
80109807:	0f b6 00             	movzbl (%eax),%eax
8010980a:	0f b6 f8             	movzbl %al,%edi
8010980d:	8b 45 08             	mov    0x8(%ebp),%eax
80109810:	83 c0 04             	add    $0x4,%eax
80109813:	0f b6 00             	movzbl (%eax),%eax
80109816:	0f b6 f0             	movzbl %al,%esi
80109819:	8b 45 08             	mov    0x8(%ebp),%eax
8010981c:	83 c0 03             	add    $0x3,%eax
8010981f:	0f b6 00             	movzbl (%eax),%eax
80109822:	0f b6 d8             	movzbl %al,%ebx
80109825:	8b 45 08             	mov    0x8(%ebp),%eax
80109828:	83 c0 02             	add    $0x2,%eax
8010982b:	0f b6 00             	movzbl (%eax),%eax
8010982e:	0f b6 c8             	movzbl %al,%ecx
80109831:	8b 45 08             	mov    0x8(%ebp),%eax
80109834:	83 c0 01             	add    $0x1,%eax
80109837:	0f b6 00             	movzbl (%eax),%eax
8010983a:	0f b6 d0             	movzbl %al,%edx
8010983d:	8b 45 08             	mov    0x8(%ebp),%eax
80109840:	0f b6 00             	movzbl (%eax),%eax
80109843:	0f b6 c0             	movzbl %al,%eax
80109846:	83 ec 04             	sub    $0x4,%esp
80109849:	57                   	push   %edi
8010984a:	56                   	push   %esi
8010984b:	53                   	push   %ebx
8010984c:	51                   	push   %ecx
8010984d:	52                   	push   %edx
8010984e:	50                   	push   %eax
8010984f:	68 44 c3 10 80       	push   $0x8010c344
80109854:	e8 9b 6b ff ff       	call   801003f4 <cprintf>
80109859:	83 c4 20             	add    $0x20,%esp
}
8010985c:	90                   	nop
8010985d:	8d 65 f4             	lea    -0xc(%ebp),%esp
80109860:	5b                   	pop    %ebx
80109861:	5e                   	pop    %esi
80109862:	5f                   	pop    %edi
80109863:	5d                   	pop    %ebp
80109864:	c3                   	ret

80109865 <eth_proc>:
#include "arp.h"
#include "types.h"
#include "eth.h"
#include "defs.h"
#include "ipv4.h"
void eth_proc(uint buffer_addr){
80109865:	55                   	push   %ebp
80109866:	89 e5                	mov    %esp,%ebp
80109868:	83 ec 18             	sub    $0x18,%esp
  struct eth_pkt *eth_pkt = (struct eth_pkt *)buffer_addr;
8010986b:	8b 45 08             	mov    0x8(%ebp),%eax
8010986e:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint pkt_addr = buffer_addr+sizeof(struct eth_pkt);
80109871:	8b 45 08             	mov    0x8(%ebp),%eax
80109874:	83 c0 0e             	add    $0xe,%eax
80109877:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x06){
8010987a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010987d:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80109881:	3c 08                	cmp    $0x8,%al
80109883:	75 1b                	jne    801098a0 <eth_proc+0x3b>
80109885:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109888:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
8010988c:	3c 06                	cmp    $0x6,%al
8010988e:	75 10                	jne    801098a0 <eth_proc+0x3b>
    arp_proc(pkt_addr);
80109890:	83 ec 0c             	sub    $0xc,%esp
80109893:	ff 75 f0             	push   -0x10(%ebp)
80109896:	e8 01 f8 ff ff       	call   8010909c <arp_proc>
8010989b:	83 c4 10             	add    $0x10,%esp
  }else if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x00){
    ipv4_proc(buffer_addr);
  }else{
  }
}
8010989e:	eb 24                	jmp    801098c4 <eth_proc+0x5f>
  }else if(eth_pkt->type[0] == 0x08 && eth_pkt->type[1] == 0x00){
801098a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801098a3:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
801098a7:	3c 08                	cmp    $0x8,%al
801098a9:	75 19                	jne    801098c4 <eth_proc+0x5f>
801098ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801098ae:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
801098b2:	84 c0                	test   %al,%al
801098b4:	75 0e                	jne    801098c4 <eth_proc+0x5f>
    ipv4_proc(buffer_addr);
801098b6:	83 ec 0c             	sub    $0xc,%esp
801098b9:	ff 75 08             	push   0x8(%ebp)
801098bc:	e8 8d 00 00 00       	call   8010994e <ipv4_proc>
801098c1:	83 c4 10             	add    $0x10,%esp
}
801098c4:	90                   	nop
801098c5:	c9                   	leave
801098c6:	c3                   	ret

801098c7 <N2H_ushort>:

ushort N2H_ushort(ushort value){
801098c7:	55                   	push   %ebp
801098c8:	89 e5                	mov    %esp,%ebp
801098ca:	83 ec 04             	sub    $0x4,%esp
801098cd:	8b 45 08             	mov    0x8(%ebp),%eax
801098d0:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  return (((value)&0xFF)<<8)+(value>>8);
801098d4:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801098d8:	66 c1 c0 08          	rol    $0x8,%ax
}
801098dc:	c9                   	leave
801098dd:	c3                   	ret

801098de <H2N_ushort>:

ushort H2N_ushort(ushort value){
801098de:	55                   	push   %ebp
801098df:	89 e5                	mov    %esp,%ebp
801098e1:	83 ec 04             	sub    $0x4,%esp
801098e4:	8b 45 08             	mov    0x8(%ebp),%eax
801098e7:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  return (((value)&0xFF)<<8)+(value>>8);
801098eb:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801098ef:	66 c1 c0 08          	rol    $0x8,%ax
}
801098f3:	c9                   	leave
801098f4:	c3                   	ret

801098f5 <H2N_uint>:

uint H2N_uint(uint value){
801098f5:	55                   	push   %ebp
801098f6:	89 e5                	mov    %esp,%ebp
  return ((value&0xF)<<24)+((value&0xF0)<<8)+((value&0xF00)>>8)+((value&0xF000)>>24);
801098f8:	8b 45 08             	mov    0x8(%ebp),%eax
801098fb:	c1 e0 18             	shl    $0x18,%eax
801098fe:	25 00 00 00 0f       	and    $0xf000000,%eax
80109903:	89 c2                	mov    %eax,%edx
80109905:	8b 45 08             	mov    0x8(%ebp),%eax
80109908:	c1 e0 08             	shl    $0x8,%eax
8010990b:	25 00 f0 00 00       	and    $0xf000,%eax
80109910:	09 c2                	or     %eax,%edx
80109912:	8b 45 08             	mov    0x8(%ebp),%eax
80109915:	c1 e8 08             	shr    $0x8,%eax
80109918:	83 e0 0f             	and    $0xf,%eax
8010991b:	01 d0                	add    %edx,%eax
}
8010991d:	5d                   	pop    %ebp
8010991e:	c3                   	ret

8010991f <N2H_uint>:

uint N2H_uint(uint value){
8010991f:	55                   	push   %ebp
80109920:	89 e5                	mov    %esp,%ebp
  return ((value&0xFF)<<24)+((value&0xFF00)<<8)+((value&0xFF0000)>>8)+((value&0xFF000000)>>24);
80109922:	8b 45 08             	mov    0x8(%ebp),%eax
80109925:	c1 e0 18             	shl    $0x18,%eax
80109928:	89 c2                	mov    %eax,%edx
8010992a:	8b 45 08             	mov    0x8(%ebp),%eax
8010992d:	c1 e0 08             	shl    $0x8,%eax
80109930:	25 00 00 ff 00       	and    $0xff0000,%eax
80109935:	01 c2                	add    %eax,%edx
80109937:	8b 45 08             	mov    0x8(%ebp),%eax
8010993a:	c1 e8 08             	shr    $0x8,%eax
8010993d:	25 00 ff 00 00       	and    $0xff00,%eax
80109942:	01 c2                	add    %eax,%edx
80109944:	8b 45 08             	mov    0x8(%ebp),%eax
80109947:	c1 e8 18             	shr    $0x18,%eax
8010994a:	01 d0                	add    %edx,%eax
}
8010994c:	5d                   	pop    %ebp
8010994d:	c3                   	ret

8010994e <ipv4_proc>:
extern uchar mac_addr[6];
extern uchar my_ip[4];

int ip_id = -1;
ushort send_id = 0;
void ipv4_proc(uint buffer_addr){
8010994e:	55                   	push   %ebp
8010994f:	89 e5                	mov    %esp,%ebp
80109951:	83 ec 18             	sub    $0x18,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr+14);
80109954:	8b 45 08             	mov    0x8(%ebp),%eax
80109957:	83 c0 0e             	add    $0xe,%eax
8010995a:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(ip_id != ipv4_p->id && memcmp(my_ip,ipv4_p->src_ip,4) != 0){
8010995d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109960:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109964:	0f b7 d0             	movzwl %ax,%edx
80109967:	a1 e8 f4 10 80       	mov    0x8010f4e8,%eax
8010996c:	39 c2                	cmp    %eax,%edx
8010996e:	74 60                	je     801099d0 <ipv4_proc+0x82>
80109970:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109973:	83 c0 0c             	add    $0xc,%eax
80109976:	83 ec 04             	sub    $0x4,%esp
80109979:	6a 04                	push   $0x4
8010997b:	50                   	push   %eax
8010997c:	68 e4 f4 10 80       	push   $0x8010f4e4
80109981:	e8 19 b5 ff ff       	call   80104e9f <memcmp>
80109986:	83 c4 10             	add    $0x10,%esp
80109989:	85 c0                	test   %eax,%eax
8010998b:	74 43                	je     801099d0 <ipv4_proc+0x82>
    ip_id = ipv4_p->id;
8010998d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109990:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109994:	0f b7 c0             	movzwl %ax,%eax
80109997:	a3 e8 f4 10 80       	mov    %eax,0x8010f4e8
      if(ipv4_p->protocol == IPV4_TYPE_ICMP){
8010999c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010999f:	0f b6 40 09          	movzbl 0x9(%eax),%eax
801099a3:	3c 01                	cmp    $0x1,%al
801099a5:	75 10                	jne    801099b7 <ipv4_proc+0x69>
        icmp_proc(buffer_addr);
801099a7:	83 ec 0c             	sub    $0xc,%esp
801099aa:	ff 75 08             	push   0x8(%ebp)
801099ad:	e8 a3 00 00 00       	call   80109a55 <icmp_proc>
801099b2:	83 c4 10             	add    $0x10,%esp
      }else if(ipv4_p->protocol == IPV4_TYPE_TCP){
        tcp_proc(buffer_addr);
      }
  }
}
801099b5:	eb 19                	jmp    801099d0 <ipv4_proc+0x82>
      }else if(ipv4_p->protocol == IPV4_TYPE_TCP){
801099b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801099ba:	0f b6 40 09          	movzbl 0x9(%eax),%eax
801099be:	3c 06                	cmp    $0x6,%al
801099c0:	75 0e                	jne    801099d0 <ipv4_proc+0x82>
        tcp_proc(buffer_addr);
801099c2:	83 ec 0c             	sub    $0xc,%esp
801099c5:	ff 75 08             	push   0x8(%ebp)
801099c8:	e8 b3 03 00 00       	call   80109d80 <tcp_proc>
801099cd:	83 c4 10             	add    $0x10,%esp
}
801099d0:	90                   	nop
801099d1:	c9                   	leave
801099d2:	c3                   	ret

801099d3 <ipv4_chksum>:

ushort ipv4_chksum(uint ipv4_addr){
801099d3:	55                   	push   %ebp
801099d4:	89 e5                	mov    %esp,%ebp
801099d6:	83 ec 10             	sub    $0x10,%esp
  uchar* bin = (uchar *)ipv4_addr;
801099d9:	8b 45 08             	mov    0x8(%ebp),%eax
801099dc:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uchar len = (bin[0]&0xF)*2;
801099df:	8b 45 f4             	mov    -0xc(%ebp),%eax
801099e2:	0f b6 00             	movzbl (%eax),%eax
801099e5:	83 e0 0f             	and    $0xf,%eax
801099e8:	01 c0                	add    %eax,%eax
801099ea:	88 45 f3             	mov    %al,-0xd(%ebp)
  uint chk_sum = 0;
801099ed:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  for(int i=0;i<len;i++){
801099f4:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
801099fb:	eb 48                	jmp    80109a45 <ipv4_chksum+0x72>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
801099fd:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109a00:	01 c0                	add    %eax,%eax
80109a02:	89 c2                	mov    %eax,%edx
80109a04:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109a07:	01 d0                	add    %edx,%eax
80109a09:	0f b6 00             	movzbl (%eax),%eax
80109a0c:	0f b6 c0             	movzbl %al,%eax
80109a0f:	c1 e0 08             	shl    $0x8,%eax
80109a12:	89 c2                	mov    %eax,%edx
80109a14:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109a17:	01 c0                	add    %eax,%eax
80109a19:	8d 48 01             	lea    0x1(%eax),%ecx
80109a1c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109a1f:	01 c8                	add    %ecx,%eax
80109a21:	0f b6 00             	movzbl (%eax),%eax
80109a24:	0f b6 c0             	movzbl %al,%eax
80109a27:	01 d0                	add    %edx,%eax
80109a29:	01 45 fc             	add    %eax,-0x4(%ebp)
    if(chk_sum > 0xFFFF){
80109a2c:	81 7d fc ff ff 00 00 	cmpl   $0xffff,-0x4(%ebp)
80109a33:	76 0c                	jbe    80109a41 <ipv4_chksum+0x6e>
      chk_sum = (chk_sum&0xFFFF)+1;
80109a35:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109a38:	0f b7 c0             	movzwl %ax,%eax
80109a3b:	83 c0 01             	add    $0x1,%eax
80109a3e:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(int i=0;i<len;i++){
80109a41:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80109a45:	0f b6 45 f3          	movzbl -0xd(%ebp),%eax
80109a49:	39 45 f8             	cmp    %eax,-0x8(%ebp)
80109a4c:	7c af                	jl     801099fd <ipv4_chksum+0x2a>
    }
  }
  return ~(chk_sum);
80109a4e:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109a51:	f7 d0                	not    %eax
}
80109a53:	c9                   	leave
80109a54:	c3                   	ret

80109a55 <icmp_proc>:
#include "eth.h"

extern uchar mac_addr[6];
extern uchar my_ip[4];
extern ushort send_id;
void icmp_proc(uint buffer_addr){
80109a55:	55                   	push   %ebp
80109a56:	89 e5                	mov    %esp,%ebp
80109a58:	83 ec 18             	sub    $0x18,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr+sizeof(struct eth_pkt));
80109a5b:	8b 45 08             	mov    0x8(%ebp),%eax
80109a5e:	83 c0 0e             	add    $0xe,%eax
80109a61:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct icmp_echo_pkt *icmp_p = (struct icmp_echo_pkt *)((uint)ipv4_p + (ipv4_p->ver&0xF)*4);
80109a64:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109a67:	0f b6 00             	movzbl (%eax),%eax
80109a6a:	0f b6 c0             	movzbl %al,%eax
80109a6d:	83 e0 0f             	and    $0xf,%eax
80109a70:	c1 e0 02             	shl    $0x2,%eax
80109a73:	89 c2                	mov    %eax,%edx
80109a75:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109a78:	01 d0                	add    %edx,%eax
80109a7a:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(icmp_p->code == 0){
80109a7d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109a80:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80109a84:	84 c0                	test   %al,%al
80109a86:	75 4f                	jne    80109ad7 <icmp_proc+0x82>
    if(icmp_p->type == ICMP_TYPE_ECHO_REQUEST){
80109a88:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109a8b:	0f b6 00             	movzbl (%eax),%eax
80109a8e:	3c 08                	cmp    $0x8,%al
80109a90:	75 45                	jne    80109ad7 <icmp_proc+0x82>
      uint send_addr = (uint)kalloc();
80109a92:	e8 d5 91 ff ff       	call   80102c6c <kalloc>
80109a97:	89 45 ec             	mov    %eax,-0x14(%ebp)
      uint send_size = 0;
80109a9a:	c7 45 e8 00 00 00 00 	movl   $0x0,-0x18(%ebp)
      icmp_reply_pkt_create(buffer_addr,send_addr,&send_size);
80109aa1:	83 ec 04             	sub    $0x4,%esp
80109aa4:	8d 45 e8             	lea    -0x18(%ebp),%eax
80109aa7:	50                   	push   %eax
80109aa8:	ff 75 ec             	push   -0x14(%ebp)
80109aab:	ff 75 08             	push   0x8(%ebp)
80109aae:	e8 78 00 00 00       	call   80109b2b <icmp_reply_pkt_create>
80109ab3:	83 c4 10             	add    $0x10,%esp
      i8254_send(send_addr,send_size);
80109ab6:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109ab9:	83 ec 08             	sub    $0x8,%esp
80109abc:	50                   	push   %eax
80109abd:	ff 75 ec             	push   -0x14(%ebp)
80109ac0:	e8 ad f4 ff ff       	call   80108f72 <i8254_send>
80109ac5:	83 c4 10             	add    $0x10,%esp
      kfree((char *)send_addr);
80109ac8:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109acb:	83 ec 0c             	sub    $0xc,%esp
80109ace:	50                   	push   %eax
80109acf:	e8 fe 90 ff ff       	call   80102bd2 <kfree>
80109ad4:	83 c4 10             	add    $0x10,%esp
    }
  }
}
80109ad7:	90                   	nop
80109ad8:	c9                   	leave
80109ad9:	c3                   	ret

80109ada <icmp_proc_req>:

void icmp_proc_req(struct icmp_echo_pkt * icmp_p){
80109ada:	55                   	push   %ebp
80109adb:	89 e5                	mov    %esp,%ebp
80109add:	53                   	push   %ebx
80109ade:	83 ec 04             	sub    $0x4,%esp
  cprintf("ICMP ID:0x%x SEQ NUM:0x%x\n",N2H_ushort(icmp_p->id),N2H_ushort(icmp_p->seq_num));
80109ae1:	8b 45 08             	mov    0x8(%ebp),%eax
80109ae4:	0f b7 40 06          	movzwl 0x6(%eax),%eax
80109ae8:	0f b7 c0             	movzwl %ax,%eax
80109aeb:	83 ec 0c             	sub    $0xc,%esp
80109aee:	50                   	push   %eax
80109aef:	e8 d3 fd ff ff       	call   801098c7 <N2H_ushort>
80109af4:	83 c4 10             	add    $0x10,%esp
80109af7:	0f b7 d8             	movzwl %ax,%ebx
80109afa:	8b 45 08             	mov    0x8(%ebp),%eax
80109afd:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80109b01:	0f b7 c0             	movzwl %ax,%eax
80109b04:	83 ec 0c             	sub    $0xc,%esp
80109b07:	50                   	push   %eax
80109b08:	e8 ba fd ff ff       	call   801098c7 <N2H_ushort>
80109b0d:	83 c4 10             	add    $0x10,%esp
80109b10:	0f b7 c0             	movzwl %ax,%eax
80109b13:	83 ec 04             	sub    $0x4,%esp
80109b16:	53                   	push   %ebx
80109b17:	50                   	push   %eax
80109b18:	68 63 c3 10 80       	push   $0x8010c363
80109b1d:	e8 d2 68 ff ff       	call   801003f4 <cprintf>
80109b22:	83 c4 10             	add    $0x10,%esp
}
80109b25:	90                   	nop
80109b26:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80109b29:	c9                   	leave
80109b2a:	c3                   	ret

80109b2b <icmp_reply_pkt_create>:

void icmp_reply_pkt_create(uint recv_addr,uint send_addr,uint *send_size){
80109b2b:	55                   	push   %ebp
80109b2c:	89 e5                	mov    %esp,%ebp
80109b2e:	83 ec 28             	sub    $0x28,%esp
  struct eth_pkt *eth_recv = (struct eth_pkt *)(recv_addr);
80109b31:	8b 45 08             	mov    0x8(%ebp),%eax
80109b34:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct ipv4_pkt *ipv4_recv = (struct ipv4_pkt *)(recv_addr+sizeof(struct eth_pkt));
80109b37:	8b 45 08             	mov    0x8(%ebp),%eax
80109b3a:	83 c0 0e             	add    $0xe,%eax
80109b3d:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct icmp_echo_pkt *icmp_recv = (struct icmp_echo_pkt *)((uint)ipv4_recv+(ipv4_recv->ver&0xF)*4);
80109b40:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109b43:	0f b6 00             	movzbl (%eax),%eax
80109b46:	0f b6 c0             	movzbl %al,%eax
80109b49:	83 e0 0f             	and    $0xf,%eax
80109b4c:	c1 e0 02             	shl    $0x2,%eax
80109b4f:	89 c2                	mov    %eax,%edx
80109b51:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109b54:	01 d0                	add    %edx,%eax
80109b56:	89 45 ec             	mov    %eax,-0x14(%ebp)
  struct eth_pkt *eth_send = (struct eth_pkt *)(send_addr);
80109b59:	8b 45 0c             	mov    0xc(%ebp),%eax
80109b5c:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct ipv4_pkt *ipv4_send = (struct ipv4_pkt *)(send_addr+sizeof(struct eth_pkt));
80109b5f:	8b 45 0c             	mov    0xc(%ebp),%eax
80109b62:	83 c0 0e             	add    $0xe,%eax
80109b65:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct icmp_echo_pkt *icmp_send = (struct icmp_echo_pkt *)((uint)ipv4_send+sizeof(struct ipv4_pkt));
80109b68:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109b6b:	83 c0 14             	add    $0x14,%eax
80109b6e:	89 45 e0             	mov    %eax,-0x20(%ebp)
  
  *send_size = sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct icmp_echo_pkt);
80109b71:	8b 45 10             	mov    0x10(%ebp),%eax
80109b74:	c7 00 62 00 00 00    	movl   $0x62,(%eax)
  memmove(eth_send->dst_mac,eth_recv->src_mac,6);
80109b7a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109b7d:	8d 50 06             	lea    0x6(%eax),%edx
80109b80:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109b83:	83 ec 04             	sub    $0x4,%esp
80109b86:	6a 06                	push   $0x6
80109b88:	52                   	push   %edx
80109b89:	50                   	push   %eax
80109b8a:	e8 68 b3 ff ff       	call   80104ef7 <memmove>
80109b8f:	83 c4 10             	add    $0x10,%esp
  memmove(eth_send->src_mac,mac_addr,6);
80109b92:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109b95:	83 c0 06             	add    $0x6,%eax
80109b98:	83 ec 04             	sub    $0x4,%esp
80109b9b:	6a 06                	push   $0x6
80109b9d:	68 c0 9d 11 80       	push   $0x80119dc0
80109ba2:	50                   	push   %eax
80109ba3:	e8 4f b3 ff ff       	call   80104ef7 <memmove>
80109ba8:	83 c4 10             	add    $0x10,%esp
  eth_send->type[0] = 0x08;
80109bab:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109bae:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  eth_send->type[1] = 0x00;
80109bb2:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109bb5:	c6 40 0d 00          	movb   $0x0,0xd(%eax)

  ipv4_send->ver = ((0x4)<<4)+((sizeof(struct ipv4_pkt)/4)&0xF);
80109bb9:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109bbc:	c6 00 45             	movb   $0x45,(%eax)
  ipv4_send->srv_type = 0;
80109bbf:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109bc2:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  ipv4_send->total_len = H2N_ushort(sizeof(struct ipv4_pkt) + sizeof(struct icmp_echo_pkt));
80109bc6:	83 ec 0c             	sub    $0xc,%esp
80109bc9:	6a 54                	push   $0x54
80109bcb:	e8 0e fd ff ff       	call   801098de <H2N_ushort>
80109bd0:	83 c4 10             	add    $0x10,%esp
80109bd3:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109bd6:	66 89 42 02          	mov    %ax,0x2(%edx)
  ipv4_send->id = send_id;
80109bda:	0f b7 15 a0 a0 11 80 	movzwl 0x8011a0a0,%edx
80109be1:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109be4:	66 89 50 04          	mov    %dx,0x4(%eax)
  send_id++;
80109be8:	0f b7 05 a0 a0 11 80 	movzwl 0x8011a0a0,%eax
80109bef:	83 c0 01             	add    $0x1,%eax
80109bf2:	66 a3 a0 a0 11 80    	mov    %ax,0x8011a0a0
  ipv4_send->fragment = H2N_ushort(0x4000);
80109bf8:	83 ec 0c             	sub    $0xc,%esp
80109bfb:	68 00 40 00 00       	push   $0x4000
80109c00:	e8 d9 fc ff ff       	call   801098de <H2N_ushort>
80109c05:	83 c4 10             	add    $0x10,%esp
80109c08:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109c0b:	66 89 42 06          	mov    %ax,0x6(%edx)
  ipv4_send->ttl = 255;
80109c0f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109c12:	c6 40 08 ff          	movb   $0xff,0x8(%eax)
  ipv4_send->protocol = 0x1;
80109c16:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109c19:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  memmove(ipv4_send->src_ip,my_ip,4);
80109c1d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109c20:	83 c0 0c             	add    $0xc,%eax
80109c23:	83 ec 04             	sub    $0x4,%esp
80109c26:	6a 04                	push   $0x4
80109c28:	68 e4 f4 10 80       	push   $0x8010f4e4
80109c2d:	50                   	push   %eax
80109c2e:	e8 c4 b2 ff ff       	call   80104ef7 <memmove>
80109c33:	83 c4 10             	add    $0x10,%esp
  memmove(ipv4_send->dst_ip,ipv4_recv->src_ip,4);
80109c36:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109c39:	8d 50 0c             	lea    0xc(%eax),%edx
80109c3c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109c3f:	83 c0 10             	add    $0x10,%eax
80109c42:	83 ec 04             	sub    $0x4,%esp
80109c45:	6a 04                	push   $0x4
80109c47:	52                   	push   %edx
80109c48:	50                   	push   %eax
80109c49:	e8 a9 b2 ff ff       	call   80104ef7 <memmove>
80109c4e:	83 c4 10             	add    $0x10,%esp
  ipv4_send->chk_sum = 0;
80109c51:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109c54:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
  ipv4_send->chk_sum = H2N_ushort(ipv4_chksum((uint)ipv4_send));
80109c5a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109c5d:	83 ec 0c             	sub    $0xc,%esp
80109c60:	50                   	push   %eax
80109c61:	e8 6d fd ff ff       	call   801099d3 <ipv4_chksum>
80109c66:	83 c4 10             	add    $0x10,%esp
80109c69:	0f b7 c0             	movzwl %ax,%eax
80109c6c:	83 ec 0c             	sub    $0xc,%esp
80109c6f:	50                   	push   %eax
80109c70:	e8 69 fc ff ff       	call   801098de <H2N_ushort>
80109c75:	83 c4 10             	add    $0x10,%esp
80109c78:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80109c7b:	66 89 42 0a          	mov    %ax,0xa(%edx)

  icmp_send->type = ICMP_TYPE_ECHO_REPLY;
80109c7f:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109c82:	c6 00 00             	movb   $0x0,(%eax)
  icmp_send->code = 0;
80109c85:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109c88:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  icmp_send->id = icmp_recv->id;
80109c8c:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109c8f:	0f b7 50 04          	movzwl 0x4(%eax),%edx
80109c93:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109c96:	66 89 50 04          	mov    %dx,0x4(%eax)
  icmp_send->seq_num = icmp_recv->seq_num;
80109c9a:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109c9d:	0f b7 50 06          	movzwl 0x6(%eax),%edx
80109ca1:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109ca4:	66 89 50 06          	mov    %dx,0x6(%eax)
  memmove(icmp_send->time_stamp,icmp_recv->time_stamp,8);
80109ca8:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109cab:	8d 50 08             	lea    0x8(%eax),%edx
80109cae:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109cb1:	83 c0 08             	add    $0x8,%eax
80109cb4:	83 ec 04             	sub    $0x4,%esp
80109cb7:	6a 08                	push   $0x8
80109cb9:	52                   	push   %edx
80109cba:	50                   	push   %eax
80109cbb:	e8 37 b2 ff ff       	call   80104ef7 <memmove>
80109cc0:	83 c4 10             	add    $0x10,%esp
  memmove(icmp_send->data,icmp_recv->data,48);
80109cc3:	8b 45 ec             	mov    -0x14(%ebp),%eax
80109cc6:	8d 50 10             	lea    0x10(%eax),%edx
80109cc9:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109ccc:	83 c0 10             	add    $0x10,%eax
80109ccf:	83 ec 04             	sub    $0x4,%esp
80109cd2:	6a 30                	push   $0x30
80109cd4:	52                   	push   %edx
80109cd5:	50                   	push   %eax
80109cd6:	e8 1c b2 ff ff       	call   80104ef7 <memmove>
80109cdb:	83 c4 10             	add    $0x10,%esp
  icmp_send->chk_sum = 0;
80109cde:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109ce1:	66 c7 40 02 00 00    	movw   $0x0,0x2(%eax)
  icmp_send->chk_sum = H2N_ushort(icmp_chksum((uint)icmp_send));
80109ce7:	8b 45 e0             	mov    -0x20(%ebp),%eax
80109cea:	83 ec 0c             	sub    $0xc,%esp
80109ced:	50                   	push   %eax
80109cee:	e8 1c 00 00 00       	call   80109d0f <icmp_chksum>
80109cf3:	83 c4 10             	add    $0x10,%esp
80109cf6:	0f b7 c0             	movzwl %ax,%eax
80109cf9:	83 ec 0c             	sub    $0xc,%esp
80109cfc:	50                   	push   %eax
80109cfd:	e8 dc fb ff ff       	call   801098de <H2N_ushort>
80109d02:	83 c4 10             	add    $0x10,%esp
80109d05:	8b 55 e0             	mov    -0x20(%ebp),%edx
80109d08:	66 89 42 02          	mov    %ax,0x2(%edx)
}
80109d0c:	90                   	nop
80109d0d:	c9                   	leave
80109d0e:	c3                   	ret

80109d0f <icmp_chksum>:

ushort icmp_chksum(uint icmp_addr){
80109d0f:	55                   	push   %ebp
80109d10:	89 e5                	mov    %esp,%ebp
80109d12:	83 ec 10             	sub    $0x10,%esp
  uchar* bin = (uchar *)icmp_addr;
80109d15:	8b 45 08             	mov    0x8(%ebp),%eax
80109d18:	89 45 f4             	mov    %eax,-0xc(%ebp)
  uint chk_sum = 0;
80109d1b:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  for(int i=0;i<32;i++){
80109d22:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80109d29:	eb 48                	jmp    80109d73 <icmp_chksum+0x64>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
80109d2b:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109d2e:	01 c0                	add    %eax,%eax
80109d30:	89 c2                	mov    %eax,%edx
80109d32:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d35:	01 d0                	add    %edx,%eax
80109d37:	0f b6 00             	movzbl (%eax),%eax
80109d3a:	0f b6 c0             	movzbl %al,%eax
80109d3d:	c1 e0 08             	shl    $0x8,%eax
80109d40:	89 c2                	mov    %eax,%edx
80109d42:	8b 45 f8             	mov    -0x8(%ebp),%eax
80109d45:	01 c0                	add    %eax,%eax
80109d47:	8d 48 01             	lea    0x1(%eax),%ecx
80109d4a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d4d:	01 c8                	add    %ecx,%eax
80109d4f:	0f b6 00             	movzbl (%eax),%eax
80109d52:	0f b6 c0             	movzbl %al,%eax
80109d55:	01 d0                	add    %edx,%eax
80109d57:	01 45 fc             	add    %eax,-0x4(%ebp)
    if(chk_sum > 0xFFFF){
80109d5a:	81 7d fc ff ff 00 00 	cmpl   $0xffff,-0x4(%ebp)
80109d61:	76 0c                	jbe    80109d6f <icmp_chksum+0x60>
      chk_sum = (chk_sum&0xFFFF)+1;
80109d63:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109d66:	0f b7 c0             	movzwl %ax,%eax
80109d69:	83 c0 01             	add    $0x1,%eax
80109d6c:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(int i=0;i<32;i++){
80109d6f:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80109d73:	83 7d f8 1f          	cmpl   $0x1f,-0x8(%ebp)
80109d77:	7e b2                	jle    80109d2b <icmp_chksum+0x1c>
    }
  }
  return ~(chk_sum);
80109d79:	8b 45 fc             	mov    -0x4(%ebp),%eax
80109d7c:	f7 d0                	not    %eax
}
80109d7e:	c9                   	leave
80109d7f:	c3                   	ret

80109d80 <tcp_proc>:
extern ushort send_id;
extern uchar mac_addr[6];
extern uchar my_ip[4];
int fin_flag = 0;

void tcp_proc(uint buffer_addr){
80109d80:	55                   	push   %ebp
80109d81:	89 e5                	mov    %esp,%ebp
80109d83:	83 ec 38             	sub    $0x38,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(buffer_addr + sizeof(struct eth_pkt));
80109d86:	8b 45 08             	mov    0x8(%ebp),%eax
80109d89:	83 c0 0e             	add    $0xe,%eax
80109d8c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct tcp_pkt *tcp_p = (struct tcp_pkt *)((uint)ipv4_p + (ipv4_p->ver&0xF)*4);
80109d8f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109d92:	0f b6 00             	movzbl (%eax),%eax
80109d95:	0f b6 c0             	movzbl %al,%eax
80109d98:	83 e0 0f             	and    $0xf,%eax
80109d9b:	c1 e0 02             	shl    $0x2,%eax
80109d9e:	89 c2                	mov    %eax,%edx
80109da0:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109da3:	01 d0                	add    %edx,%eax
80109da5:	89 45 f0             	mov    %eax,-0x10(%ebp)
  char *payload = (char *)((uint)tcp_p + 20);
80109da8:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109dab:	83 c0 14             	add    $0x14,%eax
80109dae:	89 45 ec             	mov    %eax,-0x14(%ebp)
  uint send_addr = (uint)kalloc();
80109db1:	e8 b6 8e ff ff       	call   80102c6c <kalloc>
80109db6:	89 45 e8             	mov    %eax,-0x18(%ebp)
  uint send_size = 0;
80109db9:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
  if(tcp_p->code_bits[1]&TCP_CODEBITS_SYN){
80109dc0:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109dc3:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109dc7:	0f b6 c0             	movzbl %al,%eax
80109dca:	83 e0 02             	and    $0x2,%eax
80109dcd:	85 c0                	test   %eax,%eax
80109dcf:	74 3d                	je     80109e0e <tcp_proc+0x8e>
    tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK | TCP_CODEBITS_SYN,0);
80109dd1:	83 ec 0c             	sub    $0xc,%esp
80109dd4:	6a 00                	push   $0x0
80109dd6:	6a 12                	push   $0x12
80109dd8:	8d 45 dc             	lea    -0x24(%ebp),%eax
80109ddb:	50                   	push   %eax
80109ddc:	ff 75 e8             	push   -0x18(%ebp)
80109ddf:	ff 75 08             	push   0x8(%ebp)
80109de2:	e8 a2 01 00 00       	call   80109f89 <tcp_pkt_create>
80109de7:	83 c4 20             	add    $0x20,%esp
    i8254_send(send_addr,send_size);
80109dea:	8b 45 dc             	mov    -0x24(%ebp),%eax
80109ded:	83 ec 08             	sub    $0x8,%esp
80109df0:	50                   	push   %eax
80109df1:	ff 75 e8             	push   -0x18(%ebp)
80109df4:	e8 79 f1 ff ff       	call   80108f72 <i8254_send>
80109df9:	83 c4 10             	add    $0x10,%esp
    seq_num++;
80109dfc:	a1 a4 a0 11 80       	mov    0x8011a0a4,%eax
80109e01:	83 c0 01             	add    $0x1,%eax
80109e04:	a3 a4 a0 11 80       	mov    %eax,0x8011a0a4
80109e09:	e9 69 01 00 00       	jmp    80109f77 <tcp_proc+0x1f7>
  }else if(tcp_p->code_bits[1] == (TCP_CODEBITS_PSH | TCP_CODEBITS_ACK)){
80109e0e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109e11:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109e15:	3c 18                	cmp    $0x18,%al
80109e17:	0f 85 10 01 00 00    	jne    80109f2d <tcp_proc+0x1ad>
    if(memcmp(payload,"GET",3)){
80109e1d:	83 ec 04             	sub    $0x4,%esp
80109e20:	6a 03                	push   $0x3
80109e22:	68 7e c3 10 80       	push   $0x8010c37e
80109e27:	ff 75 ec             	push   -0x14(%ebp)
80109e2a:	e8 70 b0 ff ff       	call   80104e9f <memcmp>
80109e2f:	83 c4 10             	add    $0x10,%esp
80109e32:	85 c0                	test   %eax,%eax
80109e34:	74 74                	je     80109eaa <tcp_proc+0x12a>
      cprintf("ACK PSH\n");
80109e36:	83 ec 0c             	sub    $0xc,%esp
80109e39:	68 82 c3 10 80       	push   $0x8010c382
80109e3e:	e8 b1 65 ff ff       	call   801003f4 <cprintf>
80109e43:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK,0);
80109e46:	83 ec 0c             	sub    $0xc,%esp
80109e49:	6a 00                	push   $0x0
80109e4b:	6a 10                	push   $0x10
80109e4d:	8d 45 dc             	lea    -0x24(%ebp),%eax
80109e50:	50                   	push   %eax
80109e51:	ff 75 e8             	push   -0x18(%ebp)
80109e54:	ff 75 08             	push   0x8(%ebp)
80109e57:	e8 2d 01 00 00       	call   80109f89 <tcp_pkt_create>
80109e5c:	83 c4 20             	add    $0x20,%esp
      i8254_send(send_addr,send_size);
80109e5f:	8b 45 dc             	mov    -0x24(%ebp),%eax
80109e62:	83 ec 08             	sub    $0x8,%esp
80109e65:	50                   	push   %eax
80109e66:	ff 75 e8             	push   -0x18(%ebp)
80109e69:	e8 04 f1 ff ff       	call   80108f72 <i8254_send>
80109e6e:	83 c4 10             	add    $0x10,%esp
      uint send_payload = (send_addr + sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt));
80109e71:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109e74:	83 c0 36             	add    $0x36,%eax
80109e77:	89 45 e0             	mov    %eax,-0x20(%ebp)
      uint payload_size;
      http_proc(0,0,send_payload,&payload_size);
80109e7a:	8d 45 d8             	lea    -0x28(%ebp),%eax
80109e7d:	50                   	push   %eax
80109e7e:	ff 75 e0             	push   -0x20(%ebp)
80109e81:	6a 00                	push   $0x0
80109e83:	6a 00                	push   $0x0
80109e85:	e8 5a 04 00 00       	call   8010a2e4 <http_proc>
80109e8a:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,(TCP_CODEBITS_ACK|TCP_CODEBITS_PSH),payload_size);
80109e8d:	8b 45 d8             	mov    -0x28(%ebp),%eax
80109e90:	83 ec 0c             	sub    $0xc,%esp
80109e93:	50                   	push   %eax
80109e94:	6a 18                	push   $0x18
80109e96:	8d 45 dc             	lea    -0x24(%ebp),%eax
80109e99:	50                   	push   %eax
80109e9a:	ff 75 e8             	push   -0x18(%ebp)
80109e9d:	ff 75 08             	push   0x8(%ebp)
80109ea0:	e8 e4 00 00 00       	call   80109f89 <tcp_pkt_create>
80109ea5:	83 c4 20             	add    $0x20,%esp
80109ea8:	eb 62                	jmp    80109f0c <tcp_proc+0x18c>
    }else{
     tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_ACK,0);
80109eaa:	83 ec 0c             	sub    $0xc,%esp
80109ead:	6a 00                	push   $0x0
80109eaf:	6a 10                	push   $0x10
80109eb1:	8d 45 dc             	lea    -0x24(%ebp),%eax
80109eb4:	50                   	push   %eax
80109eb5:	ff 75 e8             	push   -0x18(%ebp)
80109eb8:	ff 75 08             	push   0x8(%ebp)
80109ebb:	e8 c9 00 00 00       	call   80109f89 <tcp_pkt_create>
80109ec0:	83 c4 20             	add    $0x20,%esp
     i8254_send(send_addr,send_size);
80109ec3:	8b 45 dc             	mov    -0x24(%ebp),%eax
80109ec6:	83 ec 08             	sub    $0x8,%esp
80109ec9:	50                   	push   %eax
80109eca:	ff 75 e8             	push   -0x18(%ebp)
80109ecd:	e8 a0 f0 ff ff       	call   80108f72 <i8254_send>
80109ed2:	83 c4 10             	add    $0x10,%esp
      uint send_payload = (send_addr + sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt));
80109ed5:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109ed8:	83 c0 36             	add    $0x36,%eax
80109edb:	89 45 e4             	mov    %eax,-0x1c(%ebp)
      uint payload_size;
      http_proc(0,0,send_payload,&payload_size);
80109ede:	8d 45 d4             	lea    -0x2c(%ebp),%eax
80109ee1:	50                   	push   %eax
80109ee2:	ff 75 e4             	push   -0x1c(%ebp)
80109ee5:	6a 00                	push   $0x0
80109ee7:	6a 00                	push   $0x0
80109ee9:	e8 f6 03 00 00       	call   8010a2e4 <http_proc>
80109eee:	83 c4 10             	add    $0x10,%esp
      tcp_pkt_create(buffer_addr,send_addr,&send_size,(TCP_CODEBITS_ACK|TCP_CODEBITS_PSH),payload_size);
80109ef1:	8b 45 d4             	mov    -0x2c(%ebp),%eax
80109ef4:	83 ec 0c             	sub    $0xc,%esp
80109ef7:	50                   	push   %eax
80109ef8:	6a 18                	push   $0x18
80109efa:	8d 45 dc             	lea    -0x24(%ebp),%eax
80109efd:	50                   	push   %eax
80109efe:	ff 75 e8             	push   -0x18(%ebp)
80109f01:	ff 75 08             	push   0x8(%ebp)
80109f04:	e8 80 00 00 00       	call   80109f89 <tcp_pkt_create>
80109f09:	83 c4 20             	add    $0x20,%esp
    }
    i8254_send(send_addr,send_size);
80109f0c:	8b 45 dc             	mov    -0x24(%ebp),%eax
80109f0f:	83 ec 08             	sub    $0x8,%esp
80109f12:	50                   	push   %eax
80109f13:	ff 75 e8             	push   -0x18(%ebp)
80109f16:	e8 57 f0 ff ff       	call   80108f72 <i8254_send>
80109f1b:	83 c4 10             	add    $0x10,%esp
    seq_num++;
80109f1e:	a1 a4 a0 11 80       	mov    0x8011a0a4,%eax
80109f23:	83 c0 01             	add    $0x1,%eax
80109f26:	a3 a4 a0 11 80       	mov    %eax,0x8011a0a4
80109f2b:	eb 4a                	jmp    80109f77 <tcp_proc+0x1f7>
  }else if(tcp_p->code_bits[1] == TCP_CODEBITS_ACK){
80109f2d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109f30:	0f b6 40 0d          	movzbl 0xd(%eax),%eax
80109f34:	3c 10                	cmp    $0x10,%al
80109f36:	75 3f                	jne    80109f77 <tcp_proc+0x1f7>
    if(fin_flag == 1){
80109f38:	a1 a8 a0 11 80       	mov    0x8011a0a8,%eax
80109f3d:	83 f8 01             	cmp    $0x1,%eax
80109f40:	75 35                	jne    80109f77 <tcp_proc+0x1f7>
      tcp_pkt_create(buffer_addr,send_addr,&send_size,TCP_CODEBITS_FIN,0);
80109f42:	83 ec 0c             	sub    $0xc,%esp
80109f45:	6a 00                	push   $0x0
80109f47:	6a 01                	push   $0x1
80109f49:	8d 45 dc             	lea    -0x24(%ebp),%eax
80109f4c:	50                   	push   %eax
80109f4d:	ff 75 e8             	push   -0x18(%ebp)
80109f50:	ff 75 08             	push   0x8(%ebp)
80109f53:	e8 31 00 00 00       	call   80109f89 <tcp_pkt_create>
80109f58:	83 c4 20             	add    $0x20,%esp
      i8254_send(send_addr,send_size);
80109f5b:	8b 45 dc             	mov    -0x24(%ebp),%eax
80109f5e:	83 ec 08             	sub    $0x8,%esp
80109f61:	50                   	push   %eax
80109f62:	ff 75 e8             	push   -0x18(%ebp)
80109f65:	e8 08 f0 ff ff       	call   80108f72 <i8254_send>
80109f6a:	83 c4 10             	add    $0x10,%esp
      fin_flag = 0;
80109f6d:	c7 05 a8 a0 11 80 00 	movl   $0x0,0x8011a0a8
80109f74:	00 00 00 
    }
  }
  kfree((char *)send_addr);
80109f77:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109f7a:	83 ec 0c             	sub    $0xc,%esp
80109f7d:	50                   	push   %eax
80109f7e:	e8 4f 8c ff ff       	call   80102bd2 <kfree>
80109f83:	83 c4 10             	add    $0x10,%esp
}
80109f86:	90                   	nop
80109f87:	c9                   	leave
80109f88:	c3                   	ret

80109f89 <tcp_pkt_create>:

void tcp_pkt_create(uint recv_addr,uint send_addr,uint *send_size,uint pkt_type,uint payload_size){
80109f89:	55                   	push   %ebp
80109f8a:	89 e5                	mov    %esp,%ebp
80109f8c:	83 ec 28             	sub    $0x28,%esp
  struct eth_pkt *eth_recv = (struct eth_pkt *)(recv_addr);
80109f8f:	8b 45 08             	mov    0x8(%ebp),%eax
80109f92:	89 45 f4             	mov    %eax,-0xc(%ebp)
  struct ipv4_pkt *ipv4_recv = (struct ipv4_pkt *)(recv_addr+sizeof(struct eth_pkt));
80109f95:	8b 45 08             	mov    0x8(%ebp),%eax
80109f98:	83 c0 0e             	add    $0xe,%eax
80109f9b:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct tcp_pkt *tcp_recv = (struct tcp_pkt *)((uint)ipv4_recv + (ipv4_recv->ver&0xF)*4);
80109f9e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109fa1:	0f b6 00             	movzbl (%eax),%eax
80109fa4:	0f b6 c0             	movzbl %al,%eax
80109fa7:	83 e0 0f             	and    $0xf,%eax
80109faa:	c1 e0 02             	shl    $0x2,%eax
80109fad:	89 c2                	mov    %eax,%edx
80109faf:	8b 45 f0             	mov    -0x10(%ebp),%eax
80109fb2:	01 d0                	add    %edx,%eax
80109fb4:	89 45 ec             	mov    %eax,-0x14(%ebp)

  struct eth_pkt *eth_send = (struct eth_pkt *)(send_addr);
80109fb7:	8b 45 0c             	mov    0xc(%ebp),%eax
80109fba:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct ipv4_pkt *ipv4_send = (struct ipv4_pkt *)(send_addr + sizeof(struct eth_pkt));
80109fbd:	8b 45 0c             	mov    0xc(%ebp),%eax
80109fc0:	83 c0 0e             	add    $0xe,%eax
80109fc3:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct tcp_pkt *tcp_send = (struct tcp_pkt *)((uint)ipv4_send + sizeof(struct ipv4_pkt));
80109fc6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80109fc9:	83 c0 14             	add    $0x14,%eax
80109fcc:	89 45 e0             	mov    %eax,-0x20(%ebp)

  *send_size = sizeof(struct eth_pkt) + sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt) + payload_size;
80109fcf:	8b 45 18             	mov    0x18(%ebp),%eax
80109fd2:	8d 50 36             	lea    0x36(%eax),%edx
80109fd5:	8b 45 10             	mov    0x10(%ebp),%eax
80109fd8:	89 10                	mov    %edx,(%eax)

  memmove(eth_send->dst_mac,eth_recv->src_mac,6);
80109fda:	8b 45 f4             	mov    -0xc(%ebp),%eax
80109fdd:	8d 50 06             	lea    0x6(%eax),%edx
80109fe0:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109fe3:	83 ec 04             	sub    $0x4,%esp
80109fe6:	6a 06                	push   $0x6
80109fe8:	52                   	push   %edx
80109fe9:	50                   	push   %eax
80109fea:	e8 08 af ff ff       	call   80104ef7 <memmove>
80109fef:	83 c4 10             	add    $0x10,%esp
  memmove(eth_send->src_mac,mac_addr,6);
80109ff2:	8b 45 e8             	mov    -0x18(%ebp),%eax
80109ff5:	83 c0 06             	add    $0x6,%eax
80109ff8:	83 ec 04             	sub    $0x4,%esp
80109ffb:	6a 06                	push   $0x6
80109ffd:	68 c0 9d 11 80       	push   $0x80119dc0
8010a002:	50                   	push   %eax
8010a003:	e8 ef ae ff ff       	call   80104ef7 <memmove>
8010a008:	83 c4 10             	add    $0x10,%esp
  eth_send->type[0] = 0x08;
8010a00b:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a00e:	c6 40 0c 08          	movb   $0x8,0xc(%eax)
  eth_send->type[1] = 0x00;
8010a012:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a015:	c6 40 0d 00          	movb   $0x0,0xd(%eax)

  ipv4_send->ver = ((0x4)<<4)+((sizeof(struct ipv4_pkt)/4)&0xF);
8010a019:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a01c:	c6 00 45             	movb   $0x45,(%eax)
  ipv4_send->srv_type = 0;
8010a01f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a022:	c6 40 01 00          	movb   $0x0,0x1(%eax)
  ipv4_send->total_len = H2N_ushort(sizeof(struct ipv4_pkt) + sizeof(struct tcp_pkt) + payload_size);
8010a026:	8b 45 18             	mov    0x18(%ebp),%eax
8010a029:	83 c0 28             	add    $0x28,%eax
8010a02c:	0f b7 c0             	movzwl %ax,%eax
8010a02f:	83 ec 0c             	sub    $0xc,%esp
8010a032:	50                   	push   %eax
8010a033:	e8 a6 f8 ff ff       	call   801098de <H2N_ushort>
8010a038:	83 c4 10             	add    $0x10,%esp
8010a03b:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a03e:	66 89 42 02          	mov    %ax,0x2(%edx)
  ipv4_send->id = send_id;
8010a042:	0f b7 15 a0 a0 11 80 	movzwl 0x8011a0a0,%edx
8010a049:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a04c:	66 89 50 04          	mov    %dx,0x4(%eax)
  send_id++;
8010a050:	0f b7 05 a0 a0 11 80 	movzwl 0x8011a0a0,%eax
8010a057:	83 c0 01             	add    $0x1,%eax
8010a05a:	66 a3 a0 a0 11 80    	mov    %ax,0x8011a0a0
  ipv4_send->fragment = H2N_ushort(0x0000);
8010a060:	83 ec 0c             	sub    $0xc,%esp
8010a063:	6a 00                	push   $0x0
8010a065:	e8 74 f8 ff ff       	call   801098de <H2N_ushort>
8010a06a:	83 c4 10             	add    $0x10,%esp
8010a06d:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a070:	66 89 42 06          	mov    %ax,0x6(%edx)
  ipv4_send->ttl = 255;
8010a074:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a077:	c6 40 08 ff          	movb   $0xff,0x8(%eax)
  ipv4_send->protocol = IPV4_TYPE_TCP;
8010a07b:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a07e:	c6 40 09 06          	movb   $0x6,0x9(%eax)
  memmove(ipv4_send->src_ip,my_ip,4);
8010a082:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a085:	83 c0 0c             	add    $0xc,%eax
8010a088:	83 ec 04             	sub    $0x4,%esp
8010a08b:	6a 04                	push   $0x4
8010a08d:	68 e4 f4 10 80       	push   $0x8010f4e4
8010a092:	50                   	push   %eax
8010a093:	e8 5f ae ff ff       	call   80104ef7 <memmove>
8010a098:	83 c4 10             	add    $0x10,%esp
  memmove(ipv4_send->dst_ip,ipv4_recv->src_ip,4);
8010a09b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a09e:	8d 50 0c             	lea    0xc(%eax),%edx
8010a0a1:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a0a4:	83 c0 10             	add    $0x10,%eax
8010a0a7:	83 ec 04             	sub    $0x4,%esp
8010a0aa:	6a 04                	push   $0x4
8010a0ac:	52                   	push   %edx
8010a0ad:	50                   	push   %eax
8010a0ae:	e8 44 ae ff ff       	call   80104ef7 <memmove>
8010a0b3:	83 c4 10             	add    $0x10,%esp
  ipv4_send->chk_sum = 0;
8010a0b6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a0b9:	66 c7 40 0a 00 00    	movw   $0x0,0xa(%eax)
  ipv4_send->chk_sum = H2N_ushort(ipv4_chksum((uint)ipv4_send));
8010a0bf:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a0c2:	83 ec 0c             	sub    $0xc,%esp
8010a0c5:	50                   	push   %eax
8010a0c6:	e8 08 f9 ff ff       	call   801099d3 <ipv4_chksum>
8010a0cb:	83 c4 10             	add    $0x10,%esp
8010a0ce:	0f b7 c0             	movzwl %ax,%eax
8010a0d1:	83 ec 0c             	sub    $0xc,%esp
8010a0d4:	50                   	push   %eax
8010a0d5:	e8 04 f8 ff ff       	call   801098de <H2N_ushort>
8010a0da:	83 c4 10             	add    $0x10,%esp
8010a0dd:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010a0e0:	66 89 42 0a          	mov    %ax,0xa(%edx)
  

  tcp_send->src_port = tcp_recv->dst_port;
8010a0e4:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a0e7:	0f b7 50 02          	movzwl 0x2(%eax),%edx
8010a0eb:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a0ee:	66 89 10             	mov    %dx,(%eax)
  tcp_send->dst_port = tcp_recv->src_port;
8010a0f1:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a0f4:	0f b7 10             	movzwl (%eax),%edx
8010a0f7:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a0fa:	66 89 50 02          	mov    %dx,0x2(%eax)
  tcp_send->seq_num = H2N_uint(seq_num);
8010a0fe:	a1 a4 a0 11 80       	mov    0x8011a0a4,%eax
8010a103:	83 ec 0c             	sub    $0xc,%esp
8010a106:	50                   	push   %eax
8010a107:	e8 e9 f7 ff ff       	call   801098f5 <H2N_uint>
8010a10c:	83 c4 10             	add    $0x10,%esp
8010a10f:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a112:	89 42 04             	mov    %eax,0x4(%edx)
  tcp_send->ack_num = tcp_recv->seq_num + (1<<(8*3));
8010a115:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a118:	8b 40 04             	mov    0x4(%eax),%eax
8010a11b:	8d 90 00 00 00 01    	lea    0x1000000(%eax),%edx
8010a121:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a124:	89 50 08             	mov    %edx,0x8(%eax)

  tcp_send->code_bits[0] = 0;
8010a127:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a12a:	c6 40 0c 00          	movb   $0x0,0xc(%eax)
  tcp_send->code_bits[1] = 0;
8010a12e:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a131:	c6 40 0d 00          	movb   $0x0,0xd(%eax)
  tcp_send->code_bits[0] = 5<<4;
8010a135:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a138:	c6 40 0c 50          	movb   $0x50,0xc(%eax)
  tcp_send->code_bits[1] = pkt_type;
8010a13c:	8b 45 14             	mov    0x14(%ebp),%eax
8010a13f:	89 c2                	mov    %eax,%edx
8010a141:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a144:	88 50 0d             	mov    %dl,0xd(%eax)

  tcp_send->window = H2N_ushort(14480);
8010a147:	83 ec 0c             	sub    $0xc,%esp
8010a14a:	68 90 38 00 00       	push   $0x3890
8010a14f:	e8 8a f7 ff ff       	call   801098de <H2N_ushort>
8010a154:	83 c4 10             	add    $0x10,%esp
8010a157:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a15a:	66 89 42 0e          	mov    %ax,0xe(%edx)
  tcp_send->urgent_ptr = 0;
8010a15e:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a161:	66 c7 40 12 00 00    	movw   $0x0,0x12(%eax)
  tcp_send->chk_sum = 0;
8010a167:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a16a:	66 c7 40 10 00 00    	movw   $0x0,0x10(%eax)

  tcp_send->chk_sum = H2N_ushort(tcp_chksum((uint)(ipv4_send))+8);
8010a170:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a173:	83 ec 0c             	sub    $0xc,%esp
8010a176:	50                   	push   %eax
8010a177:	e8 1f 00 00 00       	call   8010a19b <tcp_chksum>
8010a17c:	83 c4 10             	add    $0x10,%esp
8010a17f:	83 c0 08             	add    $0x8,%eax
8010a182:	0f b7 c0             	movzwl %ax,%eax
8010a185:	83 ec 0c             	sub    $0xc,%esp
8010a188:	50                   	push   %eax
8010a189:	e8 50 f7 ff ff       	call   801098de <H2N_ushort>
8010a18e:	83 c4 10             	add    $0x10,%esp
8010a191:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010a194:	66 89 42 10          	mov    %ax,0x10(%edx)


}
8010a198:	90                   	nop
8010a199:	c9                   	leave
8010a19a:	c3                   	ret

8010a19b <tcp_chksum>:

ushort tcp_chksum(uint tcp_addr){
8010a19b:	55                   	push   %ebp
8010a19c:	89 e5                	mov    %esp,%ebp
8010a19e:	83 ec 38             	sub    $0x38,%esp
  struct ipv4_pkt *ipv4_p = (struct ipv4_pkt *)(tcp_addr);
8010a1a1:	8b 45 08             	mov    0x8(%ebp),%eax
8010a1a4:	89 45 e8             	mov    %eax,-0x18(%ebp)
  struct tcp_pkt *tcp_p = (struct tcp_pkt *)((uint)ipv4_p + sizeof(struct ipv4_pkt));
8010a1a7:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a1aa:	83 c0 14             	add    $0x14,%eax
8010a1ad:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  struct tcp_dummy tcp_dummy;
  
  memmove(tcp_dummy.src_ip,my_ip,4);
8010a1b0:	83 ec 04             	sub    $0x4,%esp
8010a1b3:	6a 04                	push   $0x4
8010a1b5:	68 e4 f4 10 80       	push   $0x8010f4e4
8010a1ba:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a1bd:	50                   	push   %eax
8010a1be:	e8 34 ad ff ff       	call   80104ef7 <memmove>
8010a1c3:	83 c4 10             	add    $0x10,%esp
  memmove(tcp_dummy.dst_ip,ipv4_p->src_ip,4);
8010a1c6:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a1c9:	83 c0 0c             	add    $0xc,%eax
8010a1cc:	83 ec 04             	sub    $0x4,%esp
8010a1cf:	6a 04                	push   $0x4
8010a1d1:	50                   	push   %eax
8010a1d2:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a1d5:	83 c0 04             	add    $0x4,%eax
8010a1d8:	50                   	push   %eax
8010a1d9:	e8 19 ad ff ff       	call   80104ef7 <memmove>
8010a1de:	83 c4 10             	add    $0x10,%esp
  tcp_dummy.padding = 0;
8010a1e1:	c6 45 dc 00          	movb   $0x0,-0x24(%ebp)
  tcp_dummy.protocol = IPV4_TYPE_TCP;
8010a1e5:	c6 45 dd 06          	movb   $0x6,-0x23(%ebp)
  tcp_dummy.tcp_len = H2N_ushort(N2H_ushort(ipv4_p->total_len) - sizeof(struct ipv4_pkt));
8010a1e9:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010a1ec:	0f b7 40 02          	movzwl 0x2(%eax),%eax
8010a1f0:	0f b7 c0             	movzwl %ax,%eax
8010a1f3:	83 ec 0c             	sub    $0xc,%esp
8010a1f6:	50                   	push   %eax
8010a1f7:	e8 cb f6 ff ff       	call   801098c7 <N2H_ushort>
8010a1fc:	83 c4 10             	add    $0x10,%esp
8010a1ff:	83 e8 14             	sub    $0x14,%eax
8010a202:	0f b7 c0             	movzwl %ax,%eax
8010a205:	83 ec 0c             	sub    $0xc,%esp
8010a208:	50                   	push   %eax
8010a209:	e8 d0 f6 ff ff       	call   801098de <H2N_ushort>
8010a20e:	83 c4 10             	add    $0x10,%esp
8010a211:	66 89 45 de          	mov    %ax,-0x22(%ebp)
  uint chk_sum = 0;
8010a215:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  uchar *bin = (uchar *)(&tcp_dummy);
8010a21c:	8d 45 d4             	lea    -0x2c(%ebp),%eax
8010a21f:	89 45 e0             	mov    %eax,-0x20(%ebp)
  for(int i=0;i<6;i++){
8010a222:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
8010a229:	eb 33                	jmp    8010a25e <tcp_chksum+0xc3>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a22b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a22e:	01 c0                	add    %eax,%eax
8010a230:	89 c2                	mov    %eax,%edx
8010a232:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a235:	01 d0                	add    %edx,%eax
8010a237:	0f b6 00             	movzbl (%eax),%eax
8010a23a:	0f b6 c0             	movzbl %al,%eax
8010a23d:	c1 e0 08             	shl    $0x8,%eax
8010a240:	89 c2                	mov    %eax,%edx
8010a242:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a245:	01 c0                	add    %eax,%eax
8010a247:	8d 48 01             	lea    0x1(%eax),%ecx
8010a24a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a24d:	01 c8                	add    %ecx,%eax
8010a24f:	0f b6 00             	movzbl (%eax),%eax
8010a252:	0f b6 c0             	movzbl %al,%eax
8010a255:	01 d0                	add    %edx,%eax
8010a257:	01 45 f4             	add    %eax,-0xc(%ebp)
  for(int i=0;i<6;i++){
8010a25a:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
8010a25e:	83 7d f0 05          	cmpl   $0x5,-0x10(%ebp)
8010a262:	7e c7                	jle    8010a22b <tcp_chksum+0x90>
  }

  bin = (uchar *)(tcp_p);
8010a264:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010a267:	89 45 e0             	mov    %eax,-0x20(%ebp)
  for(int i=0;i<(N2H_ushort(tcp_dummy.tcp_len)/2);i++){
8010a26a:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
8010a271:	eb 33                	jmp    8010a2a6 <tcp_chksum+0x10b>
    chk_sum += (bin[i*2]<<8)+bin[i*2+1];
8010a273:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a276:	01 c0                	add    %eax,%eax
8010a278:	89 c2                	mov    %eax,%edx
8010a27a:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a27d:	01 d0                	add    %edx,%eax
8010a27f:	0f b6 00             	movzbl (%eax),%eax
8010a282:	0f b6 c0             	movzbl %al,%eax
8010a285:	c1 e0 08             	shl    $0x8,%eax
8010a288:	89 c2                	mov    %eax,%edx
8010a28a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010a28d:	01 c0                	add    %eax,%eax
8010a28f:	8d 48 01             	lea    0x1(%eax),%ecx
8010a292:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010a295:	01 c8                	add    %ecx,%eax
8010a297:	0f b6 00             	movzbl (%eax),%eax
8010a29a:	0f b6 c0             	movzbl %al,%eax
8010a29d:	01 d0                	add    %edx,%eax
8010a29f:	01 45 f4             	add    %eax,-0xc(%ebp)
  for(int i=0;i<(N2H_ushort(tcp_dummy.tcp_len)/2);i++){
8010a2a2:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
8010a2a6:	0f b7 45 de          	movzwl -0x22(%ebp),%eax
8010a2aa:	0f b7 c0             	movzwl %ax,%eax
8010a2ad:	83 ec 0c             	sub    $0xc,%esp
8010a2b0:	50                   	push   %eax
8010a2b1:	e8 11 f6 ff ff       	call   801098c7 <N2H_ushort>
8010a2b6:	83 c4 10             	add    $0x10,%esp
8010a2b9:	66 d1 e8             	shr    $1,%ax
8010a2bc:	0f b7 c0             	movzwl %ax,%eax
8010a2bf:	39 45 ec             	cmp    %eax,-0x14(%ebp)
8010a2c2:	7c af                	jl     8010a273 <tcp_chksum+0xd8>
  }
  chk_sum += (chk_sum>>8*2);
8010a2c4:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a2c7:	c1 e8 10             	shr    $0x10,%eax
8010a2ca:	01 45 f4             	add    %eax,-0xc(%ebp)
  return ~(chk_sum);
8010a2cd:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a2d0:	f7 d0                	not    %eax
}
8010a2d2:	c9                   	leave
8010a2d3:	c3                   	ret

8010a2d4 <tcp_fin>:

void tcp_fin(){
8010a2d4:	55                   	push   %ebp
8010a2d5:	89 e5                	mov    %esp,%ebp
  fin_flag =1;
8010a2d7:	c7 05 a8 a0 11 80 01 	movl   $0x1,0x8011a0a8
8010a2de:	00 00 00 
}
8010a2e1:	90                   	nop
8010a2e2:	5d                   	pop    %ebp
8010a2e3:	c3                   	ret

8010a2e4 <http_proc>:
#include "defs.h"
#include "types.h"
#include "tcp.h"


void http_proc(uint recv, uint recv_size, uint send, uint *send_size){
8010a2e4:	55                   	push   %ebp
8010a2e5:	89 e5                	mov    %esp,%ebp
8010a2e7:	83 ec 18             	sub    $0x18,%esp
  int len;
  len = http_strcpy((char *)send,"HTTP/1.0 200 OK \r\n",0);
8010a2ea:	8b 45 10             	mov    0x10(%ebp),%eax
8010a2ed:	83 ec 04             	sub    $0x4,%esp
8010a2f0:	6a 00                	push   $0x0
8010a2f2:	68 8b c3 10 80       	push   $0x8010c38b
8010a2f7:	50                   	push   %eax
8010a2f8:	e8 65 00 00 00       	call   8010a362 <http_strcpy>
8010a2fd:	83 c4 10             	add    $0x10,%esp
8010a300:	89 45 f4             	mov    %eax,-0xc(%ebp)
  len += http_strcpy((char *)send,"Content-Type: text/html \r\n",len);
8010a303:	8b 45 10             	mov    0x10(%ebp),%eax
8010a306:	83 ec 04             	sub    $0x4,%esp
8010a309:	ff 75 f4             	push   -0xc(%ebp)
8010a30c:	68 9e c3 10 80       	push   $0x8010c39e
8010a311:	50                   	push   %eax
8010a312:	e8 4b 00 00 00       	call   8010a362 <http_strcpy>
8010a317:	83 c4 10             	add    $0x10,%esp
8010a31a:	01 45 f4             	add    %eax,-0xc(%ebp)
  len += http_strcpy((char *)send,"\r\nHello World!\r\n",len);
8010a31d:	8b 45 10             	mov    0x10(%ebp),%eax
8010a320:	83 ec 04             	sub    $0x4,%esp
8010a323:	ff 75 f4             	push   -0xc(%ebp)
8010a326:	68 b9 c3 10 80       	push   $0x8010c3b9
8010a32b:	50                   	push   %eax
8010a32c:	e8 31 00 00 00       	call   8010a362 <http_strcpy>
8010a331:	83 c4 10             	add    $0x10,%esp
8010a334:	01 45 f4             	add    %eax,-0xc(%ebp)
  if(len%2 != 0){
8010a337:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010a33a:	83 e0 01             	and    $0x1,%eax
8010a33d:	85 c0                	test   %eax,%eax
8010a33f:	74 11                	je     8010a352 <http_proc+0x6e>
    char *payload = (char *)send;
8010a341:	8b 45 10             	mov    0x10(%ebp),%eax
8010a344:	89 45 f0             	mov    %eax,-0x10(%ebp)
    payload[len] = 0;
8010a347:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010a34a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010a34d:	01 d0                	add    %edx,%eax
8010a34f:	c6 00 00             	movb   $0x0,(%eax)
  }
  *send_size = len;
8010a352:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010a355:	8b 45 14             	mov    0x14(%ebp),%eax
8010a358:	89 10                	mov    %edx,(%eax)
  tcp_fin();
8010a35a:	e8 75 ff ff ff       	call   8010a2d4 <tcp_fin>
}
8010a35f:	90                   	nop
8010a360:	c9                   	leave
8010a361:	c3                   	ret

8010a362 <http_strcpy>:

int http_strcpy(char *dst,const char *src,int start_index){
8010a362:	55                   	push   %ebp
8010a363:	89 e5                	mov    %esp,%ebp
8010a365:	83 ec 10             	sub    $0x10,%esp
  int i = 0;
8010a368:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while(src[i]){
8010a36f:	eb 20                	jmp    8010a391 <http_strcpy+0x2f>
    dst[start_index+i] = src[i];
8010a371:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a374:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a377:	01 d0                	add    %edx,%eax
8010a379:	8b 4d 10             	mov    0x10(%ebp),%ecx
8010a37c:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a37f:	01 ca                	add    %ecx,%edx
8010a381:	89 d1                	mov    %edx,%ecx
8010a383:	8b 55 08             	mov    0x8(%ebp),%edx
8010a386:	01 ca                	add    %ecx,%edx
8010a388:	0f b6 00             	movzbl (%eax),%eax
8010a38b:	88 02                	mov    %al,(%edx)
    i++;
8010a38d:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  while(src[i]){
8010a391:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010a394:	8b 45 0c             	mov    0xc(%ebp),%eax
8010a397:	01 d0                	add    %edx,%eax
8010a399:	0f b6 00             	movzbl (%eax),%eax
8010a39c:	84 c0                	test   %al,%al
8010a39e:	75 d1                	jne    8010a371 <http_strcpy+0xf>
  }
  return i;
8010a3a0:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010a3a3:	c9                   	leave
8010a3a4:	c3                   	ret
