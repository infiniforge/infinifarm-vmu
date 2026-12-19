; InfiniFarm Micro / LC8670 / Waterbear 0.26
; Bank 1: r0 ant cursor, r1 collision probe, r2 XRAM pointer.
acc=$100
psw=$101
trl=$104
trh=$105
sp=$106
ie=$108
p3int=$14e
ocr=$10e
timer=$110
t1cnt=$118
t1lc=$11a
t1lr=$11b
p1=$114
p1ddr=$145
p1fcr=$146
prescale=$111
reload=$113
mcr=$120
stad=$122
xbnk=$125
vccr=$127
pad=$14c
ptr=0
probe=1
lcd=2
xx=4
yy=5
mask=6
hx=7
hy=8
dir=9
age=10
limit=11
seed=12
seedhi=13
sel=14
ttl=15
keys=16
old=17
tick=18
slow=19
cx=20
cy=21
leftedge=22
autosave=23
row=24
col=25
moved=26
side=27
radius=28
sx=29
sy=30
nx=31
ny=32
heading=33
i=34
j=35
tmp=36
mode=37
frames=38
buried=39
attempt=40
recycled=41
sxcompare=42
width=43
remaining=44
edge=45
muted=46
bhold=47
bmuted=48
sfxlen=49
sfxkind=50
sfxstep=51
sfxpending=52
sfxrng=53
sfxevent=54
screen=55
slot=56
slotcopy=57
seq=58
copy=59
page=60
pageidx=61
checksum=62
byteval=63
valid0=39
valid1=40
seq0=41
seq1=42
ants=$40
endants=$7f
.org 0
 jmpf boot
; BIOS flash page wrappers. The ROM returns to the next flash address.
.org $4b
p3_interrupt:
 clr1 p3int,1
 reti
.org $100
flashwrite:
 not1 $10d,0
 jmpf $0100
 ret
.org $110
flashverify:
 not1 $10d,0
 jmpf $0110
 ret
.org $120
flashread:
 not1 $10d,0
 jmpf $0120
 ret
.org $1f0
exitgame:
 not1 $10d,0
 jmpf exitgame
.org $200
.text 16 "InfiniFarm Micro"
.text 32 "Burrow / miniature ant colony"
.string 16 "InfiniFarm"
.word 1,0,0,0
.org $240
.word $ffff,$f121,$f482,$fb93
.org $260
.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$11,$00,$00,$00,$00,$00,$11,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$11,$00,$00,$00,$00,$00,$11,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$00,$00,$00,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$00,$00,$00,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$11,$11,$11,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$11,$11,$11,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$11,$00,$11,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$11,$00,$11,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$11,$00,$00,$00,$11,$11,$11,$00,$00,$00,$11,$00,$00,$00
.byte $00,$00,$11,$00,$00,$00,$11,$11,$11,$00,$00,$00,$11,$00,$00,$00
.byte $00,$00,$00,$11,$11,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00,$00
.byte $00,$00,$00,$11,$11,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$11,$11,$11,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$11,$11,$11,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$11,$11,$11,$11,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00
.byte $00,$00,$11,$11,$11,$11,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$11,$11,$11,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$11,$11,$11,$11,$11,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00,$00,$00
.byte $00,$00,$00,$11,$11,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00,$00
.byte $00,$00,$00,$11,$11,$11,$11,$11,$11,$11,$11,$11,$00,$00,$00,$00
.byte $00,$00,$11,$00,$11,$11,$11,$11,$11,$11,$11,$00,$11,$00,$00,$00
.byte $00,$00,$11,$00,$11,$11,$11,$11,$11,$11,$11,$00,$11,$00,$00,$00
.byte $00,$00,$11,$00,$00,$11,$11,$11,$11,$11,$00,$00,$11,$00,$00,$00
.byte $00,$00,$11,$00,$00,$11,$11,$11,$11,$11,$00,$00,$11,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$11,$11,$11,$00,$00,$00,$00,$00,$00,$00
.byte $00,$00,$00,$00,$00,$00,$11,$11,$11,$00,$00,$00,$00,$00,$00,$00
.org $400
boot:
 mov #0,ie
 mov #0,$14e
 mov #0,$17f
 mov #2,psw
 mov #$7f,sp
 mov #$ef,ocr
 mov #0,stad
 mov #8,mcr
 mov #$80,vccr
 mov #0,$14d
 ; Timer 1 mode 1 drives the piezo buzzer on P17.
 mov #$80,p1fcr
 mov #$80,p1ddr
 mov #0,p1
 mov #$10,t1cnt
 mov #0,muted
 mov #0,bhold
 mov #0,bmuted
 mov #0,sfxlen
 mov #0,sfxkind
 mov #0,sfxstep
 mov #0,sfxpending
 mov #$a7,sfxrng
 mov #255,pad
 mov #0,trl
 mov #$30,trh
 mov #$3f,ptr
clear:
 mov #0,@r0
 dbnz ptr,clear
 mov #0,slot
 mov #0,timer
 mov #217,prescale
 mov #0,reload
 mov #1,screen
 mov #0,frames
 callf drawbitmap
 ; The emulator rearms joypad input after a serviced P3 interrupt.
 mov #$80,ie
; Timer 0 low overflow is the splash/menu frame clock.
frame:
 mov #0,timer
 nop
 ; Select cadence before starting the timer. Normal ~10 Hz; slide ~30 Hz.
 ld mode
 bz normaltiming
 mov #243,prescale
 br starttimer
normaltiming:
 mov #217,prescale
starttimer:
 mov #$40,timer
 ld screen
 be #1,screen_splash
 be #2,screen_farms
 br simulation_frame
screen_splash:
 jmpf splashscreen
screen_farms:
 jmpf farmscreen
simulation_frame:
 bno pad,6,mode_exit
 callf overlay
 callf sfxclock
 ld mode
 bz colony
 callf sand
 callf overlay
 inc frames
 callf autosave_tick
 jmpf wait
