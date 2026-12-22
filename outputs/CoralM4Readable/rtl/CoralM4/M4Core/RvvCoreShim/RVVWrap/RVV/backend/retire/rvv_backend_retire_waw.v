// 原始实现  hdl/verilog/rvv/design/rvv_backend_retire_waw.sv
// CoralNPU M4 | rvv_backend_retire_waw | SV → Verilog
module rvv_backend_retire_waw (
	valid_i,
	w_index_i,
	w_strobe_i,
	w_data_i,
	waw_o,
	res_o,
	res_strobe_o
);
	reg _sv2v_0;
	parameter UOP_NUM = 2;
	input wire [UOP_NUM - 1:0] valid_i;  // 输入 有效
	input wire [(UOP_NUM * 5) - 1:0] w_index_i;  // 输入 w 索引
	input wire [(UOP_NUM * 16) - 1:0] w_strobe_i;  // 输入 w
	input wire [(UOP_NUM * 128) - 1:0] w_data_i;  // 输入 w 数据
	output wire [3:0] waw_o;  // 输出 waw
	output reg [127:0] res_o;  // 输出 res
	output reg [15:0] res_strobe_o;  // 输出 res
	reg [UOP_NUM - 1:0] vd_hit;
	always @(*) begin
		if (_sv2v_0)
			;
		res_o = 'b0;
		res_strobe_o = 'b0;
		vd_hit = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < UOP_NUM; i = i + 1)
				begin
					vd_hit[i] = (valid_i[i] & valid_i[UOP_NUM - 1]) & (w_index_i[i * 5+:5] == w_index_i[(UOP_NUM - 1) * 5+:5]);
					begin : sv2v_autoblock_2
						reg signed [31:0] j;
						for (j = 0; j < 16; j = j + 1)
							if (vd_hit[i] & w_strobe_i[(i * 16) + j]) begin
								res_strobe_o[j] = 'b1;
								res_o[j * 8+:8] = w_data_i[(i * 128) + (j * 8)+:8];
							end
					end
				end
		end
	end
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4 = inp;
	endfunction
	assign waw_o = sv2v_cast_4(vd_hit[UOP_NUM - 2:0]);
	initial _sv2v_0 = 0;
endmodule
