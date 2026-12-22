// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode.sv
// 直接子实例  rvv_backend_decode_unit ×1
// CoralNPU M4 | rvv_backend_decode | SV → Verilog
module rvv_backend_decode (
	inst_valid_i,
	inst_i,
	lcmd_valid_o,
	lcmd_o,
	de2rt_valid_o,
	de2rt_data_o
);
	reg _sv2v_0;
	input wire [3'd2 - 1:0] inst_valid_i;  // 输入 指令 有效
	input wire [(3'd2 * 148) - 1:0] inst_i;  // 输入 指令
	output wire [3'd2 - 1:0] lcmd_valid_o;  // 输出 lcmd 有效
	output wire [(3'd2 * 199) - 1:0] lcmd_o;  // 输出 lcmd
	output reg [3'd2 - 1:0] de2rt_valid_o;  // 输出 de rt 有效
	output reg [(3'd2 * 356) - 1:0] de2rt_data_o;  // 输出 de rt 数据
	genvar _gv_i_33;
	generate
		for (_gv_i_33 = 0; _gv_i_33 < 3'd2; _gv_i_33 = _gv_i_33 + 1) begin : DECODE_UNIT
			localparam i = _gv_i_33;
			rvv_backend_decode_unit u_decode_unit(
				.inst_valid_i(inst_valid_i[i]),
				.inst_i(inst_i[i * 148+:148]),
				.lcmd_valid_o(lcmd_valid_o[i]),
				.lcmd_o(lcmd_o[i * 199+:199])
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 3'd2; i = i + 1)
				begin
					de2rt_valid_o[i] = inst_valid_i[i] & !lcmd_valid_o[i];
					de2rt_data_o[(i * 356) + 355-:32] = inst_i[(i * 148) + 147-:32];
					de2rt_data_o[(i * 356) + 323-:4] = inst_i[(i * 148) + 115-:4];
					de2rt_data_o[(i * 356) + 319] = 'b0;
					de2rt_data_o[(i * 356) + 318] = 'b1;
					de2rt_data_o[(i * 356) + 317] = 'b0;
					de2rt_data_o[(i * 356) + 316-:5] = 'b0;
					de2rt_data_o[(i * 356) + 311-:128] = 'b0;
					de2rt_data_o[(i * 356) + 183-:2] = 2'd1;
					de2rt_data_o[(i * 356) + 181-:32] = {16 {2'b00}};
					de2rt_data_o[(i * 356) + 149] = 'b0;
					de2rt_data_o[(i * 356) + 148-:53] = inst_i[(i * 148) + 52-:53];
					de2rt_data_o[(i * 356) + 95-:16] = 'b0;
					de2rt_data_o[(i * 356) + 79-:80] = 'b0;
				end
		end
	end
	initial _sv2v_0 = 0;
endmodule
