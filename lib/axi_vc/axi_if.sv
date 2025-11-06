//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  axi_if.sv                                    //
//                        axi interface                                        //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//

  //AXI PARAMETERS 
  parameter AXI_Data_Width = 32;
  parameter AXI_Addr_Width = 32;

  parameter axi_input_del  = 1;
  parameter axi_output_del = 1;

interface AXI_if (input CLK, input RST_N);

    logic                      AVALID;
    logic                      AREADY;
    logic                      AWRITE;
    logic [AXI_Addr_Width-1:0] ADDR;
    logic                      WVALID;
    logic                      WREADY;
    logic                      RVALID;
    logic                      RREADY;
    logic [AXI_Data_Width-1:0] WDATA; 
    logic [AXI_Data_Width-1:0] RDATA;

    clocking CB @(posedge CLK);
        default input #axi_input_del output #axi_output_del;
        output   AVALID, AWRITE, ADDR, RREADY, WVALID, WDATA;
        input    RVALID, AREADY,  WREADY, RDATA;
    endclocking
    
    clocking MON_CB @(posedge CLK);
        default input #axi_input_del;
        input   AVALID, AWRITE, ADDR, RREADY, WVALID, WDATA;
        input   RVALID, AREADY,  WREADY, RDATA;
    endclocking

endinterface