// 原始实现  hdl/verilog/rvv/design/Zvt/zvt.sv
// Derived from Zvt/zvt.sv · Apache-2.0
// 矩阵退休数据重排。4 个块各自返回 4 组 × 8 端口。
// 每个端口提供行号、有效位和 128 位数据。输出为 4 组 × 16 行。
// 原循环按块号、端口号递增写入，相同行最后一次有效写入胜出。
// 这里按行生成选择器，保持同样优先级，避免对整条 8192 位总线动态写入。
module M4TileRetire (
    input  wire          valid_i,  // 输入 有效
    input  wire [17239:0] block_info_i,  // 输入 块 info
    output wire [8191:0] rows_o  // 输出 rows
);
  localparam BLOCK_BITS = 4310;
  localparam INDEX_BASE = 4096;
  localparam VALID_BASE = 4224;

  genvar tile, row;
  generate
    for (tile = 0; tile < 4; tile = tile + 1) begin : tiles
      for (row = 0; row < 16; row = row + 1) begin : lines
        reg [127:0] selected;
        integer block_id, port_id;
        // 未命中时保持原设计的无效值。只在退休有效时采样。
        always @* begin
          selected = 128'bx;
          for (block_id = 0; block_id < 4; block_id = block_id + 1)
            for (port_id = tile*8; port_id < tile*8+8; port_id = port_id + 1)
              if (valid_i &&
                  block_info_i[block_id*BLOCK_BITS + VALID_BASE + port_id] &&
                  block_info_i[block_id*BLOCK_BITS + INDEX_BASE + port_id*4 +: 4] == row)
                selected = block_info_i[block_id*BLOCK_BITS + port_id*128 +: 128];
        end
        assign rows_o[(tile*16 + row)*128 +: 128] = selected;
      end
    end
  endgenerate
endmodule
