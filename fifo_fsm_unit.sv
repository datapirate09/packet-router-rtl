module fifo_fsm_unit(input clk, input rst, input [17:0] write_entry, input write_enable,
    input read_enable, output logic [17:0] read_data, output logic fifo_full, output logic fifo_empty,
    output logic [1:0] packet_dest_addr)
