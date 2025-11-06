`include "spi_tx_defines.vh"

module spi_tx (

  //SYSTEM
  input                        CLK,          // Clock
  input                        RST_N,        // Reset
  input   AVALID,  AWRITE, RREADY, WVALID, 
  input   RVALID, AREADY,  WREADY, 
  input [3:0]  ADDR,
  input [31:0] WDATA,
  output [31:0] RDATA,

  //SPI
  output                       SCLK,         // SPI INTERFACE CLOCK
  output                       SS,           // SPI SLAVE SELECT
  output                       MOSI          // SPI INTERFACE OUTPUT DATA
);

  // SPI control
  wire                   enable;             // enable transmitter control signal
  
   
 

endmodule

