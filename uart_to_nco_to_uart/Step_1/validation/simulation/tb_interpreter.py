# Module Name : tb_uart.vhd
# Purpose : testbench to check uart protocol in Rx mod
# Knokwn issue :
# version | date       | author | comment
#     0.1 | 2025/09/16 | HMN    | 
#-----------------------------------------

import cocotb
import random
from cocotb.triggers import RisingEdge, Timer


async def generate_clock(dut):
    """Generate clock pulses."""
    #clk has a frquency of 1 GHz
    for cycle in range(50000000):
        dut.i_clk_interpreter.value = 0
        await Timer(5, unit="ns")
        dut.i_clk_interpreter.value = 1
        await Timer(5, unit="ns")


@cocotb.test()
async def tb_uart(dut):
    """Try accessing the design."""

    await cocotb.start(generate_clock(dut))  # run the clock "in the background"
    #Initialisation of the data
    dut.i_rx_data.value = 0
    dut.i_rx_data_flag.value = 0
    #Reset_Test  
    dut.i_reset_interpreter.value = 0
    await Timer(2, unit="us")
    dut.i_reset_interpreter.value = 1
    await Timer(30, unit="us")
    #Send different data to check if it works properly
    # 01010101 --> dds
    dut.i_rx_data.value = 85
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")    
    # 00000000 --> error
    dut.i_rx_data.value = 0
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us") 
    # 01010111 --> error   
    dut.i_rx_data.value = 87
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")
    # 10010011 --> gain de 300     
    dut.i_rx_data.value = 147
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")  
    # 11010011 --> période de 300     
    dut.i_rx_data.value = 211
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")      
    # 11000001 --> période de 1     
    dut.i_rx_data.value = 193
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")  
    # 01010101 --> dds    
    dut.i_rx_data.value = 85
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")     
    # 00110011 --> error
    dut.i_rx_data.value = 51
    dut.i_rx_data_flag.value = 1
    await Timer(1, unit="us")
    dut.i_rx_data_flag.value = 0    
    await Timer(100, unit="us")      
    #Parity Bit
    #dut.Uart_Rx.value = 0 
    #await Timer(8.681, unit="us")   
    #Stop Bit

    dut._log.info("La simulation a fonctionné :)")
    
