#include "vmu.h"
#include <cassert>
#include <cstdio>
#include <cstring>

int main(int argc, char **argv) {
  assert(argc == 2);
  unsigned char rom[65536];
  auto file = fopen(argv[1], "rb");
  assert(file);
  int length = fread(rom, 1, sizeof rom, file);
  fclose(file);
  uint16_t framebuffer[1536]{};
  VMU v(framebuffer);
  v.flash->loadROM(rom, length, 1, "controller-test", false);
  v.startCPU();
  for (int i = 0; i < 100; ++i)
    v.cpu->processInstruction(false);
  auto m = v.ram->getData() + 512;
  auto reset = [&]() {
    memset(m, 0, 256);
    m[11] = 68;
    m[14] = 64;
    m[15] = 100;
    m[12] = 37;
    m[13] = 171;
    m[64] = 24;
    m[65] = 16;
    m[67] = 0xc3; // Autonomous target (37,16).
    v.ram->writeByte_RAW(P3, 255);
    for (int bank = 0; bank < 2; bank++) {
      v.ram->writeByte_RAW(XBNK, bank);
      for (int address = 0x180; address < 0x1fc; address++)
        v.ram->writeByte(address, 0);
    }
  };
  auto invoke = [&](int command) {
    m[60] = command;
    int instructions = 0;
    while (m[60] != 1) {
      v.cpu->processInstruction(false);
      assert(++instructions < 100000);
    }
  };
  auto seed = [&]() { return m[12] | (m[13] << 8); };

  // With no input, selection holds position and does not excavate a nearby
  // target chamber or change the saved target, even if its head is buried.
  reset();
  m[67] = 0x83;
  v.ram->writeByte_RAW(XBNK, 1);
  v.ram->writeByte(0x183, 0x80); // Soil at the selected worker's head (24,16).
  for (int i = 0; i < 16; ++i) {
    invoke(5);
    assert(m[64] == 24 && m[65] == 16 && m[66] == 0 && m[67] == 0x83);
    assert(v.ram->readByteXRAM(0x183, 1) == 0x80);
  }
  // Every D-pad direction overrides the target, including on its arrival cell.
  int keys[] = {1, 2, 4, 8, 5, 9, 6, 10};
  int dx[] = {0, 0, -1, 1, -1, 1, -1, 1};
  int dy[] = {-1, 1, 0, 0, -1, -1, 1, 1};
  for (int i = 0; i < 8; ++i) {
    reset();
    m[67] = 0x83;
    m[16] = keys[i];
    invoke(5);
    assert(m[64] == 24 + dx[i] && m[65] == 16 + dy[i]);
    assert(m[67] == 0x83);
  }
  // A alone advances along this worker's own stored body vector.
  reset();
  m[16] = 16;
  m[66] = 4; // Down-facing worker.
  m[33] = 8; // Stale heading from another worker must be ignored.
  invoke(5);
  assert(m[64] == 24 && m[65] == 17);
  // Deselecting restores the autonomous target route.
  reset();
  m[14] = 0;
  invoke(5);
  assert(m[64] == 25 && m[65] == 16);

  // A press and every held frame update the seed, even without new edges.
  reset();
  m[18] = 7;
  m[38] = 11;
  v.ram->writeByte_RAW(P3, 255 ^ 8);
  for (int i = 0; i < 16; ++i) {
    int previous = seed();
    invoke(6);
    assert(seed() != previous);
    assert(m[16] == 8 && m[17] == 8);
    assert(m[45] == (i == 0 ? 8 : 0));
    ++m[18];
    ++m[38];
  }
  // Slide sampling updates RNG without steering workers or changing slide
  // state.
  m[37] = 1;
  m[24] = 15;
  int previous = seed();
  invoke(7);
  assert(seed() != previous && m[64] == 24 && m[65] == 16);
  assert(m[37] == 1 && m[24] == 15);
  // Releasing the controls leaves the seed untouched when sampling idle input.
  v.ram->writeByte_RAW(P3, 255);
  previous = seed();
  invoke(7);
  assert(seed() == previous && m[16] == 0 && m[17] == 0);
  // Selection still expires after its existing idle timeout.
  reset();
  m[15] = 1;
  invoke(6);
  assert(m[14] == 0);
  puts("Controller checks passed: idle hold, 8 directions, A facing, autonomy, "
       "held-input RNG, slides, release, timeout.");
}
