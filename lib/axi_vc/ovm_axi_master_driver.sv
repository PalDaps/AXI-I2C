//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  ovm_axi_master_driver.sv                     //
//                        axi driver class                                     //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//

`ifndef AXI_IF_WRAPPER
`define AXI_IF_WRAPPER axi_wrapper.axi_vif 
`endif

class ovm_axi_master_driver extends ovm_driver #(ovm_axi_tran_item);

  // interface wrapper (configured with ovm_configure_object..) 
  ovm_axi_if_wrapper axi_wrapper;

  mailbox #(ovm_axi_tran_item) rsp_tr_queue;

  mailbox #(axi_addr_ph_str)        addr_queue;
  mailbox #(axi_data_str)           data_queue;
 
  event tran_ready;
  rand integer RND_ADDR_DEL_CNT;
  rand integer RND_DATA_DEL_CNT;
  rand integer RND_RDATA_DEL_CNT;

  int                           randomize_interfaces;
  //ovm stuff for factory, funct override, ovm fields etc
   `ovm_component_utils_begin ( ovm_axi_master_driver )	// Register with factory
     `ovm_field_object( axi_wrapper, OVM_ALL_ON )
   `ovm_component_utils_end

  constraint RND_ADDR_DEL_CNT_constr    {((0<=RND_ADDR_DEL_CNT)&&(RND_ADDR_DEL_CNT<=5));}
  constraint RND_DATA_DEL_CNT_constr    {((0<=RND_DATA_DEL_CNT)&&(RND_DATA_DEL_CNT<=5));}
  constraint RND_RDATA_DEL_CNT_constr   {((0<=RND_RDATA_DEL_CNT)  &&(RND_RDATA_DEL_CNT<=5));}

  function new(string name, ovm_component parent);
    super.new(name, parent);
    rsp_tr_queue=new;
    addr_queue = new (4);
    data_queue = new (16);
    assert(this.randomize());
    randomize_interfaces = 1;
    $display("axi_driver initiated");
  endfunction
 
  // forever drive transactions
  extern task run();
  

  extern protected task GetRequest(ref ovm_axi_tran_item tr);
  // put response transaction to sequencer
  extern protected task PutResponse(ovm_axi_tran_item tr);

  // put transaction (from Driver) in queue of running write transactions
  extern protected task PutTransaction(ovm_axi_tran_item tr);

  extern task reset();
  extern task reset_monitor();
  extern task RunReqPhControl();
  extern task RunReadandRspPhControl();
  extern task RunAddrPhControl();
  extern task RunWritePhControl();

endclass : ovm_axi_master_driver

//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task  ovm_axi_master_driver::GetRequest(ref ovm_axi_tran_item tr);
    seq_item_port.wait_for_sequences();
    seq_item_port.get_next_item(tr);
/*`report_info("GETTT!!");
tr.print();*/
  endtask : GetRequest
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task  ovm_axi_master_driver::PutResponse(ovm_axi_tran_item tr);
     seq_item_port.item_done(tr);
     ->tran_ready;
/*`report_info("PUTT!!");
tr.print();*/
  endtask : PutResponse
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task  ovm_axi_master_driver::PutTransaction(ovm_axi_tran_item tr);
    rsp_tr_queue.put(tr);
  endtask : PutTransaction
