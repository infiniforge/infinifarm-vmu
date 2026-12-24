#include "vmu.h"
#include <array>
#include <cassert>
#include <cstdio>
#include <algorithm>
#include <vector>

using Ants = std::array<unsigned char, 84>;
using Terrain = std::array<unsigned char, 192>;
const std::array<int, 18> fields{{11,12,13,18,19,14,37,38,41,24,43,22,26,20,21,23,15,53}};
void writeTerrain(VMU &v, const Terrain &t) {
  for (int y = 0; y < 32; ++y)
    for (int b = 0; b < 6; ++b) {
      v.ram->writeByte_RAW(XBNK, y / 16);
      v.ram->writeByte(0x180 + (y % 16) / 2 * 16 + (y % 2) * 6 + b, t[y*6+b]);
    }
}
Terrain readTerrain(VMU &v) {
  Terrain t{};
  for (int y = 0; y < 32; ++y)
    for (int b = 0; b < 6; ++b)
      t[y*6+b] = v.ram->readByteXRAM(0x180 + (y % 16) / 2 * 16 + (y % 2) * 6 + b, y / 16);
  return t;
}
struct Machine {
  uint16_t fb[1536]{};
  VMU v;
  unsigned char *m;
  Machine(const std::vector<unsigned char> &rom) : v(fb) {
    v.flash->loadROM(const_cast<unsigned char *>(rom.data()), rom.size(), 1, "snapshot-test", false);
    v.startCPU();
    m = v.ram->getData() + 512;
    for (int i = 0; i < 100; ++i) v.cpu->processInstruction(false);
    assert(m[55] == 1);
  }
  void run(int command) {
    m[55] = command;
    int n = 0;
    while (m[55] != 1 && ++n < 2000000) v.cpu->processInstruction(false);
    assert(m[55] == 1);
    assert(v.ram->readByte_RAW(PSW) == 2);
    assert(v.ram->readByte_RAW(TRL) == 0 && v.ram->readByte_RAW(TRH) == 0x30);
  }
  Ants ants() { Ants a; std::copy(m+0x40, m+0x94, a.begin()); return a; }
};
int main(int argc, char **argv) {
  assert(argc == 2);
  FILE *f = fopen(argv[1], "rb"); assert(f);
  std::vector<unsigned char> rom(65536);
  rom.resize(fread(rom.data(), 1, rom.size(), f)); fclose(f);
  Machine machine(rom);
  auto &v = machine.v; auto m = machine.m;
  int checks = 0, sequenceChecks = 0;
  for (int slot = 0; slot < 4; ++slot) {
    Ants previousAnts{};
    Terrain previousTerrain{};
    for (int revision = 0; revision < 6; ++revision) {
      std::fill(m, m+64, 0);
      m[56] = slot; m[57] = revision % 2; m[58] = 253 + revision;
      for (unsigned j = 0; j < fields.size(); ++j) m[fields[j]] = (slot*19 + revision*7 + j*3) & 255;
      m[11] = 0x94; m[14] = 0; m[37] = 0;
      for (int a = 0; a < 21; ++a) {
        m[0x40+4*a] = (a*2+slot)%48 | ((a%4)<<6);
        m[0x41+4*a] = (a+revision)%32 | ((a%8)<<5);
        m[0x42+4*a] = ((a%8)<<1) | (a%2) | ((a%3)<<4);
        m[0x43+4*a] = (a*11+slot+revision) & 255;
      }
      Ants expected = machine.ants();
      std::array<unsigned char,18> meta{};
      for (unsigned j = 0; j < fields.size(); ++j) meta[j] = m[fields[j]];
      Terrain terrain;
      for (int b = 0; b < 192; ++b) terrain[b] = (b*31 + slot*37 + revision*13) & 255;
      writeTerrain(v, terrain);
      machine.run(6); // Seed the overlays that save_slot removes while serializing.
      auto overlaid = readTerrain(v);
      machine.run(2);
      assert(machine.ants() == expected);
      assert(readTerrain(v) == overlaid);
      const int savedCopy = m[57], savedSequence = m[58];
      const int base = 0x4000 + slot*768 + savedCopy*384;
      for (int b = 0; b < 60; ++b) assert(v.flash->getByte(base+128+68+b) == expected[b]);
      for (int b = 0; b < 24; ++b) assert(v.flash->getByte(base+256+b) == expected[60+b]);
      for (int b = 0; b < 18; ++b) assert(v.flash->getByte(base+256+24+b) == meta[b]);
      m[59] = savedCopy; machine.run(4);
      assert(m[45] == 1 && machine.ants() == expected);
      // New VM instance: only flash survives the simulated power cycle.
      std::vector<unsigned char> persisted(rom.size());
      for (unsigned b = 0; b < persisted.size(); ++b) persisted[b] = v.flash->getByte(b);
      Machine reboot(persisted);
      reboot.m[56] = slot; reboot.run(3);
      if (reboot.m[45] != 1 || reboot.m[57] != savedCopy || reboot.m[58] != savedSequence)
        fprintf(stderr, "slot=%d rev=%d loaded=%d copy=%d/%d seq=%d/%d valid=%d,%d seqs=%d,%d\n", slot, revision, reboot.m[45], reboot.m[57], savedCopy, reboot.m[58], savedSequence, reboot.m[39], reboot.m[40], reboot.m[41], reboot.m[42]);
      assert(reboot.m[45] == 1 && reboot.m[57] == savedCopy && reboot.m[58] == savedSequence);
      assert(reboot.ants() == expected);
      for (unsigned j = 0; j < fields.size(); ++j) assert(reboot.m[fields[j]] == meta[j]);
      assert(readTerrain(reboot.v) == overlaid);
      // Every payload slice and trailer must be validated; a torn commit must fail.
      for (int offset : {0, 4, 127, 128, 195, 196, 255, 256, 279, 280, 297, 298, 299, 300}) {
        int old = v.flash->getByte(base+offset);
        v.flash->writeByte_RAW(base+offset, old ^ 1);
        m[59] = savedCopy; machine.run(4);
        assert(m[45] == 0 && machine.ants() == expected);
        v.flash->writeByte_RAW(base+offset, old);
      }
      if (revision) {
        // An interrupted new commit must leave the preceding copy loadable.
        int marker = v.flash->getByte(base);
        v.flash->writeByte_RAW(base, 0);
        for (unsigned b = 0; b < persisted.size(); ++b) persisted[b] = v.flash->getByte(b);
        Machine fallback(persisted);
        fallback.m[56] = slot; fallback.run(3);
        assert(fallback.m[45] == 1 && fallback.m[57] == (savedCopy ^ 1));
        assert(fallback.m[58] == ((savedSequence-1)&255));
        assert(fallback.ants() == previousAnts && readTerrain(fallback.v) == previousTerrain);
        v.flash->writeByte_RAW(base, marker);
      }
      if (slot == 0 && revision == 1) {
        // Header sequences are outside the payload checksum. Exercise the
        // actual load path with both valid copies at wrap/sign boundaries.
        const std::array<std::array<int, 2>, 14> pairs{{
          {{10,11}}, {{11,10}}, {{255,0}}, {{0,255}}, {{255,1}}, {{1,255}},
          {{0,0}}, {{255,255}}, {{0,127}}, {{0,128}}, {{0,129}},
          {{128,0}}, {{129,0}}, {{250,5}}
        }};
        for (const auto &pair : pairs) {
          for (unsigned b = 0; b < persisted.size(); ++b) persisted[b] = v.flash->getByte(b);
          persisted[0x4003] = pair[0];
          persisted[0x4183] = pair[1];
          Machine boundary(persisted);
          boundary.m[56] = slot; boundary.run(3);
          const int delta = (pair[1]-pair[0]) & 255;
          const int chosen = delta > 0 && delta < 128;
          assert(boundary.m[45] == 1 && boundary.m[57] == chosen);
          assert(boundary.m[58] == pair[chosen]);
          assert(boundary.ants() == (chosen == savedCopy ? expected : previousAnts));
          assert(readTerrain(boundary.v) == (chosen == savedCopy ? overlaid : previousTerrain));
          ++sequenceChecks;
        }
      }
      for (int failedWrite = 1; failedWrite <= 4; ++failedWrite) {
        m[57] = savedCopy; m[58] = savedSequence; m[47] = failedWrite;
        machine.run(2);
        if (m[57] != savedCopy || machine.ants() != expected)
          fprintf(stderr, "failure test slot=%d rev=%d write=%d copy=%d/%d ants=%d bhold=%d\n", slot, revision, failedWrite, m[57], savedCopy, machine.ants() == expected, m[47]);
        assert(m[57] == savedCopy && machine.ants() == expected);
        assert(readTerrain(v) == overlaid);
        for (unsigned b = 0; b < persisted.size(); ++b) persisted[b] = v.flash->getByte(b);
        Machine interrupted(persisted);
        interrupted.m[56] = slot; interrupted.run(3);
        assert(interrupted.m[45] == 1 && interrupted.m[57] == savedCopy);
        assert(interrupted.m[58] == savedSequence && interrupted.ants() == expected);
        assert(readTerrain(interrupted.v) == overlaid);
      }
      previousAnts = expected;
      previousTerrain = overlaid;
      ++checks;
    }
    auto beforeClear = machine.ants();
    machine.run(5);
    assert(machine.ants() == beforeClear);
    for (int copy = 0; copy < 2; ++copy) {
      m[59] = copy; machine.run(4); assert(m[45] == 0);
    }
    machine.run(3); assert(m[45] == 0 && machine.ants() == beforeClear);
  }
  printf("%d sequence boundary cases passed.\n", sequenceChecks);
  printf("%d snapshot round trips across all four slots passed; ant preservation, flash layout, power-cycle loads, corruption rejection and clear passed.\n", checks);
}
