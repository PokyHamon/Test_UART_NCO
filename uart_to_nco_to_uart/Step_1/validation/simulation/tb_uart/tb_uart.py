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
    for cycle in range(5000000):
        dut.Clk.value = 0
        await Timer(5, unit="ns")
        dut.Clk.value = 1
        await Timer(5, unit="ns")


@cocotb.test()
async def tb_uart(dut):
    """Try accessing the design."""

    await cocotb.start(generate_clock(dut))  # run the clock "in the background"
    #Initialisation of the data
    dut.Uart_Rx.value = 1
    dut.Tx_Valid.value = 0
    dut.Tx_Data.value = 0  
    #Reset_Test  
    dut.Rst.value = 0
    dut.Tx_Valid.value = 0
    dut.Tx_Data.value = 0  
    await Timer(2, unit="us")
    dut.Rst.value = 0
    await Timer(30, unit="us")
    #Send from LSB to MSB : 10101010
    #Start bit
    dut.Uart_Rx.value = 0
    await Timer(8.681, unit="us")
    #Data bit
    dut.Uart_Rx.value = 1 
    await Timer(8.681, unit="us")    
    dut.Uart_Rx.value = 0 
    await Timer(8.681, unit="us")   
    dut.Uart_Rx.value = 1 
    await Timer(8.681, unit="us")   
    dut.Uart_Rx.value = 0 
    await Timer(8.681, unit="us")   
    dut.Uart_Rx.value = 1 
    await Timer(8.681, unit="us")   
    dut.Uart_Rx.value = 0 
    await Timer(8.681, unit="us")   
    dut.Uart_Rx.value = 1 
    await Timer(8.681, unit="us")   
    dut.Uart_Rx.value = 0 
    await Timer(8.681, unit="us")   
    #Parity Bit
    #dut.Uart_Rx.value = 0 
    #await Timer(8.681, unit="us")   
    #Stop Bit
    dut.Uart_Rx.value = 0 
    await Timer(8.681, unit="us")   
    #Waiting for new message 
    dut.Uart_Rx.value = 1 
    await Timer(20, unit="us")


    dut._log.info("La simulation a fonctionné :)")
    