colony:
 callf ensure_one_ant
 callf control
 inc tick
 mov #ants,ptr
nextant:
 callf unpack
 callf random
 bnz alive
 ; A sole worker does not age toward death; only colonies with 2+ can retire one.
 ld limit
 sub #ants+6
 bp psw,7,alive
 ld age
 add #64
 st age
 bnz alive
 callf sounddeath
 ; Compact by moving last record into expired slot.
 ld ptr
 bne sel,keepfocus
 mov #0,sel
keepfocus:
 dec limit
 dec limit
 dec limit
 ld limit
 st probe
 bne sel,transfer
 ld ptr
 st sel
transfer:
 ld @r1
 st @r0
 inc probe
 inc ptr
 ld @r1
 st @r0
 inc probe
 inc ptr
 ld @r1
 st @r0
 dec ptr
 dec ptr
 br checkend
alive:
 callf advance
 callf pack
 inc ptr
 inc ptr
 inc ptr
checkend:
 ld ptr
 bne limit,nextant
 callf habitat
render:
 callf ensure_one_ant
 callf overlay
 inc frames
 callf autosave_tick
 ld mode
 bnz wait
 bn timer,1,ontime
 mov #32,slow
 jmpf frame
ontime:
 ld slow
 bz wait
 dec slow
wait:
 bn timer,1,wait
 jmpf frame

splashscreen:
 ld pad
 xor #255
 and #63
 bnz enter_farms
 inc frames
 ld frames
 bne #50,wait
enter_farms:
 mov #2,screen
 mov #0,frames
 mov #0,old
 callf drawbitmap
 callf menu_cursor
 jmpf wait
farmscreen:
 callf menu_control
 ld screen
 bne #2,wait
 ; Any held menu input restarts the five-second idle countdown.
 ld keys
 bz menu_autotimer
 mov #0,frames
 jmpf wait
menu_autotimer:
 inc frames
 ld frames
 bne #50,wait
 ; Start the currently highlighted farm after five idle seconds.
 callf menu_start
 jmpf wait
mode_exit:
 callf save_slot
 jmpf exitgame

autosave_tick:
 inc autosave
 ld autosave
 bne #100,autosave_return
 mov #0,autosave
 callf save_slot
autosave_return:
 ret

; Keep one valid ant record even if a count update is lost or corrupted.
ensure_one_ant:
 ld limit
 sub #ants+3
 bp psw,7,ensure_one_ant_reset
 ret
ensure_one_ant_reset:
 mov #ants+3,limit
 mov #24,ants
 mov #16,ants+1
 mov #0,ants+2
 ret

; Flash BIOS routines clobber ACC, TRL, TRH and r0; isolate and restore state.
write_flash_page:
 mov #0,ie
 mov #0,psw
 mov #255,$6e
 mov #2,psw
 mov #0,stad
 mov #0,$7c
 mov #0,$7d
 mov #$cd,ocr
 callf flashwrite
 mov #2,psw
 st tmp
 ld tmp
 bnz flash_write_cleanup
 callf flashverify
 mov #2,psw
 st tmp
flash_write_cleanup:
 mov #$ef,ocr
 mov #0,psw
 mov #0,$6e
 mov #2,psw
 mov #0,trl
 mov #$30,trh
 mov #1,xbnk
 mov #$80,ie
 ld tmp
 ret

read_flash_page:
 mov #0,ie
 mov #2,psw
 mov #0,stad
 mov #0,$7d
 mov #$4d,ocr
 callf flashread
 mov #$ef,ocr
 mov #2,psw
 mov #0,trl
 mov #$30,trh
 mov #1,xbnk
 mov #$80,ie
 ret

; Flash snapshots; Each farm has two six-page copies: 3 pages per snapshot, alternating.
; Payload = 192 terrain bytes, 64 ant bytes, and 18 simulation fields.
; Page 0 is committed last, so a torn write leaves the prior copy usable.
save_slot:
 ; Select the inactive copy and advance the snapshot sequence.
 ld slotcopy
 xor #1
 st copy
 inc seq
 ; Clear display overlays while the bitmap is serialized.
 callf overlay
 ; Page 0 invalid header plus terrain bytes 0..123.
 mov #0,page
 callf setpage
 mov #$80,ptr
 mov #0,byteval
 st @r0
 inc ptr
 mov #1,byteval
 st @r0
 inc ptr
 ld slot
 st @r0
 inc ptr
 ld seq
 st @r0
 inc ptr
 mov #0,checksum
 mov #0,pageidx
save_p0_loop:
 ld pageidx
 callf terrainread
 st @r0
 add checksum
 st checksum
 inc ptr
 inc pageidx
 ld pageidx
 bne #124,save_p0_loop
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_1
 jmpf save_failed
save_write_ok_1:
 ; Page 1 holds terrain bytes 124..191 and all 64 ant bytes.
 mov #1,page
 callf setpage
 mov #124,pageidx
save_p1_terrain:
 ld pageidx
 callf terrainread
 st @r0
 add checksum
 st checksum
 inc ptr
 inc pageidx
 ld pageidx
 bne #192,save_p1_terrain
 mov #ants,probe
 mov #60,i
save_p1_ants:
 ld @r1
 st @r0
 add checksum
 st checksum
 inc ptr
 inc probe
 dbnz i,save_p1_ants
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_2
 jmpf save_failed
save_write_ok_2:
 ; Page 2 contains resumable simulation state and checksum trailer.
 mov #2,page
 callf setpage
 mov #$80,ptr
 mov #ants+60,probe
 mov #4,i
