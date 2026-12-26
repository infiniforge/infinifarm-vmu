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
entrycol=41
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
; Four bytes per ant: three packed body/state bytes and one target X/Y byte.
endants=$94
antbytes=endants-ants
snapshot_p0terrain=124
snapshot_p1terrain=192-snapshot_p0terrain
snapshot_p1ants=128-snapshot_p1terrain
snapshot_p2ants=antbytes-snapshot_p1ants
snapshot_meta=18
snapshot_p2payload=snapshot_p2ants+snapshot_meta
; Bank 0: $10..$63 holds ants across BIOS staging, below flag $6e and
; the stack ($80 upwards). Bank-0 r1 is independent of bank-1 r1.
antshadow=$10
; Persistent shared surface value in bank 0, outside the snapshot shadow.
ground=$64
surfaceclock=$65
; Row caches share the flash staging area, rebuilt every collapse frame.
sandsrc=$94
sanddst=$9a
sandmask=$a0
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
 mov #$cd,ocr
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
 callf sample_controls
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
 sub #ants+8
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
 inc probe
 inc ptr
 ld @r1
 st @r0
 dec ptr
 dec ptr
 dec ptr
 br checkend
alive:
 callf advance
 callf pack
 inc ptr
 inc ptr
 inc ptr
 inc ptr
checkend:
 ld mode
 bz colony_continue
 ; A full-top fallback is requested inside advance(). Its callers still use
 ; moved and row as ant scratch, so initialize only after advance and pack
 ; return. Otherwise chamber completion (moved=2) truncates the next sweep.
 mov #0,moved
 callf sandreset
 br render
colony_continue:
 ld ptr
 bne limit,nextant
 callf surface_tick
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
 callf draw_slot_statuses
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
 sub #ants+4
 bp psw,7,ensure_one_ant_reset
 ret
ensure_one_ant_reset:
 mov #ants+4,limit
 mov #24,ants
 mov #16,ants+1
 mov #0,ants+2
 mov #$ff,ants+3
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
 mov #$cd,ocr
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
 mov #$cd,ocr
 mov #2,psw
 mov #0,trl
 mov #$30,trh
 mov #1,xbnk
 mov #$80,ie
 ret

; Flash snapshots; Each farm has two six-page copies: 3 pages per snapshot, alternating.
; Payload = 192 terrain bytes, 84 ant bytes, and 18 simulation fields.
; Page 0 is committed last, so a torn write leaves the prior copy usable.
; The BIOS parameter bytes $7c..$7f and buffer $80..$ff alias bank-1 ants.
; Shadow all records before staging; never serialize ants from that buffer.
; Shadow helpers clobber bank-1 probe/i and bank-0 r1; PSW=2 selects RAM bank 1.
shadow_ants:
 mov #0,psw
 mov #antshadow,probe
 mov #2,psw
 mov #ants,probe
 mov #antbytes,i
shadow_ants_loop:
 ld @r1
 mov #0,psw
 st @r1
 inc probe
 mov #2,psw
 inc probe
 dbnz i,shadow_ants_loop
 ret
restore_ants:
 mov #0,psw
 mov #antshadow,probe
 mov #2,psw
 mov #ants,probe
 mov #antbytes,i
restore_ants_loop:
 mov #0,psw
 ld @r1
 inc probe
 mov #2,psw
 st @r1
 inc probe
 dbnz i,restore_ants_loop
 ret
shadow_next:
 mov #0,psw
 ld @r1
 inc probe
 mov #2,psw
 ret

save_slot:
 callf shadow_ants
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
 mov #0,acc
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
 bne #snapshot_p0terrain,save_p0_loop
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_1
 jmpf save_failed
save_write_ok_1:
 ; Page 1 holds terrain bytes 124..191 and the first 60 ant bytes.
 mov #1,page
 callf setpage
 mov #snapshot_p0terrain,pageidx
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
 mov #0,psw
 mov #antshadow,probe
 mov #2,psw
 mov #snapshot_p1ants,i
save_p1_ants:
 callf shadow_next
 st @r0
 add checksum
 st checksum
 inc ptr
 dbnz i,save_p1_ants
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_2
 jmpf save_failed
save_write_ok_2:
 ; Page 2 contains remaining ant bytes, simulation state and checksum trailer.
 mov #2,page
 callf setpage
 mov #$80,ptr
 mov #0,psw
 mov #antshadow+snapshot_p1ants,probe
 mov #2,psw
 mov #snapshot_p2ants,i