//------------------------------------------------------------------------------------------//
//------------------------------------------------------------------------------------------//
  task  ovm_axi_master_driver::RunReqPhControl();

    ovm_axi_tran_item tr;
    axi_addr_ph_str        addr_str;
    axi_data_str           data;

    int i;

    @(`AXI_IF_WRAPPER.CB);
    forever
      begin
        GetRequest(tr);
        //addr phase 
        addr_str              = new;
        addr_str.addr         = tr.addr;
        $cast(addr_str.read_write,tr.read_write);
        addr_queue.put(addr_str);
        // data phase 

        if (tr.read_write == WRITE) begin
          data = new;
          data.data=tr.data;
          data_queue.put(data);
        end

        @(`AXI_IF_WRAPPER.CB);

        PutTransaction(tr);   // to response waiter
        @(tran_ready);
      end
  endtask:RunReqPhControl
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task ovm_axi_master_driver::RunReadandRspPhControl();
    ovm_axi_tran_item tr;
    logic [31:0] data; 
    @(`AXI_IF_WRAPPER.CB);
    wait(`AXI_IF_WRAPPER.RST_N);
    forever 
      begin
        // get transaction to process response
        rsp_tr_queue.get(tr);

        if (tr.read_write != READ) 
          PutResponse(tr); //NO BVALID

        else begin
         `AXI_IF_WRAPPER.CB.RREADY <= 1;
          while (`AXI_IF_WRAPPER.CB.RVALID!==1) begin
            if (randomize_interfaces) begin
              `AXI_IF_WRAPPER.CB.RREADY <= 0;
              assert(this.randomize());
              repeat (RND_RDATA_DEL_CNT) @(`AXI_IF_WRAPPER.CB);
              `AXI_IF_WRAPPER.CB.RREADY <= 1;
              @(`AXI_IF_WRAPPER.CB);
            end else
              @(`AXI_IF_WRAPPER.CB);
          end

          data=`AXI_IF_WRAPPER.CB.RDATA;
          tr.data=data;

          @(`AXI_IF_WRAPPER.CB);
          `AXI_IF_WRAPPER.CB.RREADY <= 0;
          PutResponse(tr);
        end
      end
  endtask:RunReadandRspPhControl
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task  ovm_axi_master_driver::RunAddrPhControl();
    axi_addr_ph_str        addr_str;
    @(`AXI_IF_WRAPPER.CB);
    wait(`AXI_IF_WRAPPER.RST_N);
    @(`AXI_IF_WRAPPER.CB);
    forever begin
      addr_queue.get(addr_str);
      if (randomize_interfaces) begin
        assert(this.randomize(RND_ADDR_DEL_CNT));
        repeat(RND_ADDR_DEL_CNT) @(`AXI_IF_WRAPPER.CB);
      end
      `AXI_IF_WRAPPER.CB.ADDR   <= addr_str.addr;
      `AXI_IF_WRAPPER.CB.AWRITE <= addr_str.read_write==WRITE;
      `AXI_IF_WRAPPER.CB.AVALID <= 1;

      @(`AXI_IF_WRAPPER.CB);
      while (`AXI_IF_WRAPPER.CB.AREADY!==1) @(`AXI_IF_WRAPPER.CB);
      `AXI_IF_WRAPPER.CB.ADDR  <= 0;
      `AXI_IF_WRAPPER.CB.AVALID <= 0;
      `AXI_IF_WRAPPER.CB.AWRITE <= 0;

    end
  endtask:RunAddrPhControl
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task  ovm_axi_master_driver::RunWritePhControl();
    axi_data_str data;
    @(`AXI_IF_WRAPPER.CB);
    wait(`AXI_IF_WRAPPER.RST_N);
    @(`AXI_IF_WRAPPER.CB);
    forever begin
      data_queue.get(data);

      if (randomize_interfaces) begin
        assert(this.randomize(RND_DATA_DEL_CNT));
        repeat(RND_DATA_DEL_CNT) @(`AXI_IF_WRAPPER.CB);
      end

      `AXI_IF_WRAPPER.CB.WDATA <= data.data;
      `AXI_IF_WRAPPER.CB.WVALID <= 1;
      @(`AXI_IF_WRAPPER.CB);
      while (`AXI_IF_WRAPPER.CB.WREADY!==1) @(`AXI_IF_WRAPPER.CB);
      `AXI_IF_WRAPPER.CB.WVALID <= 0;
      `AXI_IF_WRAPPER.CB.WDATA <= 0;

    end
  endtask:RunWritePhControl
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
  task ovm_axi_master_driver::run();
    reset();
    fork
      RunReqPhControl(); 
      RunReadandRspPhControl();
      RunAddrPhControl();
      RunWritePhControl();
    join
  endtask:run
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
task ovm_axi_master_driver::reset();
  // action on reset event
  `AXI_IF_WRAPPER.AVALID <= 0;
  `AXI_IF_WRAPPER.AWRITE <= 0;
  `AXI_IF_WRAPPER.ADDR <= 0;
  `AXI_IF_WRAPPER.WVALID <= 0;
  `AXI_IF_WRAPPER.RREADY <= 0;
  `AXI_IF_WRAPPER.WDATA <= 0;
endtask : reset
//------------------------------------------------------------------------------------------//

//------------------------------------------------------------------------------------------//
task ovm_axi_master_driver::reset_monitor();
  // listerning for interface reset event (external event for driver)
  forever begin
    wait(`AXI_IF_WRAPPER.RST_N==0);
    reset();
    @(`AXI_IF_WRAPPER.CB);
  end
endtask : reset_monitor
//------------------------------------------------------------------------------------------//