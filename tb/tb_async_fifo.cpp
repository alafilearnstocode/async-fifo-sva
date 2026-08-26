#include <iostream>
#include <memory>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vasync_fifo.h"

vluint64_t main_time = 0;
double sc_time_stamp() { return main_time; }

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    auto top = std::make_unique<Vasync_fifo>();
    auto tfp = std::make_unique<VerilatedVcdC>();

    top->trace(tfp.get(), 99);
    tfp->open("sim_build/waveform.vcd");

   
    top->wclk = 0; top->wrst_n = 0; top->winc = 0; top->wdata = 0;
    top->rclk = 0; top->rrst_n = 0; top->rinc = 0;

  
    while (main_time < 1000 && !Verilated::gotFinish()) {
        
        if ((main_time % 5) == 0) top->wclk = !top->wclk;
        
       
        if ((main_time % 12) == 0) top->rclk = !top->rclk;

        if (main_time > 20) {
            top->wrst_n = 1;
            top->rrst_n = 1;
        }

        
        if (main_time > 50 && main_time < 300) {
            if ((main_time % 10) == 0 && !top->wfull) {
                top->winc = 1;
                top->wdata = (main_time / 10) & 0xFF;
            } else {
                top->winc = 0;
            }
        } else {
            top->winc = 0;
        }

      
        if (main_time > 150 && main_time < 500) {
            if ((main_time % 24) == 0 && !top->rempty) {
                top->rinc = 1;
            } else {
                top->rinc = 0;
            }
        } else {
            top->rinc = 0;
        }

        top->eval();
        tfp->dump(main_time);
        main_time++;
    }

    top->final();
    tfp->close();
    std::cout << "SUCCESS: Simulation finished! Trace saved to sim_build/waveform.vcd" << std::endl;
    return 0;
}