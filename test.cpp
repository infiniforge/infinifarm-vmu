#include <initializer_list>
// Headless test of the assembled VMS in VeMUlator, no ROM patches.
#include <cstdio>
#include <cassert>
#include "vmu.h"
int main(){
 unsigned char rom[65536]; auto f=fopen("colony.vms","rb"); assert(f);
 int n=fread(rom,1,sizeof rom,f); fclose(f);
 uint16_t fb[1536]={}; VMU v(fb);
 v.flash->loadROM(rom,n,1,"colony.vms",false); v.startCPU();
 auto m=v.ram->getData()+512;
 int last=0, frames=0, peak=0, cave=0, oldmode=0, oldtick=0;
 int oldrow=0, oldcy=0, slideframes=0;
 bool previousSoil[1536]={};
 int buried=0, escaped=0, previous=0, limited=0, recycled=0, spill=0;
 int dx[]={1,1,0,-1,-1,-1,0,1}, dy[]={0,1,1,1,0,-1,-1,-1};
 for(int k=0;k<250000000 && frames<12000;k++){
  v.runCycle();
  if(last==m[38])continue;
  last=m[38]; frames++;
  int count=(m[11]-64)/3;
  assert(count>=1 && count<=32);
  if(count>peak)peak=count;
  if(m[19])limited++;
  if(oldmode)assert(m[18]==oldtick);
  if(!oldmode && m[37])cave++;
  if(oldmode){
   slideframes++;
   assert(oldrow>=1 && oldrow<=oldcy);
   if(oldrow>1){assert(m[37] && m[24]==oldrow-1);}
   else if(m[37])assert(m[24]==oldcy);
   else assert(m[24]==0);
  }
  v.video->drawFrame(fb);
  bool taken[1536]={};
  auto toggle=[&](int x,int y){
   x=(x+48)%48; if(y>=0&&y<32)fb[x+y*48]^=65535;
  };
  for(int a=64;a<m[11];a+=3){
   int x=m[a]&63,y=m[a+1]&31;
   int d=(m[a+2]>>1)&7;
   if(m[14]==a){
    for(int z=-1;z<=1;z++)for(int side:{-2,2}){
     toggle(x+side,y+z);toggle(x+z,y+side);
    }
   }
   for(int j=0;j<2;j++){
    assert(x>=0&&x<48&&y>=0&&y<32);
    assert(!taken[x+y*48]);taken[x+y*48]=true;
    toggle(x,y);x=(x-dx[d]+48)%48;y-=dy[d];
   }
  }
  int soil=0, under=0;
  for(int j=0;j<1536;j++)if(!fb[j]){soil++;under+=taken[j];}
  if(oldmode){
   for(int y=0;y<32;y++)if(y!=oldrow-1 && y!=oldrow)
    for(int x=0;x<48;x++)assert(previousSoil[y*48+x]==(!fb[y*48+x]));
  }
  for(int j=0;j<1536;j++)previousSoil[j]=!fb[j];
  oldmode=m[37];oldtick=m[18];oldrow=m[24];oldcy=m[21];
  recycled+=(m[41]-spill)&255;spill=m[41];
  if(soil!=1233){printf("frame %d soil %d recycled %d\n",frames,soil,recycled);return 1;}
  if(!m[37] && under)buried++;
  if(!m[37] && previous && !under)escaped++;
  previous=under;
  if(frames==2)v.ram->writeByte_RAW(P3,0xef);
  if(frames==3){assert(m[14]);v.ram->writeByte_RAW(P3,0xff);}
  if(frames==4)v.ram->writeByte_RAW(P3,0xe7);
  if(frames==5){assert((m[65]>>5)==0);v.ram->writeByte_RAW(P3,0xff);}
  if(frames==6)v.ram->writeByte_RAW(P3,0xdf);
  if(frames==7){assert(!m[14]);v.ram->writeByte_RAW(P3,0xff);}
 }
 printf("%d frames, peak %d, caves %d, buried frames %d, recoveries %d, throttled %d, recycled %d\n",frames,peak,cave,buried,escaped,limited,recycled);
 printf("%d one-row slide frames\n",slideframes);
 assert(frames==12000 && peak>1 && cave && slideframes && buried && escaped);
}