save_p2_ants:
 callf shadow_next
 st @r0
 add checksum
 st checksum
 inc ptr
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
 mov #entrycol,probe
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
 mov #128-snapshot_p2payload-3,i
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
 bne #snapshot_p0terrain,save_p0_commit
 ; Flash BIOS write requires RC oscillator at 1/6; restore display clock afterward.
 callf write_flash_page
 bz save_write_ok_4
 jmpf save_failed
save_write_ok_4:
 ld copy
 st slotcopy
 callf restore_ants
 callf overlay
 ret
save_failed:
 callf restore_ants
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
 mov #1,xbnk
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
 bp psw,7,terrainread_done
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
 st tmp
 mov #1,xbnk
 ld tmp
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
 ; Pick copy 1 only for wrapped delta 1..127; ties and delta 128 prefer copy 0.
 ld seq1
 sub seq0
 bz load_copy_zero
 bn acc,7,load_copy_one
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
 ; Read the ant payload first; repaint terrain after all saved state is restored.
 mov #1,page
 callf setpage
 callf read_flash_page
 ; Restore 84 ant bytes and 18 state bytes from pages 1 and 2.
 mov #$80+snapshot_p1terrain,ptr
 mov #ants,probe
 mov #snapshot_p1ants,i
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
 mov #ants+snapshot_p1ants,probe
 mov #snapshot_p2ants,i
load_p2_ants:
 ld @r0
 st @r1
 inc ptr
 inc probe
 dbnz i,load_p2_ants
 mov #limit,probe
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
 mov #entrycol,probe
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
 ; Older snapshots store moved as a boolean. Restart a saved slide from its
 ; original floor so no changed lower rows can be skipped on restoration.
 ld mode
 bz load_collapse_ready
 mov #0,moved
 callf sandreset
load_collapse_ready:
 ; Repaint all saved terrain bytes after loading simulation state.
 callf shadow_ants
 callf render_loaded_terrain
 callf ground_recalc
 mov #0,psw
 mov #0,surfaceclock
 mov #2,psw
 callf restore_ants
 ; The first live frame removes overlays, so seed them over the restored map.
 callf overlay
 mov #1,acc
 ret
load_failed:
 mov #0,acc
 ret

; Render all 192 terrain bytes from flash: 124 from page 0, then 68 from page 1.
render_loaded_terrain:
 mov #0,page
 callf setpage
 callf read_flash_page
 mov #$84,ptr
 mov #0,pageidx
render_terrain_p0:
 ld @r0
 callf terrainwrite
 inc ptr
 inc pageidx
 ld pageidx
 bne #snapshot_p0terrain,render_terrain_p0
 mov #1,page
 callf setpage
 callf read_flash_page
 mov #$80,ptr
 mov #snapshot_p0terrain,pageidx
render_terrain_p1:
 ld @r0
 callf terrainwrite
 inc ptr
 inc pageidx
 ld pageidx
 bne #192,render_terrain_p1
 ret

validatecopy:
 callf shadow_ants
 callf validatecopy_payload
 st byteval
 callf restore_ants
 ld byteval
 ret
validatecopy_payload:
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
 bne #snapshot_p0terrain,validate_p0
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
 mov #snapshot_p2payload,i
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
 bp psw,7,terrainwrite_done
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
 mov #1,xbnk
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
 mov #255,entrycol
 mov #0,row
 mov #0,width
 mov #0,leftedge
 mov #0,moved
 mov #0,cx
 mov #0,cy
 mov #10,acc
 mov #0,psw
 st ground
 mov #0,surfaceclock
 mov #2,psw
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
 mov #ants+4,limit
 mov #24,ants
 mov #16,ants+1
 mov #0,ants+2
 mov #$ff,ants+3
; Clear and repaint the 48x32 terrain; the first ten rows remain open sky.
 mov #0,yy
initrow:
 mov #0,xx
 callf address
 mov #6,i
 ld yy
 sub #10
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
 mov #10,yy
shaft:
 callf flip
 inc yy
 ld yy
 bne #19,shaft
 mov #23,xx
nest:
 callf flip
 inc yy
 callf flip
 dec yy
 inc xx
 ld xx
 bne #26,nest
 callf ground_recalc
 callf overlay
 ret

drawbitmap:
 mov #0,pageidx
 mov #0,yy
