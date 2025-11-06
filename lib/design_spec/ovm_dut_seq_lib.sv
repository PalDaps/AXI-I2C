//--------------------------- IP_CORE_LABS-------------------------------------//
//                        SPI_TX example project                               //
//                        file -  ovm_dut_seq_lib.sv                           //
//                        project dpecific transaction sequences               //
//                        author -  fputrya                                    //
//-----------------------------------------------------------------------------//


class ovm_basic_test_sequence extends ovm_sequence #(`SYSTEM_IF_TYPE);
// class that contains all basic operation templates for device

  `ovm_sequence_utils(ovm_basic_test_sequence, `SYTEM_IF_SEQUENCER)

  function new(string name="ovm_basic_test_sequence");
    super.new(name);
  endfunction

  store_word sw;
  load_word  lw;

  // store data to addr
  task StoreWord(int addr, int data); 
    `ovm_do_with (sw, {sw.write_adr == addr; sw.write_data == data;})
  endtask

  // load data from addr
  task LoadWord(int addr, ref int data); 
    `ovm_do_with (lw, {lw.read_adr == addr;})
     data = lw.read_data;
  endtask

  virtual task body();
  endtask

endclass : ovm_basic_test_sequence

