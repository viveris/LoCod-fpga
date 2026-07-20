# LoCod FPGA GPIOs

GPIO support can only be done on a board to board basis. 
That's because pins differ from a board to another and the FPGA part needs to be modified.
The first board to be implemented is the pynq z2, that's why we'll focuss on thisz board for this documentation.

We wanted to implement theses GPIOs capabilities  on the CPU side and not necessarily on the FPGA side because we would need bambu to understand the specific commands needed to write in the registers to interact with the GPIOs.

So for now this implementation of GPIOs only work on the CPU side and can't be utilized in accelerators.

<br>

## Working principle

We changed the base of the FPGA project to have a GPIO driver connected to the zynq7000 processor through ann axi interconnect (mux). 
We did this because we needed to connect two peripherals to the processor : the DDR access and the GPIO driver access. 

The added mux doesn't affect performance of the DDR reading/writting : 
with use-case-malvar we noticed an improvement of 35ms :
- before mux : 46.774453 sec
- after adding mux : 46.809316 sec

Which is in margin of error... 

This driver is exposing 2 32 bits registers accessible from CPU : 
- TRI_STATE = configures pins as input or output
- DATA = enables reading / writing to pins 

This GPIO driver has 32 pins per GPIO group and can have up to 2 groups of 32 pins. It exposes 3 signals to the top_pynqz2.vhdl that are then used to assign direction and values to the physical pins with the help of the .xdc file that contains the physical pins.

<br>

## Pynq Z2 pins and specifications

**Disclaimer : pins are working in 3.3v !**
<br>
Pins configured as inputs must not be powered with voltages exceeding 3.3v ! 
<br>
Pins configured as outputs will output 0v or 3.3v in their low and high states respectively. 

Pins groups configured as inputs have different resistors conected to them :
- INPUT PULLUP for AR0 to AR13
- INPUT PULLDOWN for A0 to A5
- INPUT PULLUP for Raspberry PI GPIOs

Pins groups are located like this on the board :

<img src="images/pynq_gpios.png" width="600em"/>

This driver currently does not enable the use of the analog pins A0 to A5 as real analog pins but only as digital I/O (low or high states).
