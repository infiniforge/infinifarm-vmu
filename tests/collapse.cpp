#include "vmu.h"
#include <array>
#include <cassert>
#include <cstdio>
#include <cstdlib>
#include <random>
using Map = std::array<unsigned char, 1536>;
int dist(int x, int c) {
  int d = abs(x - c);
  return d < 24 ? d : 48 - d;
}
void writeMap(VMU &v, const Map &m) {
  for (int y = 0; y < 32; y++)
    for (int b = 0; b < 6; b++) {
      int z = 0;
      for (int k = 0; k < 8; k++)
        z |= m[y * 48 + b * 8 + k] << (7 - k);
      v.ram->writeByte_RAW(XBNK, y / 16);
      v.ram->writeByte(0x180 + (y % 16) / 2 * 16 + (y % 2) * 6 + b, z);
    }
}
Map readMap(VMU &v) {
  Map m{};
  for (int y = 0; y < 32; y++)
    for (int x = 0; x < 48; x++)
      m[y * 48 + x] =
          (v.ram->readByteXRAM(0x180 + (y % 16) / 2 * 16 + (y % 2) * 6 + x / 8,
                               y / 16) >>
           (7 - x % 8)) &
          1;
  return m;
}
int main(int argc, char **argv) {
  assert(argc == 2);
  unsigned char rom[65536];
  FILE *f = fopen(argv[1], "rb");
  assert(f);
  int n = fread(rom, 1, sizeof rom, f);
  fclose(f);
  uint16_t fb[1536]{};
  VMU v(fb);
  v.flash->loadROM(rom, n, 1, "collapse-test", false);
  v.startCPU();
  for (int i = 0; i < 100; i++)
    v.cpu->processInstruction(false);
  auto m = v.ram->getData() + 512;
  std::mt19937 rng(731);
  long long instructions = 0, cycles = 0;
  int rows = 0, shrinks = 0;
  for (int test = 0; test < 550; test++) {
    Map map{};
    int floor = 1 + rng() % 31, center = rng() % 48;
    for (auto &b : map)
      b = (rng() % 100) < (unsigned)(test % 5 * 20);
    if (test % 5 == 0)
      for (int y = 0; y < floor; y++)
        for (int x = 0; x < 48; x++)
          map[y * 48 + x] = (rng() % 2);
    // A room ending at row 31 starts with exclusive floor 32. That first
    // source row must not address destination row 32 (which aliases row 0).
    if (test >= 500 && test < 548) {
      floor = 32;
      center = test - 500;
      if (test == 500) {
        map.fill(0);
        map[31 * 48 + center] = 1;
      }
    }
    if (test == 548) {
      // Full top: target-arrival excavation fails, then its ant caller
      // overwrites moved with the ordinary chamber-complete value 2.
      map.fill(1);
      map[16 * 48 + 23] = map[16 * 48 + 24] = 0;
      for (int y = 20; y <= 30; y++)
        map[y * 48 + 30] = 0;
    } else if (test == 549) {
      map.fill(1);
      for (int y = 15; y <= 18; y++)
        for (int x = 23; x <= 26; x++)
          map[y * 48 + x] = 0;
    }
    writeMap(v, map);
    m[21] = floor;
    m[20] = center;
    m[24] = floor;
    m[26] = 0;
    m[22] = center;
    m[43] = 1;
    m[37] = 1;
    m[12] = 37;
    m[13] = 171;
    if (test >= 548) {
      m[11] = 68;
      m[64] = 24;
      m[65] = 16;
      m[66] = 0;
      m[67] = 0x83; // Nearby target (25,16), causing chamber excavation.
      m[18] = m[14] = m[16] = m[19] = m[37] = 0;
      m[60] = test == 548 ? 3 : 4;
      int ins = 0;
      while (m[60] != 1) {
        v.cpu->processInstruction(false);
        assert(++ins < 100000);
      }
      assert(m[37] == 1);
      assert(m[21] == (test == 548 ? 31 : 19));
      assert(m[24] == m[21]);
      assert(m[26] == 0);
      assert(readMap(v) == map);
      floor = m[21];
      center = m[20];
    }
    int steps = 0;
    while (m[37]) {
      int oldrow = m[24], source = oldrow - 1;
      Map before = readMap(v);
      m[60] = 2;
      int ins = 0;
      while (m[60] != 1) {
        cycles += v.cpu->processInstruction(false);
        ins++;
        assert(ins < 100000);
      }
      instructions += ins;
      rows++;
      Map after = readMap(v);
      int count0 = 0, count1 = 0;
      for (int y = 0; y < 32; y++)
        for (int x = 0; x < 48; x++) {
          int i = y * 48 + x;
          count0 += before[i];
          count1 += after[i];
          if (before[i] != after[i]) {
            assert(y == source || y == source + 1);
            assert(dist(x, center) <= floor - y);
            if (y == source)
              assert(before[i] && !after[i]);
            else
              assert(!before[i] && after[i]);
          }
        }
      assert(count0 == count1);
      if (source == 31)
        assert(before == after);
      if (source > 0) {
        assert(m[24] == source);
      } else if (m[37]) {
        assert(m[24] >= 1 && m[24] <= floor);
        if (m[24] < floor)
          shrinks++;
      }
      assert(++steps < 1100);
    }
    // Every grain in the cone has no legal free destination when complete.
    Map final = readMap(v);
    for (int y = 0; y < floor && y < 31; y++)
      for (int x = 0; x < 48; x++)
        if (final[y * 48 + x] && dist(x, center) <= floor - y)
          for (int d = -1; d <= 1; d++) {
            int nx = (x + d + 48) % 48;
            if (dist(nx, center) <= floor - y - 1)
              assert(final[(y + 1) * 48 + nx]);
          }
  }
  auto setGround = [&](unsigned char value) {
    m[61] = value;
    m[60] = 9;
    int ins = 0;
    while (m[60] != 1) {
      v.cpu->processInstruction(false);
      assert(++ins < 100000);
    }
  };
  auto scanGround = [&]() {
    m[60] = 8;
    int ins = 0;
    while (m[60] != 1) {
      v.cpu->processInstruction(false);
      assert(++ins < 100000);
    }
    return m[63];
  };
  Map surface{};
  setGround(17);
  for (int x = 0; x < 48; x++)
    surface[10 * 48 + x] = 1;
  // The shared level is the lowest point among the columns' topmost soil.
  for (int y = 10; y < 20; y++)
    surface[y * 48 + 5] = 0;
  surface[20 * 48 + 5] = 1;
  for (int y = 10; y < 15; y++)
    surface[y * 48 + 6] = 0;
  surface[15 * 48 + 6] = 1;
  for (int y = 0; y < 32; y++)
    surface[y * 48 + 7] = 0; // Empty columns do not affect the result.
  writeMap(v, surface);
  setGround(17);
  int groundValue = scanGround();
  if (groundValue != 20)
    std::fprintf(stderr, "ground scan expected 20, got %d\n", groundValue);
  assert(groundValue == 20);
  // Rising surface: every nonempty column's first soil is at row 10.
  for (int y = 0; y < 32; y++)
    surface[y * 48 + 5] = 0;
  surface[10 * 48 + 5] = 1;
  surface[10 * 48 + 6] = 1;
  writeMap(v, surface);
  assert(scanGround() == 10);
  // Falling surface and empty columns: use the deepest topmost point.
  for (int y = 10; y < 19; y++)
    surface[y * 48 + 5] = 0;
  surface[19 * 48 + 5] = 1;
  writeMap(v, surface);
  assert(scanGround() == 19);
  // Entirely empty terrain retains the previous level.
  surface.fill(0);
  writeMap(v, surface);
  setGround(17);
  assert(scanGround() == 17);
  // A bottom-only column cannot pull a valid surface down to row 31.
  surface[31 * 48 + 47] = 1;
  for (int x = 0; x < 48; x++)
    surface[10 * 48 + x] = 1;
  writeMap(v, surface);
  assert(scanGround() == 10);
  printf("Ground regressions passed: rising/falling profile, empty columns, "
         "empty world and bottom-only shaft floor.\n");
  printf("550 collapses: %d rows, %d shortened passes, %lld instructions, %lld "
         "CPU cycles\n",
         rows, shrinks, instructions, cycles);
}