drawrow:
 mov #0,col
drawbyte:
 ; address() needs TR at $3000, so restore the bitmap base before every LDC.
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
 st tmp
 mov #0,trl
 mov #$30,trh
 mov #0,xx
 ld col
 st xx
 ld xx
 add xx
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
 inc pageidx
 inc col
 ld col
 bne #6,drawbyte
 inc yy
 ld yy
 bne #32,drawrow
 ret

; Refresh each farm's EMPTY/SAVED label from its validated flash copies.
draw_slot_statuses:
 ld slot
 st cy
 mov #0,cx
draw_slot_check:
 ld cx
 st slot
 mov #0,copy
 callf validatecopy
 bnz draw_slot_saved
 mov #1,copy
 callf validatecopy
 st buried
 br draw_slot_text
draw_slot_saved:
 mov #1,buried
draw_slot_text:
 ; Status text starts at X=28, four pixels into the three-byte region at X=24.
 ld slot
 add slot
 st yy
 ld yy
 add yy
 add slot
 add slot
 add #7
 st yy
 mov #5,i
draw_slot_row:
 mov #3,j
 mov #0,attempt
 mov #24,xx
draw_slot_byte:
 ld buried
 bz draw_slot_empty_base
 mov #$10,trl
 br draw_slot_base_ready
draw_slot_empty_base:
 mov #0,trl
draw_slot_base_ready:
 mov #$32,trh
 ld attempt
 ldc
 st tmp
 mov #0,trl
 mov #$30,trh
 callf address
 ld tmp
 st @r2
 mov #1,xbnk
 ld xx
 add #8
 st xx
 ld attempt
 add #3
 st attempt
 dbnz j,draw_slot_byte
 inc yy
 dbnz i,draw_slot_row
 inc cx
 ld cx
 bne #4,draw_slot_check
 ld cy
 st slot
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
 bz menu_entropy_done
 callf input_entropy
menu_entropy_done:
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
 callf shadow_ants
 ; Invalidate both committed snapshots for this selected farm.
 mov #0,copy
 callf clear_slot_copy
 mov #1,copy
 callf clear_slot_copy
 callf restore_ants
 mov #0,old
 callf drawbitmap
 callf draw_slot_statuses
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
 ; Restore a valid snapshot, or initialize a fresh farm if neither copy passes.
 callf load_slot
 bnz menu_start_ready
 callf initfarm
menu_start_ready:
 ; Do not block startup on flash writes; autosave_tick saves after 100 frames.
 mov #0,screen
 mov #0,autosave
 mov #0,old
 mov #0,bhold
 mov #0,bmuted
 ; Enter the live colony loop immediately after choosing a farm.
 jmpf simulation_frame


; Event requests play short, distinct Timer 1 patterns; collapses are silent.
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
 ; Cave-ins are intentionally silent; repeated grains made this sound intrusive.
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


; Held controller state and timing perturb the simulation LFSR each frame.
input_entropy:
 ld seed
 xor keys
 xor edge
 xor tick
 xor timer
 st seed
 ld seedhi
 xor frames
 xor slot
 add seed
 st seedhi
 ld seed
 or seedhi
 bnz entropy_ready
 mov #$a7,seedhi
entropy_ready:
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
 bp acc,7,outside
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
 add attempt
 add #ants
 st ptr
 sub limit
 bn psw,7,choose
 ret
sample_controls:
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
 ; Mix held input each frame, including slides, before any RNG draws.
 ld keys
 bz sample_controls_done
 callf input_entropy
sample_controls_done:
 ld keys
 st old
 ret
control:
 ld keys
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
 inc probe
 ld probe
 bne limit,scan
 mov #0,acc
 ret
busy:
 mov #1,acc
 ret

; Move each excavated pixel from its source to a random open column at the
; top of the screen, then let it fall to the first support.
dig:
 ld xx
 st nx
 ld yy
 st ny
dig_pick_column:
 callf random
 and #63
 st col
 ld col
 sub #48
 bp psw,7,dig_scan_column
 br dig_pick_column
dig_scan_column:
 mov #48,j
dig_scan_top:
 ld col
 st xx
 mov #0,yy
 callf readbit
 bz dig_drop
 inc col
 ld col
 bne #48,dig_scan_next
 mov #0,col
dig_scan_next:
 dbnz j,dig_scan_top
 ; A full top row needs the sparsest column to collapse before retrying.
 callf collapse_sparse
 mov #0,acc
 ret
