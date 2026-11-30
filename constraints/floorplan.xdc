# Pblocks for the two Reconfigurable Partitions (Nexys A7-100T, clock region X0Y0)
# Height must cover whole clock-region rows (Y0:Y49 = one row).
create_pblock pblock_rp1
add_cells_to_pblock [get_pblocks pblock_rp1] [get_cells u_rp1]
resize_pblock [get_pblocks pblock_rp1] -add {SLICE_X10Y0:SLICE_X23Y49}
set_property RESET_AFTER_RECONFIG true [get_pblocks pblock_rp1]
set_property SNAPPING_MODE ROUTING     [get_pblocks pblock_rp1]
set_property CONTAIN_ROUTING true      [get_pblocks pblock_rp1]
set_property HD.RECONFIGURABLE true    [get_cells u_rp1]

create_pblock pblock_rp2
add_cells_to_pblock [get_pblocks pblock_rp2] [get_cells u_rp2]
resize_pblock [get_pblocks pblock_rp2] -add {SLICE_X28Y0:SLICE_X41Y49}
set_property RESET_AFTER_RECONFIG true [get_pblocks pblock_rp2]
set_property SNAPPING_MODE ROUTING     [get_pblocks pblock_rp2]
set_property CONTAIN_ROUTING true      [get_pblocks pblock_rp2]
set_property HD.RECONFIGURABLE true    [get_cells u_rp2]
