#include <stdlib.h>
#include <iostream>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vrc4.h"

#define MAX_SIM_TIME 1050

vluint64_t sim_time = 0;

int main(int argc, char** argv, char** env) {
  Verilated::commandArgs(argc, argv);
  
  Vrc4 *dut = new Vrc4;
  
  Verilated::traceEverOn(true);
  
  VerilatedVcdC *m_trace = new VerilatedVcdC;
  
  dut->trace(m_trace, 5);
  m_trace->open("waveform.vcd");

  while (sim_time < MAX_SIM_TIME) {
    // Start
    if (sim_time == 1) {
      dut->nrst = 0;
      dut->start = 1;
      dut->enc = 1;

      /* Écrire le message et la clé de chiffrement */
      
      // Message
      dut->plaintext = 0x0123456789abcdef;
      // dut->plaintext = 0x0000000000000000;
      
      // Clé de chiffrement
      dut->key[3] = 0x01234567;
      dut->key[2] = 0x89abcdef;
      dut->key[1] = 0x01234567;
      dut->key[0] = 0x89abcdef;
    }

    if (sim_time == 3) {
      dut->start = 0;
      dut->nrst = 1;
    }
    
    dut->clk ^= 1;
    dut->eval();
    m_trace->dump(sim_time);
    sim_time++;

    // dut->ciphertext: 0x75b7878099e0c596
  }
  
  m_trace->close();
  
  delete dut;
  
  exit(EXIT_SUCCESS);
}
