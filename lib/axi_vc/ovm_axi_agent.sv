//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  ovm_axi_master_agent.sv                      //
//                        axi agent class                                      //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//

class ovm_axi_agent extends ovm_agent;
  //ovm stuff for factory, funct override, ovm fields etc
  `ovm_component_utils(ovm_axi_agent)

  //driver, monitor, sequencer
  ovm_axi_master_driver    mdriver;
  ovm_axi_master_sequencer msequencer;
  ovm_axi_monitor          monitor;

  function new(string name, ovm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build();
    super.build();
    mdriver    = ovm_axi_master_driver::type_id::create("ovm_axi_master_driver" ,this);
    msequencer = ovm_axi_master_sequencer::type_id::create("ovm_axi_master_sequencer"  ,this);
    monitor    = ovm_axi_monitor::type_id::create("ovm_axi_monitor",this);
  endfunction : build

  function void connect();
      mdriver.seq_item_port.connect(msequencer.seq_item_export);
  endfunction : connect

endclass : ovm_axi_agent