dig_drop:
 ld col
 st xx
 mov #0,yy
dig_fall:
 inc yy
 ld yy
 be #32,dig_land
 callf readbit
 bz dig_fall
dig_land:
 dec yy
 ; Do not put a grain on another ant, this ant, or the source pixel.
 callf occupied
 bnz dig_pick_column
 ld xx
 st i
 ld yy
 st j
 callf tail
 ld xx
 bne i,dig_check_head
 ld yy
 be j,dig_pick_column
dig_check_head:
 ld i
 st xx
 ld j
 st yy
 ld xx
 bne hx,dig_place_grain
 ld yy
 be hy,dig_pick_column
 ld nx
 bne i,dig_place_grain
 ld ny
 be j,dig_pick_column
dig_place_grain:
 ld i
 st xx
 ld j
 st yy
 callf flip
 ld nx
 st xx
 ld ny
 st yy
 callf flip
 mov #1,acc
 ret

; Rebuild the surface from the lowest of all columns' topmost soil cells.
; Empty columns do not contribute. Bottom-edge-only columns are ignored so
; a lone floor pixel cannot pull the shared ground down to row 31.
; Called after each completed moving collapse sweep and when loading a farm.
ground_recalc:
 mov #0,copy
 mov #0,sxcompare
 mov #0,col
ground_column:
 ld col
 st xx
 mov #0,yy
ground_row:
 callf readbit
 bnz ground_found
 inc yy
 ld yy
 bne #32,ground_row
 br ground_next_column
ground_found:
 ld yy
 be #31,ground_next_column
 mov #1,sxcompare
 ld copy
 sub yy
 bp psw,7,ground_new_low
 br ground_next_column
ground_new_low:
 ld yy
 st copy
ground_next_column:
 inc col
 ld col
 bne #48,ground_column
 ld sxcompare
 bz ground_recalc_done
 ld copy
 be #31,ground_recalc_done
 mov #0,psw
 st ground
 mov #2,psw
ground_recalc_done:
 ret

ground_get:
 mov #0,psw
 ld ground
 mov #2,psw
 ret

; Run one full-width surface pass every 48 normal colony ticks.
surface_tick:
 mov #0,psw
 inc surfaceclock
 ld surfaceclock
 be #48,surface_tick_due
 mov #2,psw
 ret
surface_tick_due:
 mov #0,surfaceclock
 mov #2,psw
 ld tick
 and #1
 st side
 callf surface_smooth
 ret

; Visit each column's exposed topmost soil once. Prefer vertical settling,
; then roll one cell toward the already-visited side so a grain cannot move
; twice during the same pass. Alternate scan direction with the colony tick.
surface_smooth:
 mov #0,moved
surface_scan_again:
 ld side
 bnz surface_scan_right_start
 mov #0,col
surface_scan_left:
 callf surface_column
 inc col
 ld col
 bne #48,surface_scan_left
 br surface_scan_done
surface_scan_right_start:
 mov #47,col
surface_scan_right:
 callf surface_column
 ld col
 bz surface_scan_done
 dec col
 br surface_scan_right
surface_scan_done:
 ld moved
 bz surface_smooth_done
 callf ground_recalc
 ld side
 xor #1
 st side
 mov #0,moved
 br surface_scan_again
surface_smooth_done:
 mov #0,moved
 ret

surface_column:
 ld col
 st xx
 mov #0,yy
surface_find_top:
 callf readbit
 bnz surface_top_found
 inc yy
 ld yy
 bne #32,surface_find_top
 ret
surface_top_found:
 ld col
 st i
 ld yy
 st j
 inc yy
 ld yy
 be #32,surface_column_done
 ld i
 st xx
 callf readbit
 bz surface_vertical
 ; A left-to-right scan may roll left; right-to-left may roll right.
 ld side
 bnz surface_try_right
 ld i
 bz surface_column_done
 st xx
 dec xx
 br surface_try_diagonal
surface_try_right:
 ld i
 be #47,surface_column_done
 st xx
 inc xx
surface_try_diagonal:
 callf readbit
 bnz surface_column_done
 br surface_move
surface_vertical:
 ld i
 st xx
surface_move:
 ; ptr=255 makes occupied() check every live ant record.
 mov #255,ptr
 callf occupied
 st tmp
 ld limit
 st ptr
 ld tmp
 bnz surface_column_done
 callf flip
 ld i
 st xx
 ld j
 st yy
 callf flip
 mov #1,moved
