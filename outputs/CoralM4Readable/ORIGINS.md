# Coral M4 模块来源索引

范围为 chip.f 的 330 个设计文件，不含 sim 下的验证代码。按实现路径分组，模块数不代表面积占比。点击模块名可打开 Verilog。

## 手写或重组（10）

| 模块 | 目录 | 补充说明 |
| --- | --- | --- |
| [CoralM4](rtl/CoralM4.v) | rtl | 重组 CoreAxi.scala 的 AXI 顶层 |
| [M4Core](rtl/CoralM4/M4Core.v) | rtl/CoralM4 | 重组 Core.scala 的计算核心 |
| [Mlu](rtl/CoralM4/M4Core/SCore/Mlu.v) | rtl/CoralM4/M4Core/SCore | 按 scalar/Mlu.scala 手写，替代自动生成版 |
| [M4Control](rtl/CoralM4/M4Control.v) | rtl/CoralM4 | 按 CoreAxi.scala 重组 |
| [M4Debug](rtl/CoralM4/M4Debug.v) | rtl/CoralM4 | 按 CoreAxi.scala 重组 |
| [M4External](rtl/CoralM4/M4External.v) | rtl/CoralM4 | 按 CoreAxi.scala 重组 |
| [M4Fabric](rtl/CoralM4/M4Fabric.v) | rtl/CoralM4 | 按 CoreAxi.scala 重组 |
| [M4Host](rtl/CoralM4/M4Host.v) | rtl/CoralM4 | 按 CoreAxi.scala 重组 |
| [M4Memory](rtl/CoralM4/M4Memory.v) | rtl/CoralM4 | 按 CoreAxi.scala 重组 |
| [M4TileRetire](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/M4TileRetire.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt | 从 zvt.sv 提取的退休行选择逻辑 |

## 原 Verilog / SV（220）

| 模块 | 目录 | 补充说明 |
| --- | --- | --- |
| [Aligner_129BA](rtl/CoralM4/M4Core/SCore/LsuV3/Aligner_171_4/Aligner_129BA.v) | rtl/CoralM4/M4Core/SCore/LsuV3/Aligner_171_4 |  |
| [Aligner_A2951](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/RvvFrontEnd_B8E96/Aligner_A2951.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/RvvFrontEnd_B8E96 |  |
| [adder](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/adder.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [arb_round_robin](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/arb_round_robin.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [arb_round_robin_88DA4](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/arb_round_robin_88DA4.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div |  |
| [barrel_shifter](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/barrel_shifter.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [cdffr](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/cdffr.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [cdffr_0A44B](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/decode_ctrl/cdffr_0A44B.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/decode_ctrl |  |
| [cdffr_11373_7E1C7](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_04A72/cdffr_11373_7E1C7.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_04A72 |  |
| [cdffr_21D0E](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cdffr_21D0E.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [cdffr_32FC7](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/cdffr_32FC7.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [cdffr_516E9_3CA87](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/handshake_multistage_ctrl/cdffr_516E9_3CA87.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/handshake_multistage_ctrl |  |
| [cdffr_617CC](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cdffr_617CC.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [cdffr_619B1_5049D](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider/cdffr_619B1_5049D.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider |  |
| [cdffr_62329](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/cdffr_62329.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [cdffr_658CF](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/cdffr_658CF.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [cdffr_793AE](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cdffr_793AE.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [cdffr_86348](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/cdffr_86348.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [cdffr_9FE4B_7C73C](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_04A72/cdffr_9FE4B_7C73C.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_04A72 |  |
| [clz](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider/clz.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider |  |
| [control_mvp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/nrbd_nrsc_mvp/control_mvp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/nrbd_nrsc_mvp |  |
| [dff](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rob/dff.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rob |  |
| [div_sqrt_mvp_wrapper](library/div_sqrt_mvp_wrapper.v) | library |  |
| [div_sqrt_top_mvp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6 |  |
| [edff_04A19](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/edff_04A19.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder |  |
| [edff_0A9DE](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_0A9DE.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_14203_B75AB](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/edff_14203_B75AB.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk |  |
| [edff_2245F](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_2245F.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_24540_C29FE](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/arb_round_robin_88DA4/edff_24540_C29FE.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/arb_round_robin_88DA4 |  |
| [edff_24E3B](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/vrf/vrf_reg/edff_24E3B.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/vrf/vrf_reg |  |
| [edff_2E585](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/edff_2E585.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [edff_2d](library/edff_2d.v) | library |  |
| [edff_308E3_04E8E](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/handshake_ff_7FB7A_FA603/edff_308E3_04E8E.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/handshake_ff_7FB7A_FA603 |  |
| [edff_3594E](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/edff_3594E.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [edff_3770F](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/edff_3770F.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [edff_3A5D8](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation/edff_3A5D8.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation |  |
| [edff_56AC8](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/handshake_ff_5F6B9/edff_56AC8.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/handshake_ff_5F6B9 |  |
| [edff_59679](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_59679.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_612E3](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/edff_612E3.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [edff_6995A_D2FD9](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_int_lane/edff_6995A_D2FD9.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_int_lane |  |
| [edff_749BE](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_749BE.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_766F5](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane/edff_766F5.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane |  |
| [edff_7F4C4](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/edff_7F4C4.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [edff_81961](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/edff_81961.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array |  |
| [edff_841C7](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/edff_841C7.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [edff_8D3DA](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/edff_8D3DA.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit |  |
| [edff_9270B](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/edff_9270B.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder |  |
| [edff_A0ABF](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_A0ABF.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_A843A](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder_7ADD0/edff_A843A.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder_7ADD0 |  |
| [edff_AF91E_FAAC3](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/edff_AF91E_FAAC3.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk |  |
| [edff_B0664_2D17D](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_int_lane/edff_B0664_2D17D.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_int_lane |  |
| [edff_B6C8D_361DC](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/edff_B6C8D_361DC.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array |  |
| [edff_C4DB9_54E65](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/edff_C4DB9_54E65.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane |  |
| [edff_CA154](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation/handshake_ff_E3ED5/edff_CA154.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation/handshake_ff_E3ED5 |  |
| [edff_CA450](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_int_lane/edff_CA450.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_int_lane |  |
| [edff_CABA5](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/edff_CABA5.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit |  |
| [edff_D401E](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_D401E.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_E977D](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/edff_E977D.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [edff_E9D3D_66D1E](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/edff_E9D3D_66D1E.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane |  |
| [edff_EA5AF_BE687](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk_5717B_3B701/edff_EA5AF_BE687.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk_5717B_3B701 |  |
| [edff_F5176_829FA](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider/edff_F5176_829FA.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider |  |
| [fmalza](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fma_multi/fmalza.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fma_multi |  |
| [gated_clk_cell](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fpu_dp/gated_clk_cell.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fpu_dp |  |
| [handshake_ff_08A7A](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation/handshake_ff_08A7A.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation |  |
| [handshake_ff_5F6B9](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/handshake_ff_5F6B9.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [handshake_ff_7FB7A_FA603](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/handshake_ff_7FB7A_FA603.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block |  |
| [handshake_ff_E3ED5](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation/handshake_ff_E3ED5.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/permutation |  |
| [handshake_fifo](library/handshake_fifo.v) | library |  |
| [handshake_multistage_ctrl](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/handshake_multistage_ctrl.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder |  |
| [intdivider](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit/intdivider.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/div_unit |  |
| [iteration_div_sqrt_mvp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/nrbd_nrsc_mvp/control_mvp/iteration_div_sqrt_mvp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/nrbd_nrsc_mvp/control_mvp |  |
| [lzc](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/rr_arb_tree_A5EF3_ED1F7/lzc.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/rr_arb_tree_A5EF3_ED1F7 |  |
| [multi_fifo_04A72](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_04A72.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_057D7](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_057D7.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_1BD41](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rob/multi_fifo_1BD41.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rob |  |
| [multi_fifo_27F70](library/handshake_fifo/multi_fifo_27F70.v) | library/handshake_fifo |  |
| [multi_fifo_2C795](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/multi_fifo_2C795.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [multi_fifo_36B06](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_36B06.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_36D77](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_36D77.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_89CA6](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_89CA6.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_98AD6](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_98AD6.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_9990B](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/multi_fifo_9990B.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [multi_fifo_9C7A4](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rob/multi_fifo_9C7A4.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rob |  |
| [multi_fifo_A05F0](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_A05F0.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_ABB4F](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/multi_fifo_ABB4F.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [multi_fifo_C73F3](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_C73F3.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_C7E7C](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_C7E7C.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_CA2A0](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/multi_fifo_CA2A0.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [multi_fifo_F5294](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_F5294.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_F5B84](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_F5B84.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_FBDE4](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_FBDE4.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [multi_fifo_FE462](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/multi_fifo_FE462.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [norm_div_sqrt_mvp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/norm_div_sqrt_mvp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp |  |
| [nrbd_nrsc_mvp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/nrbd_nrsc_mvp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp |  |
| [pa_fdsu_ctrl](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_ctrl.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top |  |
| [pa_fdsu_ff1](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_prepare/pa_fdsu_ff1.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_prepare |  |
| [pa_fdsu_pack_single](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_pack_single.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top |  |
| [pa_fdsu_prepare](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_prepare.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top |  |
| [pa_fdsu_round_single](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_round_single.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top |  |
| [pa_fdsu_special](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_special.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top |  |
| [pa_fdsu_srt_single](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top/pa_fdsu_srt_single.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top |  |
| [pa_fdsu_top](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fdsu_top.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC |  |
| [pa_fpu_dp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fpu_dp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC |  |
| [pa_fpu_frbus](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fpu_frbus.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC |  |
| [pa_fpu_src_type](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fpu_dp/pa_fpu_src_type.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_th_32_3DF01_FC8AC/pa_fpu_dp |  |
| [preprocess_mvp](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp/preprocess_mvp.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/divsqrt_multi_E225A_B8CF6/div_sqrt_top_mvp |  |
| [priority_encoder_tree_node](library/priority_encoder_tree_node.v) | library |  |
| [rr_arb_tree_3ECCC_C4496](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/rr_arb_tree_3ECCC_C4496.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group |  |
| [rr_arb_tree_A5EF3_ED1F7](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/rr_arb_tree_A5EF3_ED1F7.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top |  |
| [RvvFrontEnd_B8E96](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/RvvFrontEnd_B8E96.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV | RvvFrontEnd.sv，重写异常优先级 |
| [ct_vfdsu_ctrl](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/ct_vfdsu_ctrl.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top |  |
| [ct_vfdsu_double](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/ct_vfdsu_double.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top |  |
| [ct_vfdsu_ff1](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/prepare/ct_vfdsu_ff1.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/prepare |  |
| [ct_vfdsu_pack](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/ct_vfdsu_pack.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double |  |
| [ct_vfdsu_prepare](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/ct_vfdsu_prepare.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double |  |
| [ct_vfdsu_round](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/ct_vfdsu_round.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double |  |
| [ct_vfdsu_scalar_dp](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/ct_vfdsu_scalar_dp.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top |  |
| [ct_vfdsu_srt](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/ct_vfdsu_srt.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double |  |
| [ct_vfdsu_srt_radix16_bound_table](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/srt/radix16/ct_vfdsu_srt_radix16_bound_table.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/srt/radix16 |  |
| [ct_vfdsu_srt_radix16_with_sqrt](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/srt/ct_vfdsu_srt_radix16_with_sqrt.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/top/double/srt |  |
| [ct_vfdsu_top](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64/ct_vfdsu_top.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/div64 |  |
| [fp_absaddsub](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/fp_absaddsub.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane |  |
| [fp_addfront](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane/fp_addfront.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane |  |
| [fp_align](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/fp_align.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane |  |
| [fp_classifier](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane/fp_addfront/fp_classifier.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane/fp_addfront |  |
| [fp_lza](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/fp_absaddsub/fp_lza.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/fp_absaddsub |  |
| [fp_mulfront](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane/fp_mulfront.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/mulbulk_fp_lane |  |
| [fp_rounding](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane/fp_rounding.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/adder_fp_lane |  |
| [fpnew_cast_multi_2E827_67072](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/fpnew_cast_multi_2E827_67072.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi |  |
| [fpnew_cast_multi_EAE5A](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fpnew_cast_multi_EAE5A.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [fpnew_classifier](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cast_multi_EAE5A/fpnew_classifier.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cast_multi_EAE5A |  |
| [fpnew_divsqrt_multi_E225A_B8CF6](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/fpnew_divsqrt_multi_E225A_B8CF6.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi |  |
| [fpnew_divsqrt_th_32_3DF01_FC8AC](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/fpnew_divsqrt_th_32_3DF01_FC8AC.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi |  |
| [fpnew_divsqrt_th_64_multi](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit/fpnew_divsqrt_th_64_multi.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/fdiv_unit |  |
| [fpnew_divsqrt_th_64_multi_6575A_19233](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/fpnew_divsqrt_th_64_multi_6575A_19233.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi |  |
| [fpnew_fma_EA93F](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/fmt/fpnew_fma_EA93F.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/fmt |  |
| [fpnew_fma_multi](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fpnew_fma_multi.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [fpnew_fma_multi_463D9](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/freduction/fpnew_fma_multi_463D9.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/freduction |  |
| [fpnew_fma_multi_B5D6B_2D261](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi/fpnew_fma_multi_B5D6B_2D261.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/multi |  |
| [fpnew_fma_multi_D4613](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fpnew_fma_multi_D4613.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [fpnew_noncomp](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fpnew_noncomp.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [fpnew_noncomp_4486B](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/fpnew_noncomp_4486B.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [fpnew_noncomp_7A6DD](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/freduction/fpnew_noncomp_7A6DD.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/freduction |  |
| [fpnew_noncomp_DE16F](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/fmt/fpnew_noncomp_DE16F.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/fmt |  |
| [fpnew_opgroup_block_37AAD](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/fpnew_opgroup_block_37AAD.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top |  |
| [fpnew_opgroup_fmt_slice_07650](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/fpnew_opgroup_fmt_slice_07650.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group |  |
| [fpnew_opgroup_multifmt_slice_23084](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group/fpnew_opgroup_multifmt_slice_23084.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/top/group |  |
| [fpnew_rounding](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cast_multi_EAE5A/fpnew_rounding.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/cast_multi_EAE5A |  |
| [fpnew_top](rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap/fpnew_top.v) | rtl/CoralM4/M4Core/SCore/FloatCore/FPWrap |  |
| [zvt](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend | zvt.sv，拆出 M4TileRetire |
| [zvt_ctrl](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_ctrl.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [zvt_mt](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_mt.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [zvt_mt_reg](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_mt/zvt_mt_reg.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_mt |  |
| [zvt_pe_adder](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/zvt_pe_adder.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block |  |
| [zvt_pe_adder_7ADD0](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/zvt_pe_adder_7ADD0.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block |  |
| [zvt_pe_adder_fp_lane](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/zvt_pe_adder_fp_lane.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder |  |
| [zvt_pe_adder_int_lane](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder/zvt_pe_adder_int_lane.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/adder |  |
| [zvt_pe_array](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_pe_array.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt |  |
| [zvt_pe_block](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/zvt_pe_block.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array |  |
| [zvt_pe_mulbulk](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/zvt_pe_mulbulk.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block |  |
| [zvt_pe_mulbulk_5717B_3B701](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/zvt_pe_mulbulk_5717B_3B701.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block |  |
| [zvt_pe_mulbulk_fp_lane](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/zvt_pe_mulbulk_fp_lane.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk |  |
| [zvt_pe_mulbulk_int_lane](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk/zvt_pe_mulbulk_int_lane.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/block/mulbulk |  |
| [RvvCore_AE56B](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RvvCore_AE56B.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap |  |
| [rvv_backend](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/rvv_backend.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV |  |
| [rvv_backend_alu](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_alu.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_alu_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/rvv_backend_alu_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu |  |
| [rvv_backend_alu_unit_addsub](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/rvv_backend_alu_unit_addsub.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [rvv_backend_alu_unit_execution_p1](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/rvv_backend_alu_unit_execution_p1.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [rvv_backend_alu_unit_mask](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/rvv_backend_alu_unit_mask.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [rvv_backend_alu_unit_mask_viota32](library/rvv_backend_alu_unit_mask_viota32.v) | library |  |
| [rvv_backend_alu_unit_mask_viota4](library/mask_viota32/rvv_backend_alu_unit_mask_viota4.v) | library/mask_viota32 |  |
| [rvv_backend_alu_unit_mask_viota7](library/mask_viota32/rvv_backend_alu_unit_mask_viota7.v) | library/mask_viota32 |  |
| [rvv_backend_alu_unit_other](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/rvv_backend_alu_unit_other.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [rvv_backend_alu_unit_shift](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit/rvv_backend_alu_unit_shift.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/alu/alu_unit |  |
| [rvv_backend_arb](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_arb.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_arb_slice](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/arb/rvv_backend_arb_slice.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/arb |  |
| [rvv_backend_decode](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_decode.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_decode_ctrl](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/rvv_backend_decode_ctrl.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2 |  |
| [rvv_backend_decode_de2](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_decode_de2.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_decode_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode/rvv_backend_decode_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode |  |
| [rvv_backend_decode_unit_ari](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode/decode_unit/rvv_backend_decode_unit_ari.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode/decode_unit |  |
| [rvv_backend_decode_unit_ari_de2](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/de2/rvv_backend_decode_unit_ari_de2.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/de2 |  |
| [rvv_backend_decode_unit_de2](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/rvv_backend_decode_unit_de2.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2 |  |
| [rvv_backend_decode_unit_lsu](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode/decode_unit/rvv_backend_decode_unit_lsu.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode/decode_unit |  |
| [rvv_backend_decode_unit_lsu_de2](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/de2/rvv_backend_decode_unit_lsu_de2.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/decode_de2/de2 |  |
| [rvv_backend_dispatch](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_dispatch.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_dispatch_bypass](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_bypass.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_dispatch_ctrl](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_ctrl.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_dispatch_operand](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_operand.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_dispatch_opr_byte_type](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_opr_byte_type.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_dispatch_raw_uop_rob](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_raw_uop_rob.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_dispatch_raw_uop_uop](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_raw_uop_uop.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_dispatch_structure_hazard](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch/rvv_backend_dispatch_structure_hazard.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/dispatch |  |
| [rvv_backend_div](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_div.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_div_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/rvv_backend_div_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div |  |
| [rvv_backend_falu](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_falu.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_falu_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/rvv_backend_falu_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu |  |
| [rvv_backend_fdiv_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div/rvv_backend_fdiv_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/div |  |
| [rvv_backend_fdiv_wrapper](library/rvv_backend_fdiv_wrapper.v) | library |  |
| [rvv_backend_freduction](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/rvv_backend_freduction.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit |  |
| [rvv_backend_lsu_remap](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_lsu_remap.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_mac_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/rvv_backend_mac_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac |  |
| [rvv_backend_mul_unit_mul8](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit/rvv_backend_mul_unit_mul8.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/mulmac/mac_unit |  |
| [rvv_backend_mulmac](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_mulmac.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_pmtrdt](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_pmtrdt.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_pmtrdt_unit](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/rvv_backend_pmtrdt_unit.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt |  |
| [rvv_backend_pmtrdt_unit_permutation](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/rvv_backend_pmtrdt_unit_permutation.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit |  |
| [rvv_backend_pmtrdt_unit_reduction](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/rvv_backend_pmtrdt_unit_reduction.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit |  |
| [rvv_backend_pmtrdt_unit_reduction_alu](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction/rvv_backend_pmtrdt_unit_reduction_alu.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/pmtrdt/pmtrdt_unit/reduction |  |
| [rvv_backend_retire](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_retire.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_retire_waw](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/retire/rvv_backend_retire_waw.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/retire |  |
| [rvv_backend_rob](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_rob.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend |  |
| [rvv_backend_sqrt7_rec7](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/rvv_backend_sqrt7_rec7.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [rvv_backend_sqrt7_rec7_70A14](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit/rvv_backend_sqrt7_rec7_70A14.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/falu/falu_unit |  |
| [rvv_backend_vrf](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/rvv_backend_vrf.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend | 依据 rvv_backend_vrf.sv 重写写口和读口 |
| [rvv_backend_vrf_reg](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/vrf/rvv_backend_vrf_reg.v) | rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/vrf |  |
| [ClockGate](rtl/CoralM4/M4Control/ClockGate.v) | rtl/CoralM4/M4Control |  |
| [RstSync](rtl/CoralM4/M4Control/RstSync.v) | rtl/CoralM4/M4Control |  |
| [Sram](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram/SRAM_1024x128/Sram.v) | rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram/SRAM_1024x128 | Sram.v，由 SramBlock.scala 引入 |

## Scala 内嵌 SV（3）

| 模块 | 目录 | 补充说明 |
| --- | --- | --- |
| [Aligner_171_4](rtl/CoralM4/M4Core/SCore/LsuV3/Aligner_171_4.v) | rtl/CoralM4/M4Core/SCore/LsuV3 | common/Aligner.scala |
| [FloatCoreWrapper](rtl/CoralM4/M4Core/SCore/FloatCore/FloatCoreWrapper.v) | rtl/CoralM4/M4Core/SCore/FloatCore | float/FloatCore.scala |
| [RvvCoreWrapper](rtl/CoralM4/M4Core/RvvCoreShim/RvvCoreWrapper.v) | rtl/CoralM4/M4Core/RvvCoreShim | rvv/RvvCore.scala |

## 本轮分层重构（5）

保留原端口、必要的实例接线与部分组合表达式。DispatchV2 复用指令编码及合法性判断，LsuSuperSlot 复用部分分段、异常和写回条件。

| 模块 | 目录 | 参考来源 |
| --- | --- | --- |
| [SCore](rtl/CoralM4/M4Core/SCore.v) | rtl/CoralM4/M4Core | hdl/chisel/src/coralnpu/scalar/SCore.scala |
| [DispatchV2](rtl/CoralM4/M4Core/SCore/DispatchV2.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Decode.scala |
| [LsuV3](rtl/CoralM4/M4Core/SCore/LsuV3.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Lsu.scala |
| [LsuSuperSlot](rtl/CoralM4/M4Core/SCore/LsuV3/LsuSuperSlot.v) | rtl/CoralM4/M4Core/SCore/LsuV3 | hdl/chisel/src/coralnpu/scalar/Lsu.scala |
| [RetirementBuffer](rtl/CoralM4/M4Core/SCore/RetirementBuffer.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/RetirementBuffer.scala |

## 前期功能改写与手写模板展开（92）

| 模块 | 目录 | 参考来源 |
| --- | --- | --- |
| [Arbiter2_AxiAddressGeneratorBeat](rtl/CoralM4/M4Host/AxiRead2TLUL/AxiAddressGenerator/Arbiter2_AxiAddressGeneratorBeat.v) | rtl/CoralM4/M4Host/AxiRead2TLUL/AxiAddressGenerator | 固定优先级仲裁模板 |
| [Arbiter2_CsrCmd](rtl/CoralM4/M4Core/SCore/Arbiter2_CsrCmd.v) | rtl/CoralM4/M4Core/SCore | 固定优先级仲裁模板 |
| [Arbiter2_TileLink_A_Channel](rtl/CoralM4/M4Control/TlulArbiter_3/Arbiter2_TileLink_A_Channel.v) | rtl/CoralM4/M4Control/TlulArbiter_3 | 固定优先级仲裁模板 |
| [Arbiter2_TileLink_D_Channel](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulRouter_4/Arbiter2_TileLink_D_Channel.v) | rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulRouter_4 | 固定优先级仲裁模板 |
| [Arbiter3_TileLink_A_Channel](rtl/CoralM4/M4External/ExtArbiter/Arbiter3_TileLink_A_Channel.v) | rtl/CoralM4/M4External/ExtArbiter | 固定优先级仲裁模板 |
| [Arbiter3_TileLink_D_Channel](rtl/CoralM4/M4Fabric/TlulRouter_11/Arbiter3_TileLink_D_Channel.v) | rtl/CoralM4/M4Fabric/TlulRouter_11 | 固定优先级仲裁模板 |
| [Arbiter4_TileLink_A_Channel](rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulArbiter/Arbiter4_TileLink_A_Channel.v) | rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulArbiter | 固定优先级仲裁模板 |
| [Arbiter4_TileLink_D_Channel](rtl/CoralM4/M4Fabric/TlulRouter_12/Arbiter4_TileLink_D_Channel.v) | rtl/CoralM4/M4Fabric/TlulRouter_12 | 固定优先级仲裁模板 |
| [Arbiter5_RegfileWriteDataIO](rtl/CoralM4/M4Core/SCore/Arbiter5_RegfileWriteDataIO.v) | rtl/CoralM4/M4Core/SCore | 固定优先级仲裁模板 |
| [Arbiter5_TileLink_A_Channel](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulArbiter_2/Arbiter5_TileLink_A_Channel.v) | rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulArbiter_2 | 固定优先级仲裁模板 |
| [CircularBufferMulti](rtl/CoralM4/M4Core/SCore/UncachedFetch/InstructionBuffer/CircularBufferMulti.v) | rtl/CoralM4/M4Core/SCore/UncachedFetch/InstructionBuffer | hdl/chisel/src/common/CircularBufferMulti.scala |
| [CircularBufferMulti_1](rtl/CoralM4/M4Core/SCore/LsuV3/CircularBufferMulti_1.v) | rtl/CoralM4/M4Core/SCore/LsuV3 | hdl/chisel/src/common/CircularBufferMulti.scala |
| [CircularBufferMulti_2](rtl/CoralM4/M4Core/SCore/RetirementBuffer/CircularBufferMulti_2.v) | rtl/CoralM4/M4Core/SCore/RetirementBuffer | hdl/chisel/src/common/CircularBufferMulti.scala |
| [CoralNPURRArbiter](rtl/CoralM4/M4Debug/CoralNPURRArbiter.v) | rtl/CoralM4/M4Debug | hdl/chisel/src/common/CoralNPUArbiter.scala |
| [CoralNPURRArbiter_1](rtl/CoralM4/M4External/TLUL2Axi/CoralNPURRArbiter_1.v) | rtl/CoralM4/M4External/TLUL2Axi | hdl/chisel/src/common/CoralNPUArbiter.scala |
| [IndexAllocatorShifting](rtl/CoralM4/M4Core/SCore/UncachedFetch/Fetcher/IndexAllocatorShifting.v) | rtl/CoralM4/M4Core/SCore/UncachedFetch/Fetcher | hdl/chisel/src/common/IndexAllocator.scala |
| [IndexAllocatorShifting_1](rtl/CoralM4/M4Core/SCore/LsuV3/LsuSuperSlot/IndexAllocatorShifting_1.v) | rtl/CoralM4/M4Core/SCore/LsuV3/LsuSuperSlot | hdl/chisel/src/common/IndexAllocator.scala |
| [Queue1_AxiAddress](rtl/CoralM4/M4External/TLUL2Axi/Queue1_AxiAddress.v) | rtl/CoralM4/M4External/TLUL2Axi | 通用队列模板 |
| [Queue1_AxiAddressGeneratorBeat](rtl/CoralM4/M4Host/AxiRead2TLUL/AxiAddressGenerator/Queue1_AxiAddressGeneratorBeat.v) | rtl/CoralM4/M4Host/AxiRead2TLUL/AxiAddressGenerator | 通用队列模板 |
| [Queue1_AxiWriteData](rtl/CoralM4/M4External/TLUL2Axi/Queue1_AxiWriteData.v) | rtl/CoralM4/M4External/TLUL2Axi | 通用队列模板 |
| [Queue1_DebugModuleReqIO](rtl/CoralM4/M4Debug/DebugModule/Queue1_DebugModuleReqIO.v) | rtl/CoralM4/M4Debug/DebugModule | 通用队列模板 |
| [Queue1_DebugModuleRspIO](rtl/CoralM4/M4Control/CoreTlulCSR/Queue1_DebugModuleRspIO.v) | rtl/CoralM4/M4Control/CoreTlulCSR | 通用队列模板 |
| [Queue1_FloatInstruction](rtl/CoralM4/M4Core/SCore/FloatCore/Queue1_FloatInstruction.v) | rtl/CoralM4/M4Core/SCore/FloatCore | 通用队列模板 |
| [Queue1_TileLink_D_ChannelBase](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram/RawTlulToSram/Queue1_TileLink_D_ChannelBase.v) | rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram/RawTlulToSram | 通用队列模板 |
| [Queue1_TileLink_D_ChannelBase_2](rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2/RawTlulToSram_2/Queue1_TileLink_D_ChannelBase_2.v) | rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2/RawTlulToSram_2 | 通用队列模板 |
| [Queue1_UInt1](rtl/CoralM4/M4Debug/Queue1_UInt1.v) | rtl/CoralM4/M4Debug | 通用队列模板 |
| [Queue1_UInt3](rtl/CoralM4/M4Core/SCore/LsuV3/LsuSuperSlot/Queue1_UInt3.v) | rtl/CoralM4/M4Core/SCore/LsuV3/LsuSuperSlot | 通用队列模板 |
| [Queue2_RegfileWriteDataIO](rtl/CoralM4/M4Core/SCore/FloatCore/Queue2_RegfileWriteDataIO.v) | rtl/CoralM4/M4Core/SCore/FloatCore | 通用队列模板 |
| [Queue2_TileLink_A_ChannelBase](rtl/CoralM4/M4External/TLUL2Axi/Queue2_TileLink_A_ChannelBase.v) | rtl/CoralM4/M4External/TLUL2Axi | 通用队列模板 |
| [Queue2_TileLink_D_Channel](rtl/CoralM4/M4Fabric/CoreDomainTlulBridge/Queue2_TileLink_D_Channel.v) | rtl/CoralM4/M4Fabric/CoreDomainTlulBridge | 通用队列模板 |
| [Queue2_TileLink_D_ChannelBase](rtl/CoralM4/M4External/TLUL2Axi/Queue2_TileLink_D_ChannelBase.v) | rtl/CoralM4/M4External/TLUL2Axi | 通用队列模板 |
| [Queue8_TxInfo](rtl/CoralM4/M4External/TLUL2Axi/Queue8_TxInfo.v) | rtl/CoralM4/M4External/TLUL2Axi | 通用队列模板 |
| [ram_2x135](rtl/CoralM4/M4Fabric/CoreDomainTlulBridge/Queue2_TileLink_D_Channel/ram_2x135.v) | rtl/CoralM4/M4Fabric/CoreDomainTlulBridge/Queue2_TileLink_D_Channel | 沿用基准端口 |
| [ram_2x146](rtl/CoralM4/M4External/TLUL2Axi/Queue2_TileLink_D_ChannelBase/ram_2x146.v) | rtl/CoralM4/M4External/TLUL2Axi/Queue2_TileLink_D_ChannelBase | 沿用基准端口 |
| [ram_2x193](rtl/CoralM4/M4External/TLUL2Axi/Queue2_TileLink_A_ChannelBase/ram_2x193.v) | rtl/CoralM4/M4External/TLUL2Axi/Queue2_TileLink_A_ChannelBase | 沿用基准端口 |
| [ram_2x37](rtl/CoralM4/M4Core/SCore/FloatCore/Queue2_RegfileWriteDataIO/ram_2x37.v) | rtl/CoralM4/M4Core/SCore/FloatCore/Queue2_RegfileWriteDataIO | 沿用基准端口 |
| [ram_size_8x4](rtl/CoralM4/M4External/TLUL2Axi/Queue8_TxInfo/ram_size_8x4.v) | rtl/CoralM4/M4External/TLUL2Axi/Queue8_TxInfo | 沿用基准端口 |
| [FRegfile](rtl/CoralM4/M4Core/SCore/FRegfile.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/FRegfile.scala |
| [FloatCore](rtl/CoralM4/M4Core/SCore/FloatCore.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/float/FloatCore.scala |
| [Alu](rtl/CoralM4/M4Core/SCore/Alu.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Alu.scala |
| [Bru](rtl/CoralM4/M4Core/SCore/Bru.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Bru.scala |
| [Bru_1](rtl/CoralM4/M4Core/SCore/Bru_1.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Bru.scala |
| [Csr](rtl/CoralM4/M4Core/SCore/Csr.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Csr.scala |
| [Dvu](rtl/CoralM4/M4Core/SCore/Dvu.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Dvu.scala |
| [FaultManager](rtl/CoralM4/M4Core/SCore/FaultManager.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/FaultManager.scala |
| [FetchControl](rtl/CoralM4/M4Core/SCore/UncachedFetch/FetchControl.v) | rtl/CoralM4/M4Core/SCore/UncachedFetch | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [FetchReorderBuffer](rtl/CoralM4/M4Core/SCore/UncachedFetch/Fetcher/FetchReorderBuffer.v) | rtl/CoralM4/M4Core/SCore/UncachedFetch/Fetcher | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [Fetcher](rtl/CoralM4/M4Core/SCore/UncachedFetch/Fetcher.v) | rtl/CoralM4/M4Core/SCore/UncachedFetch | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [InstructionBuffer](rtl/CoralM4/M4Core/SCore/UncachedFetch/InstructionBuffer.v) | rtl/CoralM4/M4Core/SCore/UncachedFetch | hdl/chisel/src/common/InstructionBuffer.scala |
| [Regfile](rtl/CoralM4/M4Core/SCore/Regfile.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/Regfile.scala |
| [UncachedFetch](rtl/CoralM4/M4Core/SCore/UncachedFetch.v) | rtl/CoralM4/M4Core/SCore | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [RvvCoreShim](rtl/CoralM4/M4Core/RvvCoreShim.v) | rtl/CoralM4/M4Core | hdl/chisel/src/coralnpu/rvv/RvvCore.scala |
| [AxiAddressGenerator](rtl/CoralM4/M4Host/AxiRead2TLUL/AxiAddressGenerator.v) | rtl/CoralM4/M4Host/AxiRead2TLUL | hdl/chisel/src/bus/AxiAddressGenerator.scala |
| [AxiRead2TLUL](rtl/CoralM4/M4Host/AxiRead2TLUL.v) | rtl/CoralM4/M4Host | hdl/chisel/src/bus/AxiRead2TLUL.scala |
| [AxiWrite2TLUL](rtl/CoralM4/M4Host/AxiWrite2TLUL.v) | rtl/CoralM4/M4Host | hdl/chisel/src/bus/AxiWrite2TLUL.scala |
| [BankedDtcm](rtl/CoralM4/M4Memory/BankedDtcm.v) | rtl/CoralM4/M4Memory | hdl/chisel/src/coralnpu/BankedDtcm.scala |
| [BankedItcm](rtl/CoralM4/M4Memory/BankedItcm.v) | rtl/CoralM4/M4Memory | hdl/chisel/src/coralnpu/BankedItcm.scala |
| [CoreDomainTlulBridge](rtl/CoralM4/M4Fabric/CoreDomainTlulBridge.v) | rtl/CoralM4/M4Fabric | hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala |
| [CoreDomainTlulBridge_1](rtl/CoralM4/M4Fabric/CoreDomainTlulBridge_1.v) | rtl/CoralM4/M4Fabric | hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala |
| [CoreTlulCSR](rtl/CoralM4/M4Control/CoreTlulCSR.v) | rtl/CoralM4/M4Control | hdl/chisel/src/coralnpu/CoreTlulCSR.scala |
| [DebugModule](rtl/CoralM4/M4Debug/DebugModule.v) | rtl/CoralM4/M4Debug | hdl/chisel/src/coralnpu/scalar/Debug.scala |
| [ExtArbiter](rtl/CoralM4/M4External/ExtArbiter.v) | rtl/CoralM4/M4External | hdl/chisel/src/coralnpu/CoreAxi.scala |
| [RawTlulErrorResponder](rtl/CoralM4/M4Fabric/TlulRouter_11/RawTlulErrorResponder.v) | rtl/CoralM4/M4Fabric/TlulRouter_11 | hdl/chisel/src/bus/RawTlulErrorResponder.scala |
| [RawTlulSram](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram.v) | rtl/CoralM4/M4Memory/BankedDtcm | hdl/chisel/src/soc/RawTlulSram.scala |
| [RawTlulSram_1](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram_1.v) | rtl/CoralM4/M4Memory/BankedDtcm | hdl/chisel/src/soc/RawTlulSram.scala |
| [RawTlulSram_2](rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2.v) | rtl/CoralM4/M4Memory/BankedItcm | hdl/chisel/src/soc/RawTlulSram.scala |
| [RawTlulToSram](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram/RawTlulToSram.v) | rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram | hdl/chisel/src/bus/RawTlulToSram.scala |
| [RawTlulToSram_2](rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2/RawTlulToSram_2.v) | rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2 | hdl/chisel/src/bus/RawTlulToSram.scala |
| [Router](rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulRouter/Router.v) | rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulRouter | hdl/chisel/src/common/Router.scala |
| [Router_11](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulArbiter_2/Router_11.v) | rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulArbiter_2 | hdl/chisel/src/common/Router.scala |
| [Router_12](rtl/CoralM4/M4Host/TlulRouter_9/Router_12.v) | rtl/CoralM4/M4Host/TlulRouter_9 | hdl/chisel/src/common/Router.scala |
| [Router_14](rtl/CoralM4/M4Control/TlulArbiter_3/Router_14.v) | rtl/CoralM4/M4Control/TlulArbiter_3 | hdl/chisel/src/common/Router.scala |
| [Router_15](rtl/CoralM4/M4Fabric/TlulRouter_11/Router_15.v) | rtl/CoralM4/M4Fabric/TlulRouter_11 | hdl/chisel/src/common/Router.scala |
| [Router_16](rtl/CoralM4/M4Fabric/TlulRouter_12/Router_16.v) | rtl/CoralM4/M4Fabric/TlulRouter_12 | hdl/chisel/src/common/Router.scala |
| [Router_17](rtl/CoralM4/M4Fabric/TlulRouter_13/Router_17.v) | rtl/CoralM4/M4Fabric/TlulRouter_13 | hdl/chisel/src/common/Router.scala |
| [Router_4](rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulArbiter/Router_4.v) | rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulArbiter | hdl/chisel/src/common/Router.scala |
| [Router_6](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulRouter_4/Router_6.v) | rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulRouter_4 | hdl/chisel/src/common/Router.scala |
| [SRAM_1024x128](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram/SRAM_1024x128.v) | rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram | 沿用基准端口 |
| [SRAM_1024x128_1](rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram_1/SRAM_1024x128_1.v) | rtl/CoralM4/M4Memory/BankedDtcm/RawTlulSram_1 | 沿用基准端口 |
| [SRAM_512x128](rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2/SRAM_512x128.v) | rtl/CoralM4/M4Memory/BankedItcm/RawTlulSram_2 | 沿用基准端口 |
| [TLUL2Axi](rtl/CoralM4/M4External/TLUL2Axi.v) | rtl/CoralM4/M4External | hdl/chisel/src/bus/TLUL2Axi.scala |
| [TlulArbiter](rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulArbiter.v) | rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar | hdl/chisel/src/bus/TlulArbiter.scala |
| [TlulArbiter_2](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulArbiter_2.v) | rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1 | hdl/chisel/src/bus/TlulArbiter.scala |
| [TlulArbiter_3](rtl/CoralM4/M4Control/TlulArbiter_3.v) | rtl/CoralM4/M4Control | hdl/chisel/src/bus/TlulArbiter.scala |
| [TlulLocalXbar](rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar.v) | rtl/CoralM4/M4Memory/BankedDtcm | hdl/chisel/src/bus/TlulLocalXbar.scala |
| [TlulLocalXbar_1](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1.v) | rtl/CoralM4/M4Memory/BankedItcm | hdl/chisel/src/bus/TlulLocalXbar.scala |
| [TlulRouter](rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar/TlulRouter.v) | rtl/CoralM4/M4Memory/BankedDtcm/TlulLocalXbar | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_11](rtl/CoralM4/M4Fabric/TlulRouter_11.v) | rtl/CoralM4/M4Fabric | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_12](rtl/CoralM4/M4Fabric/TlulRouter_12.v) | rtl/CoralM4/M4Fabric | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_13](rtl/CoralM4/M4Fabric/TlulRouter_13.v) | rtl/CoralM4/M4Fabric | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_4](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1/TlulRouter_4.v) | rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1 | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_9](rtl/CoralM4/M4Host/TlulRouter_9.v) | rtl/CoralM4/M4Host | hdl/chisel/src/bus/TlulRouter.scala |
