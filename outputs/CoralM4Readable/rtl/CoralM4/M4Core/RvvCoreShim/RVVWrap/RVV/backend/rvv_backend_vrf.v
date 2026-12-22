// 原始实现  hdl/verilog/rvv/design/rvv_backend_vrf.sv
// 4 路提交 → 32 个地址比较器组 → 逐字节合并 → 32 × 128 bit 向量寄存器。
// 写口每条记录 181 位，低 16 位为写掩码，143:16 为数据，148:144 为目的寄存器。
module rvv_backend_vrf (
    input  wire          clk_i,  // 输入 时钟
    input  wire          rst_n_i,  // 输入 复位 n
    input  wire [29:0]   dp2vrf_rd_index_i,  // 输入 dp vrf 读 索引
    output wire [767:0]  vrf2dp_rd_data_o,  // 输出 vrf dp 读 数据
    output wire [127:0]  vrf2dp_v0_data_o,  // 输出 vrf dp v 数据
    input  wire [4:0]    pmt2vrf_rd_index_i,  // 输入 pmt vrf 读 索引
    output wire [127:0]  vrf2pmt_rd_data_o,  // 输出 vrf pmt 读 数据
    input  wire [3:0]    rt2vrf_wr_valid_i,  // 输入 rt vrf 写 有效
    input  wire [723:0]  rt2vrf_wr_data_i,  // 输入 rt vrf 写 数据
    output wire [4095:0] vrf_data_o  // 输出 vrf 数据
);
  wire [511:0]  write_mask;
  wire [4095:0] write_data;

  // 01 对每个目的地址只生成一套驱动。四个端口可以写同一行的不同字节。
  // 先按各自掩码清掉无效字节，再按原设计做按位或。没有额外优先级。
  genvar rd, lane, octet;
  generate
    for (rd = 0; rd < 32; rd = rd + 1) begin : destination
      wire [15:0]  mask [0:3];
      wire [127:0] data [0:3];
      for (lane = 0; lane < 4; lane = lane + 1) begin : commit
        localparam BASE = lane * 181;
        wire hit = rt2vrf_wr_valid_i[lane] && rt2vrf_wr_data_i[BASE+144 +: 5] == rd;
        assign mask[lane] = hit ? rt2vrf_wr_data_i[BASE +: 16] : 16'b0;
        for (octet = 0; octet < 16; octet = octet + 1) begin : bytes
          assign data[lane][octet*8 +: 8] = {8{mask[lane][octet]}} &
              rt2vrf_wr_data_i[BASE+16+octet*8 +: 8];
        end
      end
      assign write_mask[rd*16  +: 16]  = mask[0] | mask[1] | mask[2] | mask[3];
      assign write_data[rd*128 +: 128] = data[0] | data[1] | data[2] | data[3];
    end
  endgenerate

  // 02 只有这里存储状态。没有写使能的字节继续保持原值。
  rvv_backend_vrf_reg vrf_reg (
      .clk_i   (clk_i),
      .rst_n_i (rst_n_i),
      .wen_i   (write_mask),
      .wdata_i (write_data),
      .vreg_o  (vrf_data_o)
  );

  // 03 六个派发读口，一个排列单元读口，另有 v0 掩码直连。
  genvar port_id;
  generate
    for (port_id = 0; port_id < 6; port_id = port_id + 1) begin : read_port
      wire [4:0] index = dp2vrf_rd_index_i[port_id*5 +: 5];
      assign vrf2dp_rd_data_o[port_id*128 +: 128] = vrf_data_o[index*128 +: 128];
    end
  endgenerate
  assign vrf2pmt_rd_data_o = vrf_data_o[pmt2vrf_rd_index_i*128 +: 128];
  assign vrf2dp_v0_data_o = vrf_data_o[127:0];
endmodule