surface_column_done:
 ret

; Choose the column with the most empty cells below ground and start the
; cave-in there at maximum depth.
collapse_sparse:
 mov #255,entrycol
 mov #0,col
 mov #0,cx
 mov #0,copy
 mov #0,moved
sparse_center_column:
 mov #0,i
 mov #10,yy
 mov #22,j
sparse_center_count:
 ld col
 st xx
 callf readbit
 bnz sparse_center_soil
 inc i
sparse_center_soil:
 inc yy
 dbnz j,sparse_center_count
 ld moved
 bz sparse_center_best
 ld copy
 sub i
 bp psw,7,sparse_center_best
 br sparse_center_next
sparse_center_best:
 ld col
 st cx
 ld i
 st copy
 mov #1,moved
sparse_center_next:
 inc col
 ld col
 bne #48,sparse_center_column
 ld moved
 bz sparse_no_candidate
 mov #31,cy
 ; Defer sweep initialization to checkend, after the ant caller unwinds.
 mov #1,mode
 ret
sparse_no_candidate:
 mov #0,acc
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

; Digging uses radius and side for soil-fall calculations. Preserve the ant's
; own tail vector and fractional step phase across every ant-triggered dig.
dig_preserve:
 ; Each ant may excavate once every four colony ticks. Open movement remains
 ; available each tick, and ant slots are staggered across the four phases.
 ld moved
 bnz dig_preserve_skip
 callf dig_ready
 bz dig_preserve_skip
 ld radius
 st sxcompare
 ld side
 st edge
 callf dig
 st byteval
 bz dig_preserve_restore
 mov #1,moved
dig_preserve_restore:
 ld sxcompare
 st radius
 ld edge
 st side
 ld byteval
 ret
dig_preserve_skip:
 ; Distinguish a scheduled wait from a failed soil drop. Callers must hold
 ; position without treating the wait as a blocked/rebound step.
 mov #2,acc
 ret

dig_ready:
 ld ptr
 and #12
 clr1 psw,7
 rorc
 clr1 psw,7
 rorc
 and #3
 st tmp
 ld tick
 and #3
 bne tmp,dig_not_ready
 mov #1,acc
 ret
dig_not_ready:
 mov #0,acc
 ret

; Target byte is x-sector in the high nibble and y-sector in the low.
; dir is brain mode: 0 needs a target, 1 follows tunnels, 2 digs.
targetbrain:
 mov #0,remaining
 ld ptr
 add #3
 st probe
 ld @r1
 st byteval
 ld byteval
 bne #$ff,target_decode
target_choose:
 callf random
 and #15
 st sx
 callf random
 and #15
 st sy
 ld sx
 clr1 psw,7
 rolc
 clr1 psw,7
 rolc
 clr1 psw,7
 rolc
 clr1 psw,7
 rolc
 st byteval
 ld byteval
 or sy
 st byteval
 ld ptr
 add #3
 st probe
 ld byteval
 st @r1
 mov #0,dir
 br target_decode
target_decode:
 ; Convert the X nibble into its sector center and find the wrapped dx.
 ld byteval
 and #240
 clr1 psw,7
 rorc
 clr1 psw,7
 rorc
 clr1 psw,7
 rorc
 clr1 psw,7
 rorc
 st sx
 ld sx
 add sx
 add sx
 add #1
 sub hx
 st sx
 ld sx
 bp acc,7,target_dx_negative
 ld sx
 sub #25
 bp psw,7,target_dx_abs
 ld sx
 sub #48
 st sx
 br target_dx_abs
target_dx_negative:
 ld sx
 xor #255
 inc acc
 st sxcompare
 ld sxcompare
 sub #25
 bp psw,7,target_dx_abs
 mov #48,acc
 sub sxcompare
 st sx
target_dx_abs:
 ld sx
 st sxcompare
 bp acc,7,target_dx_negabs
 br target_dy
target_dx_negabs:
 xor #255
 inc acc
 st sxcompare
target_dy:
 ; Keep autonomous targets spread through the normal farm depth. A single
 ; deep surface notch must not pin every worker to the bottom rows.
 ld byteval
 and #15
 st sy
 ld sy
 add sy
 add #10
 sub #32
 bp psw,7,target_y_in_range
 mov #31,acc
 br target_y_ready