save_p2_ants:
 ld @r1
 st @r0
 add checksum
 st checksum
 inc ptr
 inc probe
 dbnz i,save_p2_ants
 mov #limit,probe
 callf savemeta
 mov #seed,probe
 callf savemeta
 mov #seedhi,probe
 callf savemeta
 mov #tick,probe
 callf savemeta
 mov #slow,probe
 callf savemeta
 mov #sel,probe
 callf savemeta
 mov #mode,probe
 callf savemeta
 mov #frames,probe
 callf savemeta
 mov #recycled,probe
 callf savemeta
 mov #row,probe
 callf savemeta
 mov #width,probe
 callf savemeta
 mov #leftedge,probe
 callf savemeta
 mov #moved,probe
 callf savemeta
 mov #cx,probe
 callf savemeta
 mov #cy,probe
 callf savemeta
 mov #autosave,probe
 callf savemeta
 mov #ttl,probe
 callf savemeta
 mov #sfxrng,probe
 callf savemeta
 ld checksum
 st @r0
 xor #255
 inc ptr
 st @r0
 inc ptr
 mov #$5a,acc
 st @r0
 inc ptr
mov #103,i
save_p2_fill:
 mov #$ff,acc
 st @r0
 inc ptr
 dbnz i,save_p2_fill
save_p2_write:
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_3
 jmpf save_failed
save_write_ok_3:
 ; Commit target copy by writing the valid header and terrain again.
 mov #0,page
 callf setpage
 mov #$a7,acc
 st @r0
 inc ptr
 mov #1,acc
 st @r0
 inc ptr
 ld slot
 st @r0
 inc ptr
 ld seq
 st @r0
 inc ptr
 mov #0,pageidx
save_p0_commit:
 ld pageidx
 callf terrainread
 st @r0
 inc ptr
 inc pageidx
 ld pageidx
 bne #124,save_p0_commit
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_4
 jmpf save_failed
save_write_ok_4:
 ld copy
 st slotcopy
 callf overlay
 ret
save_failed:
 callf overlay
 ret

; `page` is a page within the six-page farm slot; set buffer pointer and BIOS page.
setpage:
 mov #0,$7c
 mov #0,$7d
 ld slot
 add slot
 st pageidx
 ld slot
 add pageidx
 st pageidx
 add pageidx
 st pageidx
 ld copy
 st byteval
 add copy
 add byteval
 add pageidx
 st pageidx
 ld page
 add pageidx
 st pageidx
 ; BIOS page address is byte-addressed: reserved data starts at $4000.
 ld pageidx
 and #1
 bz setpage_low_zero
 mov #$80,$7f
 br setpage_high
setpage_low_zero:
 mov #0,$7f
setpage_high:
 ld pageidx
 clr1 psw,7
 rorc
 add #$40
 st $7e
 mov #0,$7d
 mov #$80,ptr
 ret

terrainread:
 ; pageidx is a linear terrain index; map it to (x,y) and read XRAM.
 mov #0,yy
 mov #0,xx
 ld pageidx
 st byteval
terrainread_row:
 ld byteval
 sub #6
 bn psw,7,terrainread_done
 st byteval
 inc yy
 br terrainread_row
terrainread_done:
 ld byteval
 add byteval
 st xx
 ld xx
 add xx
 st xx
 ld xx
 add xx
 st xx
 callf address
 ld @r2
 ret

savemeta:
 ; probe points to a one-byte RAM field; copy it into the page buffer.
 ld @r1
 st @r0
 add checksum
 st checksum
 inc ptr
 ret

load_slot:
 ; Validate copies in order, prefer copy 0 if valid, otherwise copy 1.
 mov #0,copy
 callf validatecopy
 st valid0
 ld seq
 st seq0
 mov #1,copy
 callf validatecopy
 st valid1
 ld seq
 st seq1
 ld valid0
 bz load_try_one
 ld valid1
 bz load_copy_zero
 ; Pick copy 1 only if its sequence is newer by less than 128.
 ld seq1
 sub seq0
 bz load_copy_zero
 bp psw,7,load_copy_one
 br load_copy_zero
load_try_one:
 ld valid1
 bnz load_copy_one
 jmpf load_failed
load_copy_one:
 mov #1,copy
 mov #1,slotcopy
 ld seq1
 st seq
 br load_restore
load_copy_zero:
 mov #0,copy
 mov #0,slotcopy
 ld seq0
 st seq
load_restore:
 ; Restore terrain from first two pages.
 mov #0,page
 callf setpage
 callf read_flash_page
 mov #0,pageidx
 mov #$84,ptr
load_p0:
 ld @r0
 callf terrainwrite
 inc pageidx
 ld pageidx
 bne #124,load_p0
 mov #1,page
 callf setpage
 callf read_flash_page
 mov #$80,ptr
load_p1_terrain:
 ld pageidx
 callf terrainwrite
 inc pageidx
 ld pageidx
 bne #192,load_p1_terrain
 ; Restore 64 ant bytes and 18 state bytes from pages 1 and 2.
 mov #$c4,ptr
 mov #ants,probe
 mov #60,i
load_ants:
 ld @r0
 st @r1
 inc ptr
 inc probe
 dbnz i,load_ants
 mov #2,page
 callf setpage
 callf read_flash_page
 mov #$80,ptr
 mov #ants+60,probe
 mov #4,i
load_p2_ants:
 ld @r0
 st @r1
 inc ptr
 inc probe
 dbnz i,load_p2_ants
 mov #limit,probe
 inc ptr
 inc ptr
 inc ptr
 inc ptr
 callf loadmeta
 mov #seed,probe
 callf loadmeta
 mov #seedhi,probe
 callf loadmeta
 mov #tick,probe
 callf loadmeta
 mov #slow,probe
 callf loadmeta
 mov #sel,probe
 callf loadmeta
 mov #mode,probe
 callf loadmeta
 mov #frames,probe
 callf loadmeta
 mov #recycled,probe
 callf loadmeta
 mov #row,probe
 callf loadmeta
 mov #width,probe
 callf loadmeta
 mov #leftedge,probe
 callf loadmeta
 mov #moved,probe
 callf loadmeta
 mov #cx,probe
 callf loadmeta
 mov #cy,probe
 callf loadmeta
 mov #autosave,probe
 callf loadmeta
 mov #ttl,probe
 callf loadmeta
 mov #sfxrng,probe
 callf loadmeta
 mov #0,sfxkind
 mov #0,sfxpending
 mov #0,sfxlen
 mov #0,old
 mov #1,acc
 ret
