`ifndef OVM_AXI_DEFINES
`define OVM_AXI_DEFINES

typedef enum { AXI_WRITE,
               AXI_READ,
               AXI_RESET,
               AXI_NOP
             } axi_read_write_enum;

`define AXI_DATA_WIDTH 32
`define AXI_DATA_WIDTH_32 (`AXI_DATA_WIDTH/32) 

`define error(MSG) ovm_report_error(get_type_name(), MSG, OVM_NONE);
`define report_info(MSG) ovm_report_info(get_type_name(), MSG, OVM_HIGH);

class axi_addr_ph_str;
  axi_read_write_enum  read_write;
  integer               addr;
endclass

class axi_data_str;
  logic [31:0] data;
endclass

`endif