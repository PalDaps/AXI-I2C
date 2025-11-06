//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  ovm_axi_master_sequencer.sv                  //
//                        axi sequencer class                                  //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//

class ovm_axi_master_sequencer extends ovm_sequencer #(ovm_axi_tran_item);
  //ovm stuff for factory, funct override, ovm fields etc
  `ovm_sequencer_utils(ovm_axi_master_sequencer)

  function new (string name, ovm_component parent);
    super.new(name, parent);
    `ovm_update_sequence_lib_and_item(ovm_axi_tran_item)
  endfunction : new

endclass : ovm_axi_master_sequencer
