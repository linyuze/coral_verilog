// 迭代除法。接收命令 → 取绝对值并按前导零对齐 → 移位试减 → 恢复符号。count 的最高位表示结果待取，等待期间保持商和余数。
// 原始实现  hdl/chisel/src/coralnpu/scalar/Dvu.scala
// CoralNPU M4 | Dvu | Chisel
module Dvu(
  input         clock,
                reset,
  output        io_req_ready,
  input         io_req_valid,
  input  [4:0]  io_req_bits_addr,
  input  [2:0]  io_req_bits_op,
  input  [31:0] io_rs1_data,
                io_rs2_data,
  input         io_rd_ready,
  output        io_rd_valid,
  output [4:0]  io_rd_bits_addr,
  output [31:0] io_rd_bits_data
);

  reg         active;
  reg         compute;
  reg  [4:0]  addr1;
  reg         signed1;
  reg         divide1;
  reg  [4:0]  addr2;
  reg         signed2d;
  reg         signed2r;
  reg         divide2;
  reg  [5:0]  count;
  reg  [31:0] divide;
  reg  [31:0] remain;
  reg  [31:0] denom;
  wire        io_req_ready_0 = ~active & ~compute & ~(count[5]);
  wire        _divide1_T_1 = io_req_bits_op == 3'h0;
  wire        _isWord1_T_1 = io_req_bits_op == 3'h4;
  wire [31:0] inp = signed1 & io_rs1_data[31] ? ~io_rs1_data + 32'h1 : io_rs1_data;
  wire [15:0] _clz_T_11 = {8'h0, inp[15:8]} | {inp[7:0], 8'h0};
  wire [15:0] _clz_T_21 =
    {4'h0, _clz_T_11[15:4] & 12'hf0f} | {_clz_T_11[11:0] & 12'hf0f, 4'h0};
  wire [15:0] _clz_T_31 =
    {2'h0, _clz_T_21[15:2] & 14'h3333} | {_clz_T_21[13:0] & 14'h3333, 2'h0};
  wire [14:0] _clz_T_41 =
    _clz_T_31[15:1] & 15'h5555 | {1'h0, _clz_T_31[12:0] & 13'h1555, 1'h0};
  wire [7:0]  _clz_T_52 = {4'h0, inp[23:20]} | {inp[19:16], 4'h0};
  wire [7:0]  _clz_T_62 = {2'h0, _clz_T_52[7:2] & 6'h33} | {_clz_T_52[5:0] & 6'h33, 2'h0};
  wire [7:0]  _clz_T_72 = {1'h0, _clz_T_62[7:1] & 7'h55} | {_clz_T_62[6:0] & 7'h55, 1'h0};
  wire [4:0]  clz =
    ~(|io_rs2_data) | inp[31] | inp[30]
      ? 5'h0
      : inp[29]
          ? 5'h1
          : inp[28]
              ? 5'h2
              : inp[27]
                  ? 5'h3
                  : inp[26]
                      ? 5'h4
                      : inp[25]
                          ? 5'h5
                          : inp[24]
                              ? 5'h6
                              : _clz_T_72[0]
                                  ? 5'h7
                                  : _clz_T_72[1]
                                      ? 5'h8
                                      : _clz_T_72[2]
                                          ? 5'h9
                                          : _clz_T_72[3]
                                              ? 5'ha
                                              : _clz_T_72[4]
                                                  ? 5'hb
                                                  : _clz_T_72[5]
                                                      ? 5'hc
                                                      : _clz_T_72[6]
                                                          ? 5'hd
                                                          : _clz_T_72[7]
                                                              ? 5'he
                                                              : _clz_T_41[0]
                                                                  ? 5'hf
                                                                  : _clz_T_41[1]
                                                                      ? 5'h10
                                                                      : _clz_T_41[2]
                                                                          ? 5'h11
                                                                          : _clz_T_41[3]
                                                                              ? 5'h12
                                                                              : _clz_T_41[4]
                                                                                  ? 5'h13
                                                                                  : _clz_T_41[5]
                                                                                      ? 5'h14
                                                                                      : _clz_T_41[6]
                                                                                          ? 5'h15
                                                                                          : _clz_T_41[7]
                                                                                              ? 5'h16
                                                                                              : _clz_T_41[8]
                                                                                                  ? 5'h17
                                                                                                  : _clz_T_41[9]
                                                                                                      ? 5'h18
                                                                                                      : _clz_T_41[10]
                                                                                                          ? 5'h19
                                                                                                          : _clz_T_41[11]
                                                                                                              ? 5'h1a
                                                                                                              : _clz_T_41[12]
                                                                                                                  ? 5'h1b
                                                                                                                  : _clz_T_41[13]
                                                                                                                      ? 5'h1c
                                                                                                                      : _clz_T_41[14]
                                                                                                                          ? 5'h1d
                                                                                                                          : 5'h1e;
  wire [62:0] _divide_T = {31'h0, inp} << clz;
  wire [32:0] subtract = {1'h0, remain[30:0], divide[31]} - {1'h0, denom};
  wire        _isWord1_T = io_req_valid & io_req_ready_0;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      active <= 1'h0;
      compute <= 1'h0;
      addr1 <= 5'h0;
      signed1 <= 1'h0;
      divide1 <= 1'h0;
      addr2 <= 5'h0;
      signed2d <= 1'h0;
      signed2r <= 1'h0;
      divide2 <= 1'h0;
      count <= 6'h0;
      divide <= 32'h0;
      remain <= 32'h0;
      denom <= 32'h0;
    end
    else begin
      active <= _isWord1_T | count != 6'h1e & active;
      compute <= active;
      if (_isWord1_T) begin
        addr1 <= io_req_bits_addr;
        signed1 <=
          |{io_req_bits_op == 3'h6, _isWord1_T_1, io_req_bits_op == 3'h2, _divide1_T_1};
        divide1 <=
          |{io_req_bits_op == 3'h5, _isWord1_T_1, io_req_bits_op == 3'h1, _divide1_T_1};
      end
      if (active & ~compute) begin
        addr2 <= addr1;
        signed2d <= signed1 & io_rs1_data[31] != io_rs2_data[31] & (|io_rs2_data);
        signed2r <= signed1 & io_rs1_data[31];
        divide2 <= divide1;
        count <= {1'h0, clz};
        divide <= _divide_T[31:0];
        remain <= 32'h0;
        denom <= signed1 & io_rs2_data[31] ? ~io_rs2_data + 32'h1 : io_rs2_data;
      end
      else if (compute & ~(count[5])) begin
        count <= count + 6'h1;
        divide <= subtract[32] ? {divide[30:0], 1'h0} : {divide[30:0], 1'h1};
        remain <= subtract[32] ? {remain[30:0], divide[31]} : subtract[31:0];
      end
      else if (count[5] & io_rd_ready)
        count <= 6'h0;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_req_ready = io_req_ready_0;
  assign io_rd_valid = count[5];
  assign io_rd_bits_addr = addr2;
  assign io_rd_bits_data =
    divide2 ? (signed2d ? ~divide + 32'h1 : divide) : signed2r ? ~remain + 32'h1 : remain;
endmodule
