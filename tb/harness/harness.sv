//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file - harness.sv                                    //
//                        harness DUT and test env instances                   //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//

`define PERIOD 10
 
module harness;

  reg CLK;
  reg RST_N;
  ovm_axi_if_wrapper axi_wrapper;
  ovm_spi_if_wrapper spi_wrapper;

  // AXI interface instance
  AXI_if AXI_if0(.CLK(CLK), .RST_N(RST_N));

  // SPI interface instance
  SPI_if SPI_if0();

  // DUT instance
  spi_tx DUT(
     // SYSTEM
    .CLK(CLK),
    .RST_N(RST_N),

     // AXI
    .AVALID(AXI_if0.AVALID),
    .AREADY(AXI_if0.AREADY),
    .AWRITE(AXI_if0.AWRITE),
    .ADDR(AXI_if0.ADDR[3:0]),
    .WVALID(AXI_if0.WVALID),
    .WREADY(AXI_if0.WREADY),
    .RVALID(AXI_if0.RVALID),
    .RREADY(AXI_if0.RREADY),
    .WDATA(AXI_if0.WDATA),
    .RDATA(AXI_if0.RDATA),

     // SPI
    .SCLK(SPI_if0.SCLK),
    .SS(SPI_if0.SS),
    .MOSI(SPI_if0.MOSI)
  );

  initial begin
    axi_wrapper=new("axi_wrapper", AXI_if0);
    spi_wrapper=new("spi_wrapper", SPI_if0);
    set_config_object("*", "axi_wrapper", axi_wrapper, 0);
    set_config_object("*", "spi_wrapper", spi_wrapper, 0);
    set_config_int("*", "LEAST_BIT_FIRST", 0);

    repeat(2) @(posedge CLK);
    fork
      run_test();
    join

  end

  // GLOBAL CLOCK generation 
  always #(`PERIOD/2) CLK <= ~CLK;

  // GLOBAL RESET generation
  initial begin
    CLK = 0;
    RST_N = 1;
    #(`PERIOD/4);
    RST_N = 0;
    #(`PERIOD*4);
    RST_N = 1;
  end

endmodule



