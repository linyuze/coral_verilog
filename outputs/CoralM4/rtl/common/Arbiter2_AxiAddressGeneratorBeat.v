// CoralNPU M4 | Arbiter2_AxiAddressGeneratorBeat | Chisel
module Arbiter2_AxiAddressGeneratorBeat(
  output        io_in_0_ready,
  input         io_in_0_valid,
  input  [31:0] io_in_0_bits_addr_addr,
  input  [2:0]  io_in_0_bits_addr_prot,
  input  [5:0]  io_in_0_bits_addr_id,
  input  [7:0]  io_in_0_bits_addr_len,
  input  [2:0]  io_in_0_bits_addr_size,
  input  [1:0]  io_in_0_bits_addr_burst,
  input         io_in_0_bits_addr_lock,
  input  [3:0]  io_in_0_bits_addr_cache,
                io_in_0_bits_addr_qos,
                io_in_0_bits_addr_region,
  input  [31:0] io_in_0_bits_wrapMask,
  output        io_in_1_ready,
  input         io_in_1_valid,
  input  [31:0] io_in_1_bits_addr_addr,
  input  [2:0]  io_in_1_bits_addr_prot,
  input  [5:0]  io_in_1_bits_addr_id,
  input  [7:0]  io_in_1_bits_addr_len,
  input  [2:0]  io_in_1_bits_addr_size,
  input  [1:0]  io_in_1_bits_addr_burst,
  input         io_in_1_bits_addr_lock,
  input  [3:0]  io_in_1_bits_addr_cache,
                io_in_1_bits_addr_qos,
                io_in_1_bits_addr_region,
  input  [31:0] io_in_1_bits_wrapMask,
  input         io_out_ready,
  output        io_out_valid,
  output [31:0] io_out_bits_addr_addr,
  output [2:0]  io_out_bits_addr_prot,
  output [5:0]  io_out_bits_addr_id,
  output [7:0]  io_out_bits_addr_len,
  output [2:0]  io_out_bits_addr_size,
  output [1:0]  io_out_bits_addr_burst,
  output        io_out_bits_addr_lock,
  output [3:0]  io_out_bits_addr_cache,
                io_out_bits_addr_qos,
                io_out_bits_addr_region,
  output [31:0] io_out_bits_wrapMask
);

  assign io_in_0_ready = io_out_ready;
  assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
  assign io_out_valid = io_in_0_valid | io_in_1_valid;
  assign io_out_bits_addr_addr =
    io_in_0_valid ? io_in_0_bits_addr_addr : io_in_1_bits_addr_addr;
  assign io_out_bits_addr_prot =
    io_in_0_valid ? io_in_0_bits_addr_prot : io_in_1_bits_addr_prot;
  assign io_out_bits_addr_id =
    io_in_0_valid ? io_in_0_bits_addr_id : io_in_1_bits_addr_id;
  assign io_out_bits_addr_len =
    io_in_0_valid ? io_in_0_bits_addr_len : io_in_1_bits_addr_len;
  assign io_out_bits_addr_size =
    io_in_0_valid ? io_in_0_bits_addr_size : io_in_1_bits_addr_size;
  assign io_out_bits_addr_burst =
    io_in_0_valid ? io_in_0_bits_addr_burst : io_in_1_bits_addr_burst;
  assign io_out_bits_addr_lock =
    io_in_0_valid ? io_in_0_bits_addr_lock : io_in_1_bits_addr_lock;
  assign io_out_bits_addr_cache =
    io_in_0_valid ? io_in_0_bits_addr_cache : io_in_1_bits_addr_cache;
  assign io_out_bits_addr_qos =
    io_in_0_valid ? io_in_0_bits_addr_qos : io_in_1_bits_addr_qos;
  assign io_out_bits_addr_region =
    io_in_0_valid ? io_in_0_bits_addr_region : io_in_1_bits_addr_region;
  assign io_out_bits_wrapMask =
    io_in_0_valid ? io_in_0_bits_wrapMask : io_in_1_bits_wrapMask;
endmodule