load_failed:
 mov #0,acc
 ret

validatecopy:
 mov #0,seq
 mov #0,page
 callf setpage
 callf read_flash_page
 mov #$80,ptr
 ld @r0
 bne #$a7,validate_bad
 inc ptr
 ld @r0
 bne #1,validate_bad
 inc ptr
 ld @r0
 bne slot,validate_bad
 inc ptr
 ld @r0
 st seq
 inc ptr
 mov #0,checksum
 mov #0,lcd
validate_p0:
 ld @r0
 add checksum
 st checksum
 inc ptr
 inc lcd
 ld lcd
 bne #124,validate_p0
 mov #1,page
 callf setpage
 callf read_flash_page
 mov #$80,ptr
validate_p1:
 ld @r0
 add checksum
 st checksum
 inc ptr
 ld ptr
 bne #0,validate_p1
 mov #2,page
 callf setpage
 callf read_flash_page
 mov #$80,ptr
 mov #22,i
validate_p2sum:
 ld @r0
 add checksum
 st checksum
 inc ptr
 dbnz i,validate_p2sum
 ld @r0
 bne checksum,validate_bad
 inc ptr
 ld @r0
 st tmp
 ld checksum
 xor #255
 bne tmp,validate_bad
 inc ptr
 ld @r0
 bne #$5a,validate_bad
 mov #1,acc
 ret
validate_bad:
 mov #0,acc
 ret

terrainwrite:
 ; pageidx is the linear index; acc is the incoming pixel byte.
 st tmp
 mov #0,yy
 mov #0,xx
 ld pageidx
 st byteval
terrainwrite_row:
 ld byteval
 sub #6
 bn psw,7,terrainwrite_done
 st byteval
 inc yy
 br terrainwrite_row
terrainwrite_done:
 ld byteval
 add byteval
 st xx
 ld xx
 add xx
 st xx
 ld xx
 add xx
 st xx
 callf address
 ld tmp
 st @r2
 ret

loadmeta:
 ld @r0
 st @r1
 inc ptr
 inc probe
 ret

initfarm:
 mov #0,mode
 mov #0,tick
 mov #0,slow
 mov #0,frames
 mov #0,sel
 mov #0,ttl
 mov #0,old
 mov #0,autosave
 mov #0,recycled
 mov #0,row
 mov #0,width
 mov #0,leftedge
 mov #0,moved
 mov #0,cx
 mov #0,cy
 mov #0,seq
 mov #1,slotcopy
 ld slot
 xor #$ab
 st seed
 ld slot
 xor #$53
 st seedhi
 mov #ants,probe
clearfarmants:
 mov #0,@r1
 inc probe
 ld probe
 bne #endants,clearfarmants
 mov #ants+3,limit
 mov #24,ants
 mov #16,ants+1
; Clear and repaint the 48x32 terrain; the first six rows remain open sky.
 mov #0,yy
initrow:
 mov #0,xx
 callf address
 mov #6,i
 ld yy
 sub #6
 bp psw,7,sky
 mov #255,acc
 br fillrow
sky:
 mov #0,acc
fillrow:
 st @r2
 inc lcd
 dbnz i,fillrow
 inc yy
 ld yy
 bne #32,initrow
 mov #24,xx
 mov #6,yy
shaft:
 callf flip
 inc yy
 ld yy
 bne #15,shaft
 mov #23,xx
nest:
 callf flip
 inc yy
 callf flip
 dec yy
 inc xx
 ld xx
 bne #26,nest
 callf overlay
 ret

drawbitmap:
 mov #0,pageidx
 mov #0,yy
drawrow:
 ; The LCD row base is constant across its six packed bytes.
 mov #0,trl
 mov #$30,trh
 ld yy
 and #15
 ldc
 st lcd
 mov #0,xbnk
 bn yy,4,draw_upper_bank
 inc xbnk
draw_upper_bank:
 mov #0,col
 drawbyte:
 ; Reset the ROM table base before each absolute image-byte read.
 ld screen
 be #1,draw_splash_byte
 mov #$20,trl
 mov #$31,trh
 br draw_byte_read
draw_splash_byte:
 mov #$60,trl
 mov #$30,trh
draw_byte_read:
 ld pageidx
 ldc
 st @r2
 inc lcd
 inc pageidx
 inc col
 ld col
 bne #6,drawbyte
 inc yy
 ld yy
 bne #32,drawrow
 ret

menu_cursor:
 ld slot
 be #0,cursor0
 be #1,cursor1
 be #2,cursor2
 mov #25,yy
 br cursor_band
cursor0:
 mov #7,yy
 br cursor_band
cursor1:
 mov #13,yy
 br cursor_band
cursor2:
 mov #19,yy
cursor_band:
 ; XOR the full five-pixel text band to highlight the selected farm.
 mov #5,i
cursor_band_row:
 mov #0,xx
 mov #48,j
cursor_band_pixel:
 callf flip
 inc xx
 dbnz j,cursor_band_pixel
 inc yy
 dbnz i,cursor_band_row
 ret

menu_control:
 ld pad
 xor #255
 and #63
 st keys
 ld old
 xor #255
 and keys
 st edge
 ld keys
 st old
 ; A is deferred until release: a short press selects, a hold clears.
 ld bmuted
 bz menu_a_idle
 ld keys
 and #16
 bz menu_a_release
 ld bmuted
 bne #1,menu_done
 inc bhold
 ld bhold
 bne #8,menu_done
 mov #2,bmuted
 callf clear_slot
 mov #2,bmuted
 ret
menu_a_release:
 ld bmuted
 bne #1,menu_a_cancel
 mov #0,bhold
 mov #0,bmuted
 jmpf menu_start
menu_a_cancel:
 mov #0,bhold
 mov #0,bmuted
 ret
menu_a_idle:
 ld keys
 and #16
 bz menu_directions
 mov #1,bmuted
 mov #1,bhold
 ret
menu_directions:
 ld edge
 and #1
 bnz menu_up
 ld edge
 and #2
 bnz menu_down
menu_done:
 ret
menu_up:
 callf menu_cursor
 ld slot
 bz menu_wrap_up
 dec slot
 br menu_moved
menu_wrap_up:
 mov #3,slot
 br menu_moved
menu_down:
 callf menu_cursor
 inc slot
 ld slot
 bne #4,menu_moved
 mov #0,slot
menu_moved:
 callf menu_cursor
 ret
clear_slot:
 ; Invalidate both committed snapshots for this selected farm.
 mov #0,copy
 callf clear_slot_copy
 mov #1,copy
 callf clear_slot_copy
 mov #0,old
 callf drawbitmap
 callf menu_cursor
 ret
clear_slot_copy:
 mov #0,page
 callf setpage
 mov #$80,ptr
 mov #128,i
 mov #255,acc
clear_slot_fill:
 st @r0
 inc ptr
 dbnz i,clear_slot_fill
 mov #$80,ptr
 mov #0,acc
 st @r0
 callf write_flash_page
 ret
menu_start:
 callf initfarm
 ; Do not block startup on flash writes; autosave_tick saves after 100 frames.
 mov #0,screen
 mov #0,autosave
 mov #0,old
 mov #0,bhold
 mov #0,bmuted
 ; Enter the live colony loop immediately after choosing a farm.
 jmpf simulation_frame


; Event requests play short, distinct Timer 1 patterns. Collapse drops use a
; separate LFSR to make rough, changing pitches without perturbing simulation RNG.
sounddrop:
 ld mode
 bnz soundcollapse
 mov #1,sfxevent
 jmpf sfxrequest
soundbirth:
 mov #2,sfxevent
 jmpf sfxrequest
sounddeath:
 mov #3,sfxevent
 jmpf sfxrequest
soundremove:
 mov #4,sfxevent
 jmpf sfxrequest
sfxrequest:
 ld muted
 bz sfxrequest_unmuted
 ret
sfxrequest_unmuted:
 ld sfxkind
 bnz sfxqueue
 ld sfxevent
 st sfxkind
 mov #0,sfxstep
 jmpf sfxplay
sfxqueue:
 ld sfxevent
 st sfxpending
 ret
soundcollapse:
 ld muted
 bz soundcollapse_unmuted
 ret
soundcollapse_unmuted:
 ld sfxrng
 clr1 psw,7
 rorc
 st sfxrng
 bn psw,7,sfxnoise_ready
 ld sfxrng
 xor #$b4
 st sfxrng
sfxnoise_ready:
 ld sfxrng
 and #7
 add #80
 ldc
 st t1lr
 ld sfxrng
 and #7
 add #84
 ldc
 st t1lc
 mov #0,sfxkind
 mov #0,sfxpending
 mov #1,sfxlen
 mov #$50,t1cnt
 ret
sfxclock:
 ld sfxlen
 bnz sfxclock_live
 ret
sfxclock_live:
 dec sfxlen
 ld sfxlen
 bz sfxclock_expired
 ret
sfxclock_expired:
 mov #$10,t1cnt
 ld sfxkind
 bnz sfxclock_pattern
 ret
sfxclock_pattern:
 inc sfxstep
 ld sfxkind
 be #1,sfxcheck2
 be #2,sfxcheck3
 be #3,sfxcheck3
 be #4,sfxcheck1
 br sfxendpattern
sfxcheck1:
 br sfxendpattern
sfxcheck2:
 ld sfxstep
 be #1,sfxplay
 br sfxendpattern
sfxcheck3:
 ld sfxstep
 be #1,sfxplay
 be #2,sfxplay
 br sfxendpattern
sfxendpattern:
 mov #0,sfxkind
 ld sfxpending
 bnz sfxpending_start
 ret
sfxpending_start:
 st sfxkind
 mov #0,sfxpending
 mov #0,sfxstep
 jmpf sfxplay
sfxplay:
 ld sfxkind
 be #1,sfxdropnote
 be #2,sfxbirthnote
 be #3,sfxdeathnote
 be #4,sfxremovenote
 br sfxendpattern
sfxdropnote:
 ld sfxstep
 bnz sfxdrop_low
 mov #$d0,t1lr
 mov #$dc,t1lc
 br sfxbegin
sfxdrop_low:
 mov #$c0,t1lr
 mov #$d0,t1lc
 br sfxbegin
sfxbirthnote:
 ld sfxstep
 be #0,sfxbirth_low
 be #1,sfxbirth_mid
 mov #$d0,t1lr
 mov #$dc,t1lc
 br sfxbegin
sfxbirth_low:
 mov #$c0,t1lr
 mov #$d0,t1lc
 br sfxbegin
sfxbirth_mid:
 mov #$c8,t1lr
 mov #$d6,t1lc
 br sfxbegin
sfxdeathnote:
 ld sfxstep
 be #0,sfxdeath_high
 be #1,sfxdeath_mid
 mov #$c8,t1lr
 mov #$d6,t1lc
 br sfxbegin
sfxdeath_high:
 mov #$d8,t1lr
 mov #$e2,t1lc
 br sfxbegin
sfxdeath_mid:
 mov #$d0,t1lr
 mov #$dc,t1lc
 br sfxbegin
sfxremovenote:
 mov #$c8,t1lr
 mov #$d6,t1lc
 br sfxbegin
sfxbegin:
 mov #1,sfxlen
 mov #$50,t1cnt
sfxclockret:
 ret
soundret:
 ret
soundstop:
 mov #0,sfxlen
 mov #0,sfxkind
 mov #0,sfxpending
 mov #$10,t1cnt
 ret

; 16-bit Galois LFSR. Return whitened low byte.
random:
 ld seedhi
 clr1 psw,7
 rorc
 st seedhi
 ld seed
 rorc
 st seed
 bn psw,7,rnddone
 ld seedhi
 xor #$b4
 st seedhi
rnddone:
 ld seed
 xor seedhi
 ret

; Bounds check works for underflow too. Zero = outside.
inside:
 callf wrapx
 ld yy
 sub #32
 bn psw,7,outside
 mov #1,acc
 ret
outside:
 mov #0,acc
 ret
wrapx:
 ld xx
 bp acc,7,wrapnegative
 sub #48
 bp psw,7,wrapdone
 st xx
 ret
wrapnegative:
 ld xx
 add #48
 st xx
wrapdone:
 ret
address:
 callf wrapx
 mov #0,xbnk
 bn yy,4,upper
 inc xbnk
upper:
 ld yy
 and #15
 ldc
 st lcd
 ld xx
 ror
 ror
 ror
 and #7
 add lcd
 st lcd
 ld xx
 and #7
 add #16
 ldc
 st mask
 ret
readbit:
 callf address
 and @r2
 ret
flip:
 callf address
 xor @r2
 st @r2
 ret

; Each ant is [aaXXXXXX][dddYYYYY]. Tail is one step behind.
; Each three-byte record stores X+age, Y+heading[0..2], and
; heading[3]+last cell direction+fractional-step phase.
unpack:
 ld @r0
 and #63
 st hx
 ld @r0
 and #192
 st age
 inc ptr
 ld @r0
 and #31
 st hy
 ld @r0
 rol
 rol
 rol
 and #7
 st dir
 inc ptr
 ld @r0
 and #1
 bz unpack_heading_low
 ld dir
 or #8
 st dir
unpack_heading_low:
 ld @r0
 and #14
 ror
 and #7
 st radius
 ld @r0
 and #112
 clr1 psw,7
 rorc
 rorc
 rorc
 rorc
 and #7
 st side
 dec ptr
 dec ptr
 ret
pack:
 ld hx
 or age
 st @r0
 inc ptr
 ld dir
 and #7
 ror
 ror
 ror
 or hy
 st @r0
 inc ptr
 ld dir
 and #8
 ror
 ror
 ror
 and #1
 st byteval
 ld radius
 add radius
 or byteval
 st byteval
 ld side
 clr1 psw,7
 rolc
 clr1 psw,7
 rolc
 clr1 psw,7
 rolc
 clr1 psw,7
 rolc
 or byteval
 st @r0
 dec ptr
 dec ptr
 ret
head:
 ld hx
 st xx
 ld hy
 st yy
 ret
tail:
 ld radius
 add #24
 ldc
 st tmp
 ld hx
 sub tmp
 st xx
 ld radius
 add #32
 ldc
 st tmp
 ld hy
 sub tmp
 st yy
 jmpf wrapx
overlay:
 mov #ants,ptr
paint:
 callf unpack
 callf head
 callf flip
 callf tail
 callf flip
 ld ptr
 bne sel,paintnext
 mov #12,i
ring:
 ld i
 add #39
 ldc
 add hx
 st xx
 ld i
 add #51
 ldc
 add hy
 st yy
 callf inside
 bz clipped
 callf flip
clipped:
 dbnz i,ring
paintnext:
 inc ptr
 inc ptr
 inc ptr
 ld ptr
 bne limit,paint
 ret

; Uniform rejection sampling over existing records.
choose:
 callf random
 and #31
 st attempt
 ld attempt
 add attempt
 add attempt
 add #ants
 st ptr
 sub limit
 bn psw,7,choose
 ret
control:
 ld pad
 xor #255
 and #63
 st keys
 ; Track rising edges per button, not only transitions from all-up.
 ; This lets A/B and direction changes register while another key stays held.
 ld old
 xor #255
 and keys
 st edge
 ld keys
 st old
 bz released
 ; A long B hold mutes. Any later fresh press unmutes; release alone does not.
 ld muted
 bz mutechecked
 ld edge
 bz mutechecked
 mov #0,muted
mutechecked:
 ld keys
 bn keys,5,notbheld
 ld bmuted
 bnz bcountdone
 ld bhold
 be #8,bthreshold
 inc bhold
 ld bhold
 bne #8,bcountdone
bthreshold:
 mov #1,muted
 mov #1,bmuted
 callf soundstop
bcountdone:
 br actions
notbheld:
 mov #0,bhold
 mov #0,bmuted
actions:
 mov #100,ttl
 ld sel
 bnz focused
 ld edge
 bz held
 callf choose
 ld ptr
 st sel
 ret
focused:
 ld edge
 bn edge,5,held
 mov #0,sel
held:
 ret
released:
 mov #0,bhold
 mov #0,bmuted
 ld ttl
 bz idle
 dec ttl
 ld ttl
 bnz idle
 mov #0,sel
idle:
 ret

; Collision probe against both body cells of every other ant.
; Input xx,yy; ptr is excluded. Preserve current decoded ant.
occupied:
 mov #ants,probe
scan:
 ld probe
 be ptr,skipant
 ld @r1
 and #63
 st sx
 inc probe
 ld @r1
 and #31
 st sy
 ld @r1
 rol
 rol
 rol
 and #7
 st tmp
 inc probe
 ld @r1
 and #14
 ror
 and #7
 st tmp
 dec probe
 dec probe
 ld sx
 bne xx,second
 ld sy
 be yy,busy
second:
 ld tmp
 add #24
 ldc
 add xx
 st sxcompare
 bp acc,7,occnegative
 sub #48
 bp psw,7,occcompare
 st sxcompare
 br occcompare
occnegative:
 ld sxcompare
 add #48
 st sxcompare
occcompare:
 ld sxcompare
 bne sx,skipant
 ld tmp
 add #32
 ldc
 add yy
 be sy,busy
skipant:
 inc probe
 inc probe
 inc probe
 ld probe
 bne limit,scan
 mov #0,acc
 ret
busy:
 mov #1,acc
 ret

; Exchange a solid target with one open sky cell. Fall to first
; support, skipping sealed columns. Reserve row zero for incoming soil.
dig:
 ld xx
 st nx
 ld yy
 st ny
pickcolumn:
 callf random
 and #63
 st xx
 sub #48
 bn psw,7,pickcolumn
 mov #48,j
trycol:
 mov #1,yy
 callf readbit
 bz falling
 inc xx
 ld xx
 bne #48,morecols
 mov #0,xx
morecols:
 dbnz j,trycol
 ; Saturated surface: feed a grain through a fissure to the
 ; first free pocket under a column. Search all columns if needed.
 inc recycled
 mov #48,j
fissure:
 mov #2,yy
seekair:
 callf readbit
 bz falling
 inc yy
 ld yy
 bne #32,seekair
 inc xx
 ld xx
 bne #48,seeknext
 mov #0,xx
seeknext:
 dbnz j,fissure
 mov #0,acc
 ret
falling:
 inc yy
 ld yy
 be #32,land
 callf readbit
 bz falling
land:
 dec yy
 callf flip
removegrain:
 ld nx
 st xx
 ld ny
 st yy
 callf flip
 mov #1,acc
 ret

; Convert a 16-way heading to adjacent cell steps. Odd headings use a
; 2/5 diagonal cadence, the integer approximation of tan(22.5 degrees).
choose_step:
 ld heading
 and #1
 bz step_even
 ld side
 add #2
 st byteval
 sub #5
 bn psw,7,phase_under
 st side
 mov #1,attempt
 br phase_ready
phase_under:
 ld byteval
 st side
 mov #0,attempt
phase_ready:
 ld heading
 and #2
 bz odd_lower
 ld heading
 clr1 psw,7
 rorc
 and #7
 st radius
 ld attempt
 bnz step_ready
 inc radius
 ld radius
 and #7
 st radius
 br step_ready
odd_lower:
 ld heading
 clr1 psw,7
 rorc
 and #7
 st radius
 ld attempt
 bz step_ready
 inc radius
 br step_ready
step_even:
 mov #0,side
 ld heading
 clr1 psw,7
 rorc
 and #7
 st radius
step_ready:
 ret

advance:
 callf head
 callf readbit
 st buried
 bz looktail
 ; clear buried head before stepping
 callf dig
 bzo stuck
looktail:
 callf tail
 callf readbit
 or buried
 st buried
 ld dir
 st heading
 ld ptr
 bne sel,wander
 ld keys
 and #15
 add #64
 ldc
 be #16,unsteered
 st heading
 br travel
unsteered:
 bp keys,4,travel
wander:
 ; Draw uniformly from 0..99 by rejecting the top 56 byte values.
 callf random
 st attempt
 ld attempt
 sub #200
 bn psw,7,wander
 ld attempt
 sub #50
 bp psw,7,travel
 ld attempt
 sub #74
 bp psw,7,leftturn
 ld attempt
 sub #98
 bp psw,7,right
 ; Remaining two outcomes turn around.
 br turnaround
leftturn:
 dec heading
 br travel
right:
 inc heading
 br travel
turnaround:
 ld heading
 add #8
 st heading
 br travel
travel:
 ld heading
 and #15
 st heading
 ; Keep the prior tail direction and fractional phase until movement commits.
 ld radius
 st width
 ld side
 st remaining
 callf choose_step
 ld radius
 add #24
 ldc
 add hx
 st xx
 ld radius
 add #32
 ldc
 add hy
 st yy
 callf inside
 bz rebound
 ld yy
 sub #6
 bp psw,7,rebound
 callf occupied
 bnz rebound
 callf readbit
 bz step
 ld buried
 bnz excavate
 ld ptr
 bne sel,chance
 bp keys,4,excavate
chance:
 callf random
 and #3
 bnz noaction
excavate:
 callf dig
 bz rebound
noaction:
rebound:
 ; A blocked step does not move, rotate the tail, or reverse the heading.
 ld width
 st radius
 ld remaining
 st side
 br stuck
step:
 ld xx
 st hx
 ld yy
 st hy
 ld heading
 st dir
stuck:
 ret

; Probe around a random worker. 5x5 vacancy starts a cave-in.
; Otherwise a 3x3 room may hatch a new worker.
habitat:
 ld tick
 and #3
 bnz done
 callf choose
 callf unpack
 ld hx
 st cx
 ld hy
 st cy
 mov #2,radius
 callf room
 bz birth
 ld cy
 add #2
 st cy
 mov #1,mode
 callf sandreset
 ret
birth:
 ld slow
 bnz done
 bp timer,1,done
 ld limit
 be #endants,done
 callf random
 and #3
 bnz done
 mov #1,radius
 callf room
 bz done
 ; place on row above the sampled worker
 ld limit
 st ptr
 dec hy
 mov #0,dir
 mov #0,radius
 mov #0,side
 mov #0,age
 callf head
 callf occupied
 bnz done
 callf tail
 callf occupied
 bnz done
 callf pack
 inc limit
 inc limit
 inc limit
 callf soundbirth
done:
 ret
room:
 ld cy
 sub radius
 st yy
 sub #6
 bp psw,7,blocked
 ld radius
 add radius
 add #1
 st i
 st attempt
roomrow:
 ld attempt
 st j
 ld cx
 sub radius
 st xx
roomcol:
 callf inside
 bz blocked
 callf readbit
 bnz blocked
 inc xx
 dbnz j,roomcol
 inc yy
 dbnz i,roomrow
 mov #1,acc
 ret
blocked:
 mov #0,acc
 ret

; Exclusive avalanche. Exactly one source row per frame.
; Sweep state persists across frames; reset only between sweeps.
; Each source row is one cell wider per side than the row below.
sandreset:
 mov #0,moved
 ld cy
 st row
 ld cx
 st leftedge
 mov #1,width
 ret
sand:
 dec row
 ld width
 be #48,fullrow
 dec leftedge
 ld leftedge
 st xx
 callf wrapx
 ld xx
 st leftedge
 ld width
 add #2
 bne #49,savewidth
 mov #48,acc
savewidth:
 st width
fullrow:
 ld width
 st remaining
 ld leftedge
 st col
