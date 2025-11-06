//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  ovm_axi_monitorr.sv                          //
//                        axi monitor class                                    //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//


`ifndef AXI_IF_WRAPPER
`define AXI_IF_WRAPPER axi_wrapper.axi_vif 
`endif

class ovm_axi_monitor extends ovm_monitor;

  // interface wrapper (configured with ovm_configure_object..) 
  ovm_axi_if_wrapper axi_wrapper;

  mailbox #(axi_addr_ph_str)        addr_queue;
  mailbox #(axi_data_str)           rdata_queue;
  mailbox #(axi_data_str)           wdata_queue;
  // output port to scoreboard
  ovm_analysis_port #(ovm_axi_tran_item) axi_item_collected_port;


  //ovm stuff for factory, funct override, ovm fields etc
  `ovm_component_utils_begin ( ovm_axi_monitor )	// Register with factory
    `ovm_field_object( axi_wrapper, OVM_ALL_ON )
  `ovm_component_utils_end

  // new - constructor
  function new (string name, ovm_component parent);
    super.new(name, parent);
    axi_item_collected_port = new("axi_item_collected_port", this);
    addr_queue  = new(4);
    rdata_queue = new(16);
    wdata_queue = new(16);
  endfunction : new


  extern task run();
  extern protected task collect_transactions();
  extern protected task RunAddrPhCollect();
  extern protected task RunWDataPhCollect();
  extern protected task RunRDataPhCollect();

endclass : ovm_axi_monitor

  // run phase (forever monitor interface and collect transactions)
//------------------------------------------------------------------------------------------//
  task ovm_axi_monitor::run();
    fork
      collect_transactions(); 
      RunAddrPhCollect();
      RunWDataPhCollect();
      RunRDataPhCollect();
    join_none
  endtask:run
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task ovm_axi_monitor::collect_transactions();
    ovm_axi_tran_item tran_collected;

    axi_addr_ph_str   addr;
    axi_data_str      data;
    forever begin
      tran_collected = new;

      void'(this.begin_tr(tran_collected));

      addr_queue.get(addr);

      tran_collected.addr         = addr.addr;
      $cast(tran_collected.read_write,addr.read_write);

      if          (addr.read_write == WRITE) begin
        wdata_queue.get(data);
      end else if (addr.read_write == READ) begin
        rdata_queue.get(data);
      end
      tran_collected.data = data.data ;     // ADDR 

      this.end_tr(tran_collected);
      axi_item_collected_port.write(tran_collected);
    end
  endtask:collect_transactions
//------------------------------------------------------------------------------------------//
// collect_address_phase (put address information to transaction)
//------------------------------------------------------------------------------------------//
  task ovm_axi_monitor::RunAddrPhCollect();
    axi_addr_ph_str addr;
    forever begin
      while ((`AXI_IF_WRAPPER.MON_CB.AVALID && `AXI_IF_WRAPPER.MON_CB.AREADY) !==1) begin
        @(`AXI_IF_WRAPPER.MON_CB);
      end
      addr = new;
      addr.addr         = `AXI_IF_WRAPPER.MON_CB.ADDR;
      $cast(addr.read_write, ((`AXI_IF_WRAPPER.MON_CB.AWRITE === 1) ? (WRITE) : (READ)));

      addr_queue.put(addr);
      @(`AXI_IF_WRAPPER.MON_CB);
    end
  endtask : RunAddrPhCollect
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task ovm_axi_monitor::RunWDataPhCollect();
    axi_data_str data;
    forever begin
      while ((`AXI_IF_WRAPPER.MON_CB.WVALID && `AXI_IF_WRAPPER.MON_CB.WREADY) !==1) begin
        @(`AXI_IF_WRAPPER.MON_CB);
      end
      data = new;
      data.data         = `AXI_IF_WRAPPER.MON_CB.WDATA;

      wdata_queue.put(data);
      @(`AXI_IF_WRAPPER.MON_CB);
    end
  endtask : RunWDataPhCollect
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task ovm_axi_monitor::RunRDataPhCollect();
    axi_data_str data;
    forever begin
      while ((`AXI_IF_WRAPPER.MON_CB.RVALID && `AXI_IF_WRAPPER.MON_CB.RREADY) !==1) begin
        @(`AXI_IF_WRAPPER.MON_CB);
      end
      data = new;
      data.data         = `AXI_IF_WRAPPER.MON_CB.RDATA;

      rdata_queue.put(data);
      @(`AXI_IF_WRAPPER.MON_CB);
    end
  endtask : RunRDataPhCollect
//------------------------------------------------------------------------------------------//





