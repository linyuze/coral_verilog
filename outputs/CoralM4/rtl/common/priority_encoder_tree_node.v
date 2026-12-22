// 原始实现  hdl/verilog/rvv/common/priority_encoder_tree.sv
// 直接子实例  priority_encoder_tree_node ×2
// CoralNPU M4 | priority_encoder_tree_node | SV → Verilog
module priority_encoder_tree_node (
	in_data,
	out_onehot,
	out_index,
	out_valid
);
	parameter signed [31:0] WIDTH = 128;
	parameter signed [31:0] IDX_WIDTH = (WIDTH > 1 ? $clog2(WIDTH) : 1);
	input wire [WIDTH - 1:0] in_data;
	output wire [WIDTH - 1:0] out_onehot;
	output wire [IDX_WIDTH - 1:0] out_index;
	output wire out_valid;
	generate
		if (WIDTH == 2) begin : gen_base2
			assign out_valid = in_data[0] | in_data[1];
			assign out_index[0] = ~in_data[0] & in_data[1];
			assign out_onehot[0] = in_data[0];
			assign out_onehot[1] = ~in_data[0] & in_data[1];
		end
		else if (WIDTH > 2) begin : gen_recurse
			localparam signed [31:0] Half = WIDTH / 2;
			localparam signed [31:0] SubIdx = $clog2(Half);
			wire [Half - 1:0] oh_lo;
			wire [Half - 1:0] oh_hi;
			wire [SubIdx - 1:0] idx_lo;
			wire [SubIdx - 1:0] idx_hi;
			wire val_lo;
			wire val_hi;
			priority_encoder_tree_node #(.WIDTH(Half)) u_lo(
				.in_data(in_data[Half - 1:0]),
				.out_onehot(oh_lo),
				.out_index(idx_lo),
				.out_valid(val_lo)
			);
			priority_encoder_tree_node #(.WIDTH(Half)) u_hi(
				.in_data(in_data[WIDTH - 1:Half]),
				.out_onehot(oh_hi),
				.out_index(idx_hi),
				.out_valid(val_hi)
			);
			assign out_valid = val_lo | val_hi;
			assign out_index[IDX_WIDTH - 1] = ~val_lo & val_hi;
			assign out_index[IDX_WIDTH - 2:0] = (val_lo ? idx_lo : idx_hi);
			assign out_onehot = {(val_lo ? {Half {1'b0}} : oh_hi), oh_lo};
		end
		else begin : gen_base1
			assign out_valid = in_data[0];
			assign out_index[0] = 1'b0;
			assign out_onehot[0] = in_data[0];
		end
	endgenerate
endmodule