sandcol:
 callf source
 callf readbit
 bz onward
 inc yy
 callf landing
 bz drop
 callf random
 and #1
 bz firstleft
 mov #1,side
 br diagonal
firstleft:
 mov #255,side
diagonal:
 ld col
 add side
 st xx
 callf landing
 bz drop
 ld col
 sub side
 st xx
 callf landing
 bnz onward
drop:
 callf flip
 callf source
 callf flip
 callf sounddrop
 mov #1,moved
onward:
 dec remaining
 ld remaining
 bz rowend
 inc col
 ld col
 bne #48,sandcol
 mov #0,col
 br sandcol
rowend:
 ld row
 bnz still
 ld moved
 bz settled
 jmpf sandreset
settled:
 mov #0,mode
still:
 ret
source:
 ld row
 st yy
 ld col
 st xx
 ret
landing:
 callf wrapx
 ld cy
 sub yy
 st radius
 ld xx
 sub cx
 bn psw,7,positive
 ld cx
 sub xx
positive:
 st tmp
 sub #24
 bp psw,7,shortdistance
 mov #48,acc
 sub tmp
 br comparecone
shortdistance:
 ld tmp
comparecone:
 sub radius
 bz valid
 bn psw,7,wall
valid:
 jmpf readbit
wall:
 mov #1,acc
 ret
.cnop 0,$200
; Runtime lookup tables are moved past executable code to make room for the
; fixed VMU BIOS flash-call vectors at $0100 and $0120. TR points at $3000.
.org $3000
lookup_tables:
.byte $80,$86,$90,$96,$a0,$a6,$b0,$b6,$c0,$c6,$d0,$d6,$e0,$e6,$f0,$f6
.byte $80,$40,$20,$10,$08,$04,$02,$01,$01,$01,$00,$ff,$ff,$ff,$00,$01
.byte $00,$01,$01,$01,$00,$ff,$ff,$ff,$ff,$00,$01,$02,$02,$02,$01,$00
.byte $ff,$fe,$fe,$fe,$fe,$fe,$fe,$ff,$00,$01,$02,$02,$02,$01,$00,$ff
.byte $10,$0c,$04,$10,$08,$0a,$06,$08,$00,$0e,$02,$00,$10,$0c,$04,$10
.byte $c8,$c9,$ca,$cb,$cc,$cd,$ce,$cf,$e4,$e4,$e5,$e5,$e6,$e6,$e7,$e7
.org $3060
splash_bitmap:
.byte $3f, $ff, $ff, $ff, $ff, $fc, $40, $00, $00, $00, $00, $02, $80, $08, $78, $3c
.byte $10, $01, $80, $04, $84, $42, $20, $01, $80, $01, $02, $81, $00, $01, $80, $1d
.byte $01, $01, $38, $01, $80, $01, $02, $81, $00, $01, $80, $04, $84, $42, $20, $01
.byte $80, $08, $78, $3c, $10, $01, $80, $00, $00, $00, $00, $01, $9c, $0c, $80, $9c
.byte $00, $01, $88, $08, $00, $10, $c0, $01, $89, $9c, $98, $98, $59, $b1, $89, $48
.byte $94, $91, $d1, $51, $9d, $48, $94, $99, $d1, $51, $80, $00, $00, $36, $00, $01
.byte $80, $00, $00, $e6, $00, $01, $80, $07, $cd, $d9, $00, $01, $80, $0f, $ff, $f0
.byte $80, $01, $80, $0f, $ee, $e0, $00, $01, $80, $07, $d5, $00, $00, $01, $84, $00
.byte $24, $84, $02, $03, $ff, $c0, $5f, $fc, $0f, $ff, $ff, $f1, $ff, $fc, $ff, $df
.byte $ef, $c7, $f7, $e9, $ff, $ff, $fe, $0e, $ff, $e1, $c0, $f7, $f8, $7f, $ff, $8f
.byte $00, $3f, $fc, $ff, $fd, $9e, $6d, $9f, $f8, $f7, $ff, $be, $6d, $9b, $fd, $ff
.byte $bf, $00, $00, $3f, $6f, $fe, $ff, $00, $00, $fe, $3f, $ff, $ff, $ff, $ff, $fc
.org $3120
farm_menu_bitmap:
.byte $1b, $a3, $9b, $83, $93, $28, $22, $22, $21, $02, $2a, $b8, $13, $23, $21, $03
.byte $3b, $38, $0a, $22, $21, $02, $2a, $a8, $33, $bb, $99, $02, $2a, $a8, $00, $00
.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $e4, $ca, $04, $0e, $ac, $ea
.byte $8a, $ae, $0c, $08, $ea, $4a, $ce, $ce, $04, $0c, $ec, $44, $8a, $aa, $04, $08
.byte $a8, $44, $8a, $aa, $0e, $0e, $a8, $44, $00, $00, $00, $00, $00, $00, $e4, $ca
.byte $0c, $0e, $ac, $ea, $8a, $ae, $02, $08, $ea, $4a, $ce, $ce, $04, $0c, $ec, $44
.byte $8a, $aa, $08, $08, $a8, $44, $8a, $aa, $0e, $0e, $a8, $44, $00, $00, $00, $00
.byte $00, $00, $e4, $ca, $0c, $0e, $ac, $ea, $8a, $ae, $02, $08, $ea, $4a, $ce, $ce
.byte $04, $0c, $ec, $44, $8a, $aa, $02, $08, $a8, $44, $8a, $aa, $0c, $0e, $a8, $44
.byte $00, $00, $00, $00, $00, $00, $e4, $ca, $0a, $0e, $ac, $ea, $8a, $ae, $0a, $08
.byte $ea, $4a, $ce, $ce, $0e, $0c, $ec, $44, $8a, $aa, $02, $08, $a8, $44, $8a, $aa
.byte $02, $0e, $a8, $44, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
.org $4000
; Four farms, each with two three-page snapshots for safe alternating saves.
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
.byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