target_y_in_range:
 ld sy
 add sy
 add #10
target_y_ready:
 sub hy
 st sy
 ld sy
 st tmp
 bp acc,7,target_dy_negabs
 br target_reach
target_dy_negabs:
 ld sy
 xor #255
 inc acc
 st tmp
target_reach:
 ld sxcompare
 sub #2
 bp psw,7,target_check_y
 br target_bearing
target_check_y:
 ld tmp
 sub #2
 bn psw,7,target_bearing
 ld remaining
 bnz target_reselect_far
 jmpf target_arrived
target_reselect_far:
 ; A replacement target must be far enough away to make the ant leave.
 mov #0,dir
 mov #$ff,byteval
 ld ptr
 add #3
 st probe
 ld byteval
 st @r1
 mov #1,remaining
 jmpf target_choose
target_bearing:
 ; Axial targets keep the exact cardinal bearing.
 ld tmp
 bz target_horizontal
 ld sxcompare
 bz target_vertical
 ; Choose the nearest compass quadrant and its 22.5-degree neighbor.
 ld sx
 bp acc,7,target_left
 ld sy
 bp acc,7,target_up_right
 ld sxcompare
 bne tmp,target_dr_unequal
 mov #2,heading
 ret
target_dr_unequal:
 ld sxcompare
 sub tmp
 bp psw,7,target_dr_y
 mov #1,heading
 ret
target_dr_y:
 mov #3,heading
 ret
target_up_right:
 ld sxcompare
 bne tmp,target_ur_unequal
 mov #14,heading
 ret
target_ur_unequal:
 ld sxcompare
 sub tmp
 bp psw,7,target_ur_y
 mov #15,heading
 ret
target_ur_y:
 mov #13,heading
 ret
target_left:
 ld sy
 bp acc,7,target_up_left
 ld sxcompare
 bne tmp,target_dl_unequal
 mov #6,heading
 ret
target_dl_unequal:
 ld sxcompare
 sub tmp
 bp psw,7,target_dl_y
 mov #7,heading
 ret
target_dl_y:
 mov #5,heading
 ret
target_up_left:
 ld sxcompare
 bne tmp,target_ul_unequal
 mov #10,heading
 ret
target_ul_unequal:
 ld sxcompare
 sub tmp
 bp psw,7,target_ul_y
 mov #9,heading
 ret
target_ul_y:
 mov #11,heading
 ret
target_horizontal:
 ld sx
 bp acc,7,target_horizontal_left
 mov #0,heading
 ret
target_horizontal_left:
 mov #8,heading
 ret
target_vertical:
 ld sy
 bp acc,7,target_vertical_up
 mov #4,heading
 ret
target_vertical_up:
 mov #12,heading
 ret
target_arrived:
 ; Clear a 3 by 2 rectangle centered on the worker, skipping open cells.
 mov #2,attempt
 mov #255,sy
 mov #0,buried
target_chamber_row:
 ld hy
 add sy
 st yy
 mov #255,sx
 mov #3,width
target_chamber_col:
 ld hx
 add sx
 st xx
 callf inside
 bz target_chamber_next
 callf readbit
 bz target_chamber_next
 mov #1,buried
 callf dig_preserve
 bnz target_chamber_done
 ld mode
 bnz target_chamber_done
target_chamber_next:
 inc sx
 dbnz width,target_chamber_col
 inc sy
 dbnz attempt,target_chamber_row
target_clear:
 ld buried
 bnz target_chamber_done
 ; Choose a fresh target immediately after reaching the old one.
 mov #0,dir
 mov #$ff,byteval
 ld ptr
 add #3
 st probe
 ld byteval
 st @r1
 mov #1,remaining
 jmpf target_choose
target_chamber_done:
 mov #2,moved
 ret


; Follow an open axis step toward the target when possible. If neither axis
; has an open next cell, retain the direct bearing and let advance dig.
axisroute:
 ld heading
 st byteval
 ld radius
 st width
 ld side
 st remaining
 ld tmp
 st row
 ld sx
 bp acc,7,axis_x_left
 mov #0,attempt
 br axis_y_heading
axis_x_left:
 mov #8,attempt
axis_y_heading:
 ld sy
 bp acc,7,axis_y_up
 mov #4,col
 br axis_test_x
axis_y_up:
 mov #12,col
