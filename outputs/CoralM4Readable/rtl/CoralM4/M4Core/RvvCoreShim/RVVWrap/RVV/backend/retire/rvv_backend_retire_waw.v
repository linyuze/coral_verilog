// 原始实现  hdl/verilog/rvv/design/rvv_backend_retire_waw.sv
// CoralNPU M4 | rvv_backend_retire_waw | SV → Verilog
module rvv_backend_retire_waw (
	valid,
	w_index,
	w_strobe,
	w_data,
	waw,
	res,
	res_strobe
);
	reg _sv2v_0;
	parameter UOP_NUM = 2;
	input wire [UOP_NUM - 1:0] valid;
	input wire [(UOP_NUM * 5) - 1:0] w_index;
	input wire [(UOP_NUM * 16) - 1:0] w_strobe;
	input wire [(UOP_NUM * 128) - 1:0] w_data;
	output wire [3:0] waw;
	output reg [127:0] res;
	output reg [15:0] res_strobe;
	reg [UOP_NUM - 1:0] vd_hit;
	always @(*) begin
		if (_sv2v_0)
			;
		res = 'b0;
		res_strobe = 'b0;
		vd_hit = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < UOP_NUM; i = i + 1)
				begin
					vd_hit[i] = (valid[i] & valid[UOP_NUM - 1]) & (w_index[i * 5+:5] == w_index[(UOP_NUM - 1) * 5+:5]);
					begin : sv2v_autoblock_2
						reg signed [31:0] j;
						for (j = 0; j < 16; j = j + 1)
							if (vd_hit[i] & w_strobe[(i * 16) + j]) begin
								res_strobe[j] = 'b1;
								res[j * 8+:8] = w_data[(i * 128) + (j * 8)+:8];
							end
					end
				end
		end
	end
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	assign waw = sv2v_cast_4(vd_hit[UOP_NUM - 2:0]);
	initial _sv2v_0 = 0;
endmodule
