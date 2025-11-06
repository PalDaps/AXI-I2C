//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  ovm_axi_if_wrapper.sv                        //
//                        library of basic AXI transactions                    //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//

class ovm_axi_if_wrapper extends ovm_object;

    // Register with factory
   //`ovm_component_utils(ovm_axi_if_wrapper)

    virtual AXI_if axi_vif;

   function new (string name, virtual AXI_if _if);
     super.new(name);
     axi_vif = _if;
   endfunction : new

endclass : ovm_axi_if_wrapper