axis_test_x:
 ld sxcompare
 bz axis_test_y
 ld attempt
 st heading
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
 bz axis_test_y
 callf occupied
 bnz axis_test_y
 callf readbit
 bnz axis_test_y
 br axisroute_success
axis_test_y:
 ld row
 bz axisroute_blocked
 ld col
 st heading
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
 bz axisroute_blocked
 callf occupied
 bnz axisroute_blocked
 callf readbit
 bnz axisroute_blocked
 br axisroute_success
axisroute_blocked:
 ld byteval
 st heading
axisroute_success:
 ld width
 st radius
 ld remaining
 st side
 ret

advance:
 mov #0,moved
 ld ptr
 bne sel,advance_autonomous
 ; A selected worker belongs to the controller until deselection/timeout.
 ; Bypass target selection, chamber digging and autonomous routing entirely.
 ld keys
 and #15
 add #64
 ldc
 be #16,controlled_no_direction
 st heading
 jmpf travel
controlled_no_direction:
 bp keys,4,controlled_forward
 ret
controlled_forward:
 ; A alone uses this worker's stored body direction, not another ant's heading.
 ld radius
 add radius
 st heading
 jmpf travel
advance_autonomous:
 callf head
 callf readbit
 st buried
 bz looktail
 callf dig_preserve
 be #2,stuck
 bzo stuck
looktail:
 callf tail
 callf readbit
 or buried
 st buried
 callf targetbrain
 ld moved
 be #2,stuck
 callf axisroute
travel:
 ld heading
 and #15
 st heading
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
 callf occupied
 bnz rebound
 callf readbit
 bz step
 callf dig_preserve
 be #2,stuck
 bz rebound
 br step
step:
 ld xx
 st hx
 ld yy
 st hy
stuck:
 ret
rebound:
 ld width
 st radius
 ld remaining
 st side
 ld ptr
 be sel,rebound_selected
 mov #0,dir
 mov #$ff,byteval
 ld ptr
 add #3
 st probe
 ld byteval
 st @r1
 br stuck
rebound_selected:
 br stuck

; Probe around a random worker. 4x4 vacancy starts a cave-in.
; Otherwise a 3x3 room may hatch a new worker.
habitat:
 ld tick
 and #3
 bz habitat_check
 ret
habitat_check:
 callf choose
 callf unpack
 ld hx
 st cx
 ld hy
 st cy
 ; Any fully open wrapped 4x4 habitat starts a cave-in immediately.
 callf room4
 bz birth
 ; sand decrements its row counter before processing; this puts the boundary
 ; one row below the 4x4 area's lowest empty pixel.
 ld cy
 add #3
 st cy
 mov #1,mode
 mov #0,moved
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
 inc ptr
 inc ptr
 inc ptr
 mov #$ff,byteval
 ld byteval
 st @r0
 inc limit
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
room4:
 mov #4,i
 mov #4,attempt
 ld cy
 sub #1
 st yy
room4row:
 mov #4,j
 ld cx
 sub #1
 st xx
room4col:
 callf inside
 bz blocked
 callf readbit
 bnz blocked
 inc xx
 dbnz j,room4col
 inc yy
 dbnz i,room4row
 mov #1,acc
 ret

; Exclusive avalanche. cy is the fixed cone floor; moved is the deepest
; changed destination + 1. Later sweeps skip the unchanged lower suffix.
sandreset:
 ld cy
 st row
 ld moved
 bz sandreset_ready
 sub row
 bn psw,7,sandreset_ready
 ld moved
 st row
sandreset_ready:
 mov #0,moved
 ret
sand:
 dec row
 ; A bottom-edge 4x4 room can set the exclusive floor to 32. Row 31
 ; has no destination: LCD address(32) aliases sky row 0, so skip it.
 ld row
 bne #31,sand_onscreen
 jmpf sand_rowend
sand_onscreen:
 ld cy
 sub row
 st radius
 add radius
 add #1
 st width
 sub #48
 bp psw,7,sand_width_ready
 mov #48,width
sand_width_ready:
 ld cx
 sub radius
 st xx
 callf wrapx
 ld xx
 st leftedge
 ; Cache both LCD rows; address handles the bank seam at row 16.
 mov #0,xx
 ld row
 st yy
 callf address
 mov #sandsrc,probe
 callf sand_load_six
 ld sandsrc
 or sandsrc+1
 or sandsrc+2
 or sandsrc+3
 or sandsrc+4
 or sandsrc+5
 bnz sand_source_nonempty
 jmpf sand_rowend
sand_source_nonempty:
 inc yy
 callf address
 mov #sanddst,probe
 callf sand_load_six
 ld sanddst
 and sanddst+1
 and sanddst+2
 and sanddst+3
 and sanddst+4
 and sanddst+5
 xor #255
 bnz sand_destination_open
 jmpf sand_rowend
sand_destination_open:
 mov #sandmask,probe
 mov #6,j
sand_clear_masks:
 mov #0,@r1
 inc probe
 dbnz j,sand_clear_masks
 ; The destination cone is one pixel narrower on either side.
 ld radius
 dec acc
 st radius
 add radius
 add #1
 st remaining
 sub #48
 bp psw,7,sand_mask_width_ready
 mov #48,remaining
sand_mask_width_ready:
 ld cx
 sub radius
 st xx
 callf wrapx
sand_mask_bit:
 ; yy currently names the destination row, so sand_address returns sanddst.
 callf sand_address
 ld probe
 add #6
 st probe
 ld mask
 or @r1
 st @r1
 inc xx
 callf wrapx
 dbnz remaining,sand_mask_bit
 ; Eight straight falls per byte: src & ~dst & destination cone.
 mov #0,i
sand_vertical:
 ld i
 add #sanddst
 st probe
 ld @r1
 xor #255
 st tmp
 ld i
 add #sandmask
 st probe
 ld @r1
 and tmp
 st tmp
 ld i
 add #sandsrc
 st probe
 ld @r1
 and tmp
 st byteval
 bz sand_vertical_next
 xor @r1
 st @r1
 ld probe
 add #6
 st probe
 ld byteval
 or @r1
 st @r1
 callf sand_changed
sand_vertical_next:
 inc i
 ld i
 bne #6,sand_vertical
 ld leftedge
 st col
 ld width
 st remaining
sandcol:
 ld row
 st yy
 ld col
 st xx
 callf sand_read
 bz onward
 inc yy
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
 ld mask
 or @r1
 st @r1
 ld col
 st xx
 ld row
 st yy
 callf sand_address
 ld mask
 xor @r1
 st @r1
 callf sand_changed
onward:
 inc col
 ld col
 bne #48,sand_next_column
 mov #0,col
sand_next_column:
 dbnz remaining,sandcol
 ; Commit twelve bytes rather than addressing and flipping individual pixels.
 mov #0,xx
 ld row
 st yy
 callf address
 mov #sandsrc,probe
 callf sand_store_six
 inc yy
 callf address
 mov #sanddst,probe
 callf sand_store_six
sand_rowend:
 ld row
 bnz still
 ld moved
 bz settled
 callf ground_recalc
 jmpf sandreset
settled:
 mov #0,mode
still:
 ret
sand_changed:
 ld moved
 bnz sand_changed_done
 ld row
 add #2
 st moved
sand_changed_done:
 ret
sand_load_six:
 mov #6,j
sand_load_byte:
 ld @r2
 st @r1
 inc lcd
 inc probe
 dbnz j,sand_load_byte
 ret
sand_store_six:
 mov #6,j
sand_store_byte:
 ld @r1
 st @r2
 inc lcd
 inc probe
 dbnz j,sand_store_byte
 ret
; Cached bit address: yy is row or row+1, xx wraps at the horizontal seam.
sand_address:
 callf wrapx
 ld xx
 ror
 ror
 ror
 and #7
 add #sandsrc
 st probe
 ld yy
 be row,sand_source_address
 ld probe
 add #6
 st probe
sand_source_address:
 ld xx
 and #7
 add #16
 ldc
 st mask
 ret
sand_read:
 callf sand_address
 and @r1
 ret
landing:
 ; Cached destination cone mask replaces repeated distance calculations.
 callf sand_address
 ld probe
 add #6
 st probe
 ld mask
 and @r1
 bz wall
 ld probe
 sub #6
 st probe
 ld mask
 and @r1
 ret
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
.org $3200
status_empty:
.byte $0e,$ac,$ea,$08,$ea,$4a,$0c,$ec,$44,$08,$a8,$44,$0e,$a8,$44
.byte $00
status_saved:
.byte $06,$4a,$ec,$08,$aa,$8a,$04,$ea,$ca,$02,$aa,$8a,$0c,$a4,$ec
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
