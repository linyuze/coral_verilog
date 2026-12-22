// 原始实现  hdl/verilog/rvv/design/rvv_backend_lsu_remap.sv
// CoralNPU M4 | rvv_backend_lsu_remap | SV → Verilog
module rvv_backend_lsu_remap (
	mapinfo_valid,
	mapinfo,
	pop_mapinfo,
	lsu_res_valid,
	lsu_res,
	pop_lsu_res,
	result_valid,
	result,
	ff_tail_index,
	result_ready,
	trap_valid_rmp2rob,
	trap_rob_entry_rmp2rob,
	trap_ready_rob2rmp
);
	reg _sv2v_0;
	input wire [1:0] mapinfo_valid;
	input wire [85:0] mapinfo;
	output wire [1:0] pop_mapinfo;
	input wire [1:0] lsu_res_valid;
	input wire [355:0] lsu_res;
	output wire [1:0] pop_lsu_res;
	output wire [1:0] result_valid;
	output wire [521:0] result;
	output wire [9:0] ff_tail_index;
	input wire [1:0] result_ready;
	output reg trap_valid_rmp2rob;
	output reg [3:0] trap_rob_entry_rmp2rob;
	input wire trap_ready_rob2rmp;
	genvar _gv_i_44;
	generate
		for (_gv_i_44 = 0; _gv_i_44 < 2; _gv_i_44 = _gv_i_44 + 1) begin : RES_VALID
			localparam i = _gv_i_44;
			assign result_valid[i] = (((mapinfo_valid[i] & lsu_res_valid[i]) & mapinfo[(i * 43) + 10]) & !lsu_res[i * 178]) & ((!mapinfo[(i * 43) + 5] & lsu_res[(i * 178) + 140]) || (mapinfo[(i * 43) + 5] & lsu_res[(i * 178) + 1]));
		end
		for (_gv_i_44 = 0; _gv_i_44 < 2; _gv_i_44 = _gv_i_44 + 1) begin : GET_RESULT
			localparam i = _gv_i_44;
			assign result[(i * 261) + 260-:32] = mapinfo[(i * 43) + 42-:32];
			assign result[(i * 261) + 228-:4] = mapinfo[(i * 43) + 9-:4];
			assign result[(i * 261) + 224-:128] = lsu_res[(i * 178) + 134-:128];
			assign result[(i * 261) + 96] = (!mapinfo[(i * 43) + 5] & lsu_res[(i * 178) + 140]) & (lsu_res[(i * 178) + 139-:5] == mapinfo[(i * 43) + 4-:5]);
			assign result[(i * 261) + 95-:16] = 'b0;
			assign result[(i * 261) + 79-:80] = 'b0;
			assign ff_tail_index[i * 5+:5] = lsu_res[(i * 178) + 6-:5];
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		trap_valid_rmp2rob = 'b0;
		trap_rob_entry_rmp2rob = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] j;
			for (j = 0; j < 2; j = j + 1)
				if ((lsu_res[j * 178] & lsu_res_valid[j]) & mapinfo_valid[j]) begin
					trap_valid_rmp2rob = 'b1;
					trap_rob_entry_rmp2rob = mapinfo[(j * 43) + 9-:4];
				end
		end
	end
	generate
		for (_gv_i_44 = 0; _gv_i_44 < 2; _gv_i_44 = _gv_i_44 + 1) begin : GET_POP
			localparam i = _gv_i_44;
			assign pop_mapinfo[i] = ((!lsu_res[i * 178] & result_valid[i]) & result_ready[i]) || (((lsu_res[i * 178] & mapinfo_valid[i]) & lsu_res_valid[i]) & trap_ready_rob2rmp);
			assign pop_lsu_res[i] = pop_mapinfo[i];
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
