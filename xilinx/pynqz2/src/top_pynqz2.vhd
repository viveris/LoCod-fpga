--                     __            ___             _ 
--                    / /    ___    / __\  ___    __| |
--                   / /    / _ \  / /    / _ \  / _` |
--                  / /___ | (_) |/ /___ | (_) || (_| |
--                  \____/  \___/ \____/  \___/  \__,_|
--
--            ***********************************************
--                             LoCod Project
--                 URL: https://github.com/viveris/LoCod
--            ***********************************************
--                 Copyright © 2024 Viveris Technologies
--
--                  Developed in partnership with CNES
--              (DTN/TVO/ET: On-Board Data Handling Office)
--
--  This file is part of the LoCod framework.
--
--  The LoCod framework is free software; you can redistribute it and/or modify
--  it under the terms of the GNU General Public License as published by
--  the Free Software Foundation; either version 3 of the License, or
--  (at your option) any later version.
--
--  This program is distributed in the hope that it will be useful,
--  but WITHOUT ANY WARRANTY; without even the implied warranty of
--  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
--  GNU General Public License for more details.
--
--  You should have received a copy of the GNU General Public License
--  along with this program.  If not, see <http://www.gnu.org/licenses/>.
--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;

use work.locod_pkg.all;

entity top_pynqz2 is
port (
    led : out STD_LOGIC_VECTOR(3 downto 0);
    ar  : inout STD_LOGIC_VECTOR(13 downto 0);
    a  : inout STD_LOGIC_VECTOR(5 downto 0);
    rpio : inout STD_LOGIC_VECTOR(24 downto 0)
);
end top_pynqz2;

architecture Behavioral of top_pynqz2 is

constant FCLK0_FREQ         : integer := 100000000;
constant S_AXI_ADDR_WIDTH   : integer := 32;
constant S_AXI_DATA_WIDTH   : integer := 32;
constant S_AXI_ID_WIDTH     : integer := 12;
constant M_AXI_ADDR_WIDTH   : integer := 32;
constant M_AXI_DATA_WIDTH   : integer := 32;
constant M_AXI_ID_WIDTH     : integer := 6;
constant BASE_ADDRESS       : std_logic_vector(AXIL_ADDR_WIDTH-1 downto 0) := x"43C00000";

signal counter              : integer := 0;

signal clk                  : std_logic;
signal clk_1hz              : std_logic;
signal peripheral_rstn      : std_logic_vector(0 downto 0);

-- AWLEN/ARLEN seen by the PS7 (4 bits) on the control path (M_AXI_GP0)
signal S_AXI_awlen_ps : std_logic_vector(3 downto 0);
signal S_AXI_arlen_ps : std_logic_vector(3 downto 0);

-- AWLOCK/ARLOCK seen by the PS7 (2 bits) on the control path (M_AXI_GP0)
signal S_AXI_awlock_ps : std_logic_vector(1 downto 0);
signal S_AXI_arlock_ps : std_logic_vector(1 downto 0);

-- AWLEN/ARLEN seen by LoCod (8 bits)
signal S_AXI_awlen : std_logic_vector(7 downto 0);
signal S_AXI_arlen : std_logic_vector(7 downto 0);

-- AWLOCK/ARLOCK seen by LoCod (1 bit)
signal S_AXI_awlock : std_logic;
signal S_AXI_arlock : std_logic;

signal S_AXI_awid           : std_logic_vector(S_AXI_ID_WIDTH-1 downto 0);
signal S_AXI_awaddr         : std_logic_vector(S_AXI_ADDR_WIDTH-1 downto 0);

--signal S_AXI_awlen          : std_logic_vector(3 downto 0);

signal S_AXI_awsize         : std_logic_vector(2 downto 0);
signal S_AXI_awburst        : std_logic_vector(1 downto 0);

--signal S_AXI_awlock         : std_logic_vector(1 downto 0);

signal S_AXI_awcache        : std_logic_vector(3 downto 0);
signal S_AXI_awprot         : std_logic_vector(2 downto 0);
signal S_AXI_awqos          : std_logic_vector(3 downto 0);
signal S_AXI_awvalid        : std_logic;
signal S_AXI_awready        : std_logic;
signal S_AXI_wdata          : std_logic_vector(S_AXI_DATA_WIDTH-1 downto 0);
signal S_AXI_wstrb          : std_logic_vector((S_AXI_DATA_WIDTH/8)-1 downto 0);
signal S_AXI_wlast          : std_logic;
signal S_AXI_wvalid         : std_logic;
signal S_AXI_wready         : std_logic;
signal S_AXI_bid            : std_logic_vector(S_AXI_ID_WIDTH-1 downto 0);
signal S_AXI_bresp          : std_logic_vector(1 downto 0);
signal S_AXI_bvalid         : std_logic;
signal S_AXI_bready         : std_logic;
signal S_AXI_arid  	        : std_logic_vector(S_AXI_ID_WIDTH-1 downto 0);
signal S_AXI_araddr         : std_logic_vector(S_AXI_ADDR_WIDTH-1 downto 0);

--signal S_AXI_arlen          : std_logic_vector(3 downto 0);

signal S_AXI_arsize         : std_logic_vector(2 downto 0);
signal S_AXI_arburst        : std_logic_vector(1 downto 0);

--signal S_AXI_arlock         : std_logic_vector(1 downto 0);

signal S_AXI_arcache        : std_logic_vector(3 downto 0);
signal S_AXI_arprot         : std_logic_vector(2 downto 0);
signal S_AXI_arqos          : std_logic_vector(3 downto 0);
signal S_AXI_arvalid        : std_logic;
signal S_AXI_arready        : std_logic;
signal S_AXI_rid 	        : std_logic_vector(S_AXI_ID_WIDTH-1 downto 0);
signal S_AXI_rdata          : std_logic_vector(S_AXI_DATA_WIDTH-1 downto 0);
signal S_AXI_rresp          : std_logic_vector(1 downto 0);
signal S_AXI_rlast          : std_logic;
signal S_AXI_rvalid         : std_logic;
signal S_AXI_rready         : std_logic;

signal top_gpio_rtl_0_tri_i : std_logic_vector ( 31 downto 0 );
signal top_gpio_rtl_0_tri_o : std_logic_vector ( 31 downto 0 );
signal top_gpio_rtl_0_tri_t : std_logic_vector ( 31 downto 0 );
signal top_gpio_rtl_1_tri_i : std_logic_vector ( 31 downto 0 );
signal top_gpio_rtl_1_tri_o : std_logic_vector ( 31 downto 0 );
signal top_gpio_rtl_1_tri_t : std_logic_vector ( 31 downto 0 );

-- Accelerator AXI4 buses: locod_top (M<n>_AXI_*) <-> block design (S_AXI_ACC<n>_*).
-- Number of accelerators: 8. It has to match the number of M<n>_AXI_* port sets of locod_top
-- and the NB_ACC variable of create_bd_soc_wrapper_pynqz2.tcl.
signal acc0_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc0_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc0_awlen    : std_logic_vector(8-1 downto 0);
signal acc0_awsize   : std_logic_vector(3-1 downto 0);
signal acc0_awburst  : std_logic_vector(2-1 downto 0);
signal acc0_awlock   : std_logic_vector(1-1 downto 0);
signal acc0_awcache  : std_logic_vector(4-1 downto 0);
signal acc0_awprot   : std_logic_vector(3-1 downto 0);
signal acc0_awqos    : std_logic_vector(4-1 downto 0);
signal acc0_awvalid  : std_logic;
signal acc0_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc0_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc0_wlast    : std_logic;
signal acc0_wvalid   : std_logic;
signal acc0_bready   : std_logic;
signal acc0_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc0_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc0_arlen    : std_logic_vector(8-1 downto 0);
signal acc0_arsize   : std_logic_vector(3-1 downto 0);
signal acc0_arburst  : std_logic_vector(2-1 downto 0);
signal acc0_arlock   : std_logic_vector(1-1 downto 0);
signal acc0_arcache  : std_logic_vector(4-1 downto 0);
signal acc0_arprot   : std_logic_vector(3-1 downto 0);
signal acc0_arqos    : std_logic_vector(4-1 downto 0);
signal acc0_arvalid  : std_logic;
signal acc0_rready   : std_logic;
signal acc0_awready  : std_logic;
signal acc0_wready   : std_logic;
signal acc0_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc0_bresp    : std_logic_vector(2-1 downto 0);
signal acc0_bvalid   : std_logic;
signal acc0_arready  : std_logic;
signal acc0_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc0_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc0_rresp    : std_logic_vector(2-1 downto 0);
signal acc0_rlast    : std_logic;
signal acc0_rvalid   : std_logic;

signal acc1_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc1_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc1_awlen    : std_logic_vector(8-1 downto 0);
signal acc1_awsize   : std_logic_vector(3-1 downto 0);
signal acc1_awburst  : std_logic_vector(2-1 downto 0);
signal acc1_awlock   : std_logic_vector(1-1 downto 0);
signal acc1_awcache  : std_logic_vector(4-1 downto 0);
signal acc1_awprot   : std_logic_vector(3-1 downto 0);
signal acc1_awqos    : std_logic_vector(4-1 downto 0);
signal acc1_awvalid  : std_logic;
signal acc1_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc1_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc1_wlast    : std_logic;
signal acc1_wvalid   : std_logic;
signal acc1_bready   : std_logic;
signal acc1_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc1_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc1_arlen    : std_logic_vector(8-1 downto 0);
signal acc1_arsize   : std_logic_vector(3-1 downto 0);
signal acc1_arburst  : std_logic_vector(2-1 downto 0);
signal acc1_arlock   : std_logic_vector(1-1 downto 0);
signal acc1_arcache  : std_logic_vector(4-1 downto 0);
signal acc1_arprot   : std_logic_vector(3-1 downto 0);
signal acc1_arqos    : std_logic_vector(4-1 downto 0);
signal acc1_arvalid  : std_logic;
signal acc1_rready   : std_logic;
signal acc1_awready  : std_logic;
signal acc1_wready   : std_logic;
signal acc1_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc1_bresp    : std_logic_vector(2-1 downto 0);
signal acc1_bvalid   : std_logic;
signal acc1_arready  : std_logic;
signal acc1_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc1_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc1_rresp    : std_logic_vector(2-1 downto 0);
signal acc1_rlast    : std_logic;
signal acc1_rvalid   : std_logic;

signal acc2_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc2_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc2_awlen    : std_logic_vector(8-1 downto 0);
signal acc2_awsize   : std_logic_vector(3-1 downto 0);
signal acc2_awburst  : std_logic_vector(2-1 downto 0);
signal acc2_awlock   : std_logic_vector(1-1 downto 0);
signal acc2_awcache  : std_logic_vector(4-1 downto 0);
signal acc2_awprot   : std_logic_vector(3-1 downto 0);
signal acc2_awqos    : std_logic_vector(4-1 downto 0);
signal acc2_awvalid  : std_logic;
signal acc2_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc2_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc2_wlast    : std_logic;
signal acc2_wvalid   : std_logic;
signal acc2_bready   : std_logic;
signal acc2_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc2_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc2_arlen    : std_logic_vector(8-1 downto 0);
signal acc2_arsize   : std_logic_vector(3-1 downto 0);
signal acc2_arburst  : std_logic_vector(2-1 downto 0);
signal acc2_arlock   : std_logic_vector(1-1 downto 0);
signal acc2_arcache  : std_logic_vector(4-1 downto 0);
signal acc2_arprot   : std_logic_vector(3-1 downto 0);
signal acc2_arqos    : std_logic_vector(4-1 downto 0);
signal acc2_arvalid  : std_logic;
signal acc2_rready   : std_logic;
signal acc2_awready  : std_logic;
signal acc2_wready   : std_logic;
signal acc2_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc2_bresp    : std_logic_vector(2-1 downto 0);
signal acc2_bvalid   : std_logic;
signal acc2_arready  : std_logic;
signal acc2_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc2_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc2_rresp    : std_logic_vector(2-1 downto 0);
signal acc2_rlast    : std_logic;
signal acc2_rvalid   : std_logic;

signal acc3_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc3_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc3_awlen    : std_logic_vector(8-1 downto 0);
signal acc3_awsize   : std_logic_vector(3-1 downto 0);
signal acc3_awburst  : std_logic_vector(2-1 downto 0);
signal acc3_awlock   : std_logic_vector(1-1 downto 0);
signal acc3_awcache  : std_logic_vector(4-1 downto 0);
signal acc3_awprot   : std_logic_vector(3-1 downto 0);
signal acc3_awqos    : std_logic_vector(4-1 downto 0);
signal acc3_awvalid  : std_logic;
signal acc3_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc3_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc3_wlast    : std_logic;
signal acc3_wvalid   : std_logic;
signal acc3_bready   : std_logic;
signal acc3_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc3_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc3_arlen    : std_logic_vector(8-1 downto 0);
signal acc3_arsize   : std_logic_vector(3-1 downto 0);
signal acc3_arburst  : std_logic_vector(2-1 downto 0);
signal acc3_arlock   : std_logic_vector(1-1 downto 0);
signal acc3_arcache  : std_logic_vector(4-1 downto 0);
signal acc3_arprot   : std_logic_vector(3-1 downto 0);
signal acc3_arqos    : std_logic_vector(4-1 downto 0);
signal acc3_arvalid  : std_logic;
signal acc3_rready   : std_logic;
signal acc3_awready  : std_logic;
signal acc3_wready   : std_logic;
signal acc3_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc3_bresp    : std_logic_vector(2-1 downto 0);
signal acc3_bvalid   : std_logic;
signal acc3_arready  : std_logic;
signal acc3_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc3_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc3_rresp    : std_logic_vector(2-1 downto 0);
signal acc3_rlast    : std_logic;
signal acc3_rvalid   : std_logic;

signal acc4_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc4_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc4_awlen    : std_logic_vector(8-1 downto 0);
signal acc4_awsize   : std_logic_vector(3-1 downto 0);
signal acc4_awburst  : std_logic_vector(2-1 downto 0);
signal acc4_awlock   : std_logic_vector(1-1 downto 0);
signal acc4_awcache  : std_logic_vector(4-1 downto 0);
signal acc4_awprot   : std_logic_vector(3-1 downto 0);
signal acc4_awqos    : std_logic_vector(4-1 downto 0);
signal acc4_awvalid  : std_logic;
signal acc4_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc4_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc4_wlast    : std_logic;
signal acc4_wvalid   : std_logic;
signal acc4_bready   : std_logic;
signal acc4_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc4_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc4_arlen    : std_logic_vector(8-1 downto 0);
signal acc4_arsize   : std_logic_vector(3-1 downto 0);
signal acc4_arburst  : std_logic_vector(2-1 downto 0);
signal acc4_arlock   : std_logic_vector(1-1 downto 0);
signal acc4_arcache  : std_logic_vector(4-1 downto 0);
signal acc4_arprot   : std_logic_vector(3-1 downto 0);
signal acc4_arqos    : std_logic_vector(4-1 downto 0);
signal acc4_arvalid  : std_logic;
signal acc4_rready   : std_logic;
signal acc4_awready  : std_logic;
signal acc4_wready   : std_logic;
signal acc4_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc4_bresp    : std_logic_vector(2-1 downto 0);
signal acc4_bvalid   : std_logic;
signal acc4_arready  : std_logic;
signal acc4_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc4_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc4_rresp    : std_logic_vector(2-1 downto 0);
signal acc4_rlast    : std_logic;
signal acc4_rvalid   : std_logic;

signal acc5_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc5_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc5_awlen    : std_logic_vector(8-1 downto 0);
signal acc5_awsize   : std_logic_vector(3-1 downto 0);
signal acc5_awburst  : std_logic_vector(2-1 downto 0);
signal acc5_awlock   : std_logic_vector(1-1 downto 0);
signal acc5_awcache  : std_logic_vector(4-1 downto 0);
signal acc5_awprot   : std_logic_vector(3-1 downto 0);
signal acc5_awqos    : std_logic_vector(4-1 downto 0);
signal acc5_awvalid  : std_logic;
signal acc5_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc5_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc5_wlast    : std_logic;
signal acc5_wvalid   : std_logic;
signal acc5_bready   : std_logic;
signal acc5_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc5_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc5_arlen    : std_logic_vector(8-1 downto 0);
signal acc5_arsize   : std_logic_vector(3-1 downto 0);
signal acc5_arburst  : std_logic_vector(2-1 downto 0);
signal acc5_arlock   : std_logic_vector(1-1 downto 0);
signal acc5_arcache  : std_logic_vector(4-1 downto 0);
signal acc5_arprot   : std_logic_vector(3-1 downto 0);
signal acc5_arqos    : std_logic_vector(4-1 downto 0);
signal acc5_arvalid  : std_logic;
signal acc5_rready   : std_logic;
signal acc5_awready  : std_logic;
signal acc5_wready   : std_logic;
signal acc5_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc5_bresp    : std_logic_vector(2-1 downto 0);
signal acc5_bvalid   : std_logic;
signal acc5_arready  : std_logic;
signal acc5_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc5_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc5_rresp    : std_logic_vector(2-1 downto 0);
signal acc5_rlast    : std_logic;
signal acc5_rvalid   : std_logic;

signal acc6_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc6_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc6_awlen    : std_logic_vector(8-1 downto 0);
signal acc6_awsize   : std_logic_vector(3-1 downto 0);
signal acc6_awburst  : std_logic_vector(2-1 downto 0);
signal acc6_awlock   : std_logic_vector(1-1 downto 0);
signal acc6_awcache  : std_logic_vector(4-1 downto 0);
signal acc6_awprot   : std_logic_vector(3-1 downto 0);
signal acc6_awqos    : std_logic_vector(4-1 downto 0);
signal acc6_awvalid  : std_logic;
signal acc6_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc6_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc6_wlast    : std_logic;
signal acc6_wvalid   : std_logic;
signal acc6_bready   : std_logic;
signal acc6_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc6_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc6_arlen    : std_logic_vector(8-1 downto 0);
signal acc6_arsize   : std_logic_vector(3-1 downto 0);
signal acc6_arburst  : std_logic_vector(2-1 downto 0);
signal acc6_arlock   : std_logic_vector(1-1 downto 0);
signal acc6_arcache  : std_logic_vector(4-1 downto 0);
signal acc6_arprot   : std_logic_vector(3-1 downto 0);
signal acc6_arqos    : std_logic_vector(4-1 downto 0);
signal acc6_arvalid  : std_logic;
signal acc6_rready   : std_logic;
signal acc6_awready  : std_logic;
signal acc6_wready   : std_logic;
signal acc6_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc6_bresp    : std_logic_vector(2-1 downto 0);
signal acc6_bvalid   : std_logic;
signal acc6_arready  : std_logic;
signal acc6_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc6_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc6_rresp    : std_logic_vector(2-1 downto 0);
signal acc6_rlast    : std_logic;
signal acc6_rvalid   : std_logic;

signal acc7_awid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc7_awaddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc7_awlen    : std_logic_vector(8-1 downto 0);
signal acc7_awsize   : std_logic_vector(3-1 downto 0);
signal acc7_awburst  : std_logic_vector(2-1 downto 0);
signal acc7_awlock   : std_logic_vector(1-1 downto 0);
signal acc7_awcache  : std_logic_vector(4-1 downto 0);
signal acc7_awprot   : std_logic_vector(3-1 downto 0);
signal acc7_awqos    : std_logic_vector(4-1 downto 0);
signal acc7_awvalid  : std_logic;
signal acc7_wdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc7_wstrb    : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal acc7_wlast    : std_logic;
signal acc7_wvalid   : std_logic;
signal acc7_bready   : std_logic;
signal acc7_arid     : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc7_araddr   : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);
signal acc7_arlen    : std_logic_vector(8-1 downto 0);
signal acc7_arsize   : std_logic_vector(3-1 downto 0);
signal acc7_arburst  : std_logic_vector(2-1 downto 0);
signal acc7_arlock   : std_logic_vector(1-1 downto 0);
signal acc7_arcache  : std_logic_vector(4-1 downto 0);
signal acc7_arprot   : std_logic_vector(3-1 downto 0);
signal acc7_arqos    : std_logic_vector(4-1 downto 0);
signal acc7_arvalid  : std_logic;
signal acc7_rready   : std_logic;
signal acc7_awready  : std_logic;
signal acc7_wready   : std_logic;
signal acc7_bid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc7_bresp    : std_logic_vector(2-1 downto 0);
signal acc7_bvalid   : std_logic;
signal acc7_arready  : std_logic;
signal acc7_rid      : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal acc7_rdata    : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal acc7_rresp    : std_logic_vector(2-1 downto 0);
signal acc7_rlast    : std_logic;
signal acc7_rvalid   : std_logic;

begin


----------------------------------------------------------------------------
-- Adaptation PS7 <-> LoCod (control path only)
----------------------------------------------------------------------------

-- PS7 (4 bits) -> LoCod (8 bits)
S_AXI_awlen <= "0000" & S_AXI_awlen_ps;
S_AXI_arlen <= "0000" & S_AXI_arlen_ps;

-- PS7 (2 bits) -> LoCod (1 bit)
S_AXI_awlock <= S_AXI_awlock_ps(0);
S_AXI_arlock <= S_AXI_arlock_ps(0);

-- The accelerator buses are AXI4 all the way to the block design: no adaptation needed.


locod_top_inst : entity work.locod_top
generic map(
    S_AXI_ADDR_WIDTH    => S_AXI_ADDR_WIDTH,
    S_AXI_DATA_WIDTH    => S_AXI_DATA_WIDTH,
    S_AXI_ID_WIDTH      => S_AXI_ID_WIDTH,
    M_AXI_ADDR_WIDTH    => M_AXI_ADDR_WIDTH,
    M_AXI_DATA_WIDTH    => M_AXI_DATA_WIDTH,
    M_AXI_ID_WIDTH      => M_AXI_ID_WIDTH,
    BASE_ADDRESS        => BASE_ADDRESS
)
port map(
    clk_i               => clk,
    rstn_i              => peripheral_rstn(0),

    S_AXI_awid  	    => S_AXI_awid,
    S_AXI_awaddr        => S_AXI_awaddr,

    --adaptation
	S_AXI_awlen         => S_AXI_awlen,

	S_AXI_awsize        => S_AXI_awsize,
	S_AXI_awburst       => S_AXI_awburst,

    --adaptation
	S_AXI_awlock        => S_AXI_awlock,

	S_AXI_awcache       => S_AXI_awcache,
	S_AXI_awprot        => S_AXI_awprot,
	S_AXI_awqos         => S_AXI_awqos,
	S_AXI_awvalid       => S_AXI_awvalid,
	S_AXI_awready       => S_AXI_awready,
	S_AXI_wdata         => S_AXI_wdata,
	S_AXI_wstrb         => S_AXI_wstrb,
	S_AXI_wlast         => S_AXI_wlast,
	S_AXI_wvalid        => S_AXI_wvalid,
	S_AXI_wready        => S_AXI_wready,
	S_AXI_bid           => S_AXI_bid,
	S_AXI_bresp         => S_AXI_bresp,
	S_AXI_bvalid        => S_AXI_bvalid,
	S_AXI_bready        => S_AXI_bready,
	S_AXI_arid  	    => S_AXI_arid,
	S_AXI_araddr        => S_AXI_araddr,

    --adaptation
	S_AXI_arlen         => S_AXI_arlen,

	S_AXI_arsize        => S_AXI_arsize,
	S_AXI_arburst       => S_AXI_arburst,

    --adaptation
	S_AXI_arlock        => S_AXI_arlock,

	S_AXI_arcache       => S_AXI_arcache,
	S_AXI_arprot        => S_AXI_arprot,
	S_AXI_arqos         => S_AXI_arqos,
	S_AXI_arvalid       => S_AXI_arvalid,
	S_AXI_arready       => S_AXI_arready,
	S_AXI_rid 	        => S_AXI_rid,
	S_AXI_rdata         => S_AXI_rdata,
	S_AXI_rresp         => S_AXI_rresp,
	S_AXI_rlast         => S_AXI_rlast,
	S_AXI_rvalid        => S_AXI_rvalid,
	S_AXI_rready        => S_AXI_rready,

    -- Accelerator AXI4 masters
    M0_AXI_awid => acc0_awid,
    M0_AXI_awaddr => acc0_awaddr,
    M0_AXI_awlen => acc0_awlen,
    M0_AXI_awsize => acc0_awsize,
    M0_AXI_awburst => acc0_awburst,
    M0_AXI_awlock => acc0_awlock,
    M0_AXI_awcache => acc0_awcache,
    M0_AXI_awprot => acc0_awprot,
    M0_AXI_awqos => acc0_awqos,
    M0_AXI_awvalid => acc0_awvalid,
    M0_AXI_wdata => acc0_wdata,
    M0_AXI_wstrb => acc0_wstrb,
    M0_AXI_wlast => acc0_wlast,
    M0_AXI_wvalid => acc0_wvalid,
    M0_AXI_bready => acc0_bready,
    M0_AXI_arid => acc0_arid,
    M0_AXI_araddr => acc0_araddr,
    M0_AXI_arlen => acc0_arlen,
    M0_AXI_arsize => acc0_arsize,
    M0_AXI_arburst => acc0_arburst,
    M0_AXI_arlock => acc0_arlock,
    M0_AXI_arcache => acc0_arcache,
    M0_AXI_arprot => acc0_arprot,
    M0_AXI_arqos => acc0_arqos,
    M0_AXI_arvalid => acc0_arvalid,
    M0_AXI_rready => acc0_rready,
    M0_AXI_awready => acc0_awready,
    M0_AXI_wready => acc0_wready,
    M0_AXI_bid => acc0_bid,
    M0_AXI_bresp => acc0_bresp,
    M0_AXI_bvalid => acc0_bvalid,
    M0_AXI_arready => acc0_arready,
    M0_AXI_rid => acc0_rid,
    M0_AXI_rdata => acc0_rdata,
    M0_AXI_rresp => acc0_rresp,
    M0_AXI_rlast => acc0_rlast,
    M0_AXI_rvalid => acc0_rvalid,
    M1_AXI_awid => acc1_awid,
    M1_AXI_awaddr => acc1_awaddr,
    M1_AXI_awlen => acc1_awlen,
    M1_AXI_awsize => acc1_awsize,
    M1_AXI_awburst => acc1_awburst,
    M1_AXI_awlock => acc1_awlock,
    M1_AXI_awcache => acc1_awcache,
    M1_AXI_awprot => acc1_awprot,
    M1_AXI_awqos => acc1_awqos,
    M1_AXI_awvalid => acc1_awvalid,
    M1_AXI_wdata => acc1_wdata,
    M1_AXI_wstrb => acc1_wstrb,
    M1_AXI_wlast => acc1_wlast,
    M1_AXI_wvalid => acc1_wvalid,
    M1_AXI_bready => acc1_bready,
    M1_AXI_arid => acc1_arid,
    M1_AXI_araddr => acc1_araddr,
    M1_AXI_arlen => acc1_arlen,
    M1_AXI_arsize => acc1_arsize,
    M1_AXI_arburst => acc1_arburst,
    M1_AXI_arlock => acc1_arlock,
    M1_AXI_arcache => acc1_arcache,
    M1_AXI_arprot => acc1_arprot,
    M1_AXI_arqos => acc1_arqos,
    M1_AXI_arvalid => acc1_arvalid,
    M1_AXI_rready => acc1_rready,
    M1_AXI_awready => acc1_awready,
    M1_AXI_wready => acc1_wready,
    M1_AXI_bid => acc1_bid,
    M1_AXI_bresp => acc1_bresp,
    M1_AXI_bvalid => acc1_bvalid,
    M1_AXI_arready => acc1_arready,
    M1_AXI_rid => acc1_rid,
    M1_AXI_rdata => acc1_rdata,
    M1_AXI_rresp => acc1_rresp,
    M1_AXI_rlast => acc1_rlast,
    M1_AXI_rvalid => acc1_rvalid,
    M2_AXI_awid => acc2_awid,
    M2_AXI_awaddr => acc2_awaddr,
    M2_AXI_awlen => acc2_awlen,
    M2_AXI_awsize => acc2_awsize,
    M2_AXI_awburst => acc2_awburst,
    M2_AXI_awlock => acc2_awlock,
    M2_AXI_awcache => acc2_awcache,
    M2_AXI_awprot => acc2_awprot,
    M2_AXI_awqos => acc2_awqos,
    M2_AXI_awvalid => acc2_awvalid,
    M2_AXI_wdata => acc2_wdata,
    M2_AXI_wstrb => acc2_wstrb,
    M2_AXI_wlast => acc2_wlast,
    M2_AXI_wvalid => acc2_wvalid,
    M2_AXI_bready => acc2_bready,
    M2_AXI_arid => acc2_arid,
    M2_AXI_araddr => acc2_araddr,
    M2_AXI_arlen => acc2_arlen,
    M2_AXI_arsize => acc2_arsize,
    M2_AXI_arburst => acc2_arburst,
    M2_AXI_arlock => acc2_arlock,
    M2_AXI_arcache => acc2_arcache,
    M2_AXI_arprot => acc2_arprot,
    M2_AXI_arqos => acc2_arqos,
    M2_AXI_arvalid => acc2_arvalid,
    M2_AXI_rready => acc2_rready,
    M2_AXI_awready => acc2_awready,
    M2_AXI_wready => acc2_wready,
    M2_AXI_bid => acc2_bid,
    M2_AXI_bresp => acc2_bresp,
    M2_AXI_bvalid => acc2_bvalid,
    M2_AXI_arready => acc2_arready,
    M2_AXI_rid => acc2_rid,
    M2_AXI_rdata => acc2_rdata,
    M2_AXI_rresp => acc2_rresp,
    M2_AXI_rlast => acc2_rlast,
    M2_AXI_rvalid => acc2_rvalid,
    M3_AXI_awid => acc3_awid,
    M3_AXI_awaddr => acc3_awaddr,
    M3_AXI_awlen => acc3_awlen,
    M3_AXI_awsize => acc3_awsize,
    M3_AXI_awburst => acc3_awburst,
    M3_AXI_awlock => acc3_awlock,
    M3_AXI_awcache => acc3_awcache,
    M3_AXI_awprot => acc3_awprot,
    M3_AXI_awqos => acc3_awqos,
    M3_AXI_awvalid => acc3_awvalid,
    M3_AXI_wdata => acc3_wdata,
    M3_AXI_wstrb => acc3_wstrb,
    M3_AXI_wlast => acc3_wlast,
    M3_AXI_wvalid => acc3_wvalid,
    M3_AXI_bready => acc3_bready,
    M3_AXI_arid => acc3_arid,
    M3_AXI_araddr => acc3_araddr,
    M3_AXI_arlen => acc3_arlen,
    M3_AXI_arsize => acc3_arsize,
    M3_AXI_arburst => acc3_arburst,
    M3_AXI_arlock => acc3_arlock,
    M3_AXI_arcache => acc3_arcache,
    M3_AXI_arprot => acc3_arprot,
    M3_AXI_arqos => acc3_arqos,
    M3_AXI_arvalid => acc3_arvalid,
    M3_AXI_rready => acc3_rready,
    M3_AXI_awready => acc3_awready,
    M3_AXI_wready => acc3_wready,
    M3_AXI_bid => acc3_bid,
    M3_AXI_bresp => acc3_bresp,
    M3_AXI_bvalid => acc3_bvalid,
    M3_AXI_arready => acc3_arready,
    M3_AXI_rid => acc3_rid,
    M3_AXI_rdata => acc3_rdata,
    M3_AXI_rresp => acc3_rresp,
    M3_AXI_rlast => acc3_rlast,
    M3_AXI_rvalid => acc3_rvalid,
    M4_AXI_awid => acc4_awid,
    M4_AXI_awaddr => acc4_awaddr,
    M4_AXI_awlen => acc4_awlen,
    M4_AXI_awsize => acc4_awsize,
    M4_AXI_awburst => acc4_awburst,
    M4_AXI_awlock => acc4_awlock,
    M4_AXI_awcache => acc4_awcache,
    M4_AXI_awprot => acc4_awprot,
    M4_AXI_awqos => acc4_awqos,
    M4_AXI_awvalid => acc4_awvalid,
    M4_AXI_wdata => acc4_wdata,
    M4_AXI_wstrb => acc4_wstrb,
    M4_AXI_wlast => acc4_wlast,
    M4_AXI_wvalid => acc4_wvalid,
    M4_AXI_bready => acc4_bready,
    M4_AXI_arid => acc4_arid,
    M4_AXI_araddr => acc4_araddr,
    M4_AXI_arlen => acc4_arlen,
    M4_AXI_arsize => acc4_arsize,
    M4_AXI_arburst => acc4_arburst,
    M4_AXI_arlock => acc4_arlock,
    M4_AXI_arcache => acc4_arcache,
    M4_AXI_arprot => acc4_arprot,
    M4_AXI_arqos => acc4_arqos,
    M4_AXI_arvalid => acc4_arvalid,
    M4_AXI_rready => acc4_rready,
    M4_AXI_awready => acc4_awready,
    M4_AXI_wready => acc4_wready,
    M4_AXI_bid => acc4_bid,
    M4_AXI_bresp => acc4_bresp,
    M4_AXI_bvalid => acc4_bvalid,
    M4_AXI_arready => acc4_arready,
    M4_AXI_rid => acc4_rid,
    M4_AXI_rdata => acc4_rdata,
    M4_AXI_rresp => acc4_rresp,
    M4_AXI_rlast => acc4_rlast,
    M4_AXI_rvalid => acc4_rvalid,
    M5_AXI_awid => acc5_awid,
    M5_AXI_awaddr => acc5_awaddr,
    M5_AXI_awlen => acc5_awlen,
    M5_AXI_awsize => acc5_awsize,
    M5_AXI_awburst => acc5_awburst,
    M5_AXI_awlock => acc5_awlock,
    M5_AXI_awcache => acc5_awcache,
    M5_AXI_awprot => acc5_awprot,
    M5_AXI_awqos => acc5_awqos,
    M5_AXI_awvalid => acc5_awvalid,
    M5_AXI_wdata => acc5_wdata,
    M5_AXI_wstrb => acc5_wstrb,
    M5_AXI_wlast => acc5_wlast,
    M5_AXI_wvalid => acc5_wvalid,
    M5_AXI_bready => acc5_bready,
    M5_AXI_arid => acc5_arid,
    M5_AXI_araddr => acc5_araddr,
    M5_AXI_arlen => acc5_arlen,
    M5_AXI_arsize => acc5_arsize,
    M5_AXI_arburst => acc5_arburst,
    M5_AXI_arlock => acc5_arlock,
    M5_AXI_arcache => acc5_arcache,
    M5_AXI_arprot => acc5_arprot,
    M5_AXI_arqos => acc5_arqos,
    M5_AXI_arvalid => acc5_arvalid,
    M5_AXI_rready => acc5_rready,
    M5_AXI_awready => acc5_awready,
    M5_AXI_wready => acc5_wready,
    M5_AXI_bid => acc5_bid,
    M5_AXI_bresp => acc5_bresp,
    M5_AXI_bvalid => acc5_bvalid,
    M5_AXI_arready => acc5_arready,
    M5_AXI_rid => acc5_rid,
    M5_AXI_rdata => acc5_rdata,
    M5_AXI_rresp => acc5_rresp,
    M5_AXI_rlast => acc5_rlast,
    M5_AXI_rvalid => acc5_rvalid,
    M6_AXI_awid => acc6_awid,
    M6_AXI_awaddr => acc6_awaddr,
    M6_AXI_awlen => acc6_awlen,
    M6_AXI_awsize => acc6_awsize,
    M6_AXI_awburst => acc6_awburst,
    M6_AXI_awlock => acc6_awlock,
    M6_AXI_awcache => acc6_awcache,
    M6_AXI_awprot => acc6_awprot,
    M6_AXI_awqos => acc6_awqos,
    M6_AXI_awvalid => acc6_awvalid,
    M6_AXI_wdata => acc6_wdata,
    M6_AXI_wstrb => acc6_wstrb,
    M6_AXI_wlast => acc6_wlast,
    M6_AXI_wvalid => acc6_wvalid,
    M6_AXI_bready => acc6_bready,
    M6_AXI_arid => acc6_arid,
    M6_AXI_araddr => acc6_araddr,
    M6_AXI_arlen => acc6_arlen,
    M6_AXI_arsize => acc6_arsize,
    M6_AXI_arburst => acc6_arburst,
    M6_AXI_arlock => acc6_arlock,
    M6_AXI_arcache => acc6_arcache,
    M6_AXI_arprot => acc6_arprot,
    M6_AXI_arqos => acc6_arqos,
    M6_AXI_arvalid => acc6_arvalid,
    M6_AXI_rready => acc6_rready,
    M6_AXI_awready => acc6_awready,
    M6_AXI_wready => acc6_wready,
    M6_AXI_bid => acc6_bid,
    M6_AXI_bresp => acc6_bresp,
    M6_AXI_bvalid => acc6_bvalid,
    M6_AXI_arready => acc6_arready,
    M6_AXI_rid => acc6_rid,
    M6_AXI_rdata => acc6_rdata,
    M6_AXI_rresp => acc6_rresp,
    M6_AXI_rlast => acc6_rlast,
    M6_AXI_rvalid => acc6_rvalid,
    M7_AXI_awid => acc7_awid,
    M7_AXI_awaddr => acc7_awaddr,
    M7_AXI_awlen => acc7_awlen,
    M7_AXI_awsize => acc7_awsize,
    M7_AXI_awburst => acc7_awburst,
    M7_AXI_awlock => acc7_awlock,
    M7_AXI_awcache => acc7_awcache,
    M7_AXI_awprot => acc7_awprot,
    M7_AXI_awqos => acc7_awqos,
    M7_AXI_awvalid => acc7_awvalid,
    M7_AXI_wdata => acc7_wdata,
    M7_AXI_wstrb => acc7_wstrb,
    M7_AXI_wlast => acc7_wlast,
    M7_AXI_wvalid => acc7_wvalid,
    M7_AXI_bready => acc7_bready,
    M7_AXI_arid => acc7_arid,
    M7_AXI_araddr => acc7_araddr,
    M7_AXI_arlen => acc7_arlen,
    M7_AXI_arsize => acc7_arsize,
    M7_AXI_arburst => acc7_arburst,
    M7_AXI_arlock => acc7_arlock,
    M7_AXI_arcache => acc7_arcache,
    M7_AXI_arprot => acc7_arprot,
    M7_AXI_arqos => acc7_arqos,
    M7_AXI_arvalid => acc7_arvalid,
    M7_AXI_rready => acc7_rready,
    M7_AXI_awready => acc7_awready,
    M7_AXI_wready => acc7_wready,
    M7_AXI_bid => acc7_bid,
    M7_AXI_bresp => acc7_bresp,
    M7_AXI_bvalid => acc7_bvalid,
    M7_AXI_arready => acc7_arready,
    M7_AXI_rid => acc7_rid,
    M7_AXI_rdata => acc7_rdata,
    M7_AXI_rresp => acc7_rresp,
    M7_AXI_rlast => acc7_rlast,
    M7_AXI_rvalid => acc7_rvalid
);


bd_soc_wrapper_pynqz2: entity work.bd_soc_wrapper_pynqz2
port map (
    FCLK_CLK0 => clk,
    peripheral_aresetn => peripheral_rstn,

    M_AXI_GP0_araddr => S_AXI_araddr,
    M_AXI_GP0_arburst => S_AXI_arburst,
    M_AXI_GP0_arcache => S_AXI_arcache,
    M_AXI_GP0_arid => S_AXI_arid,

    --adaptation
    M_AXI_GP0_arlen => S_AXI_arlen_ps,
    M_AXI_GP0_arlock => S_AXI_arlock_ps,

    M_AXI_GP0_arprot => S_AXI_arprot,
    M_AXI_GP0_arqos => S_AXI_arqos,
    M_AXI_GP0_arready(0) => S_AXI_arready,
    M_AXI_GP0_arsize => S_AXI_arsize,
    
    M_AXI_GP0_arvalid(0) => S_AXI_arvalid,
    M_AXI_GP0_awaddr => S_AXI_awaddr,
    M_AXI_GP0_awburst => S_AXI_awburst,
    M_AXI_GP0_awcache => S_AXI_awcache,
    M_AXI_GP0_awid    => S_AXI_awid,

    --adaptation
    M_AXI_GP0_awlen => S_AXI_awlen_ps,
    M_AXI_GP0_awlock => S_AXI_awlock_ps,

    M_AXI_GP0_awprot => S_AXI_awprot,
    M_AXI_GP0_awqos => S_AXI_awqos,
    M_AXI_GP0_awready(0) => S_AXI_awready,
    M_AXI_GP0_awsize => S_AXI_awsize,
    
    M_AXI_GP0_awvalid(0) => S_AXI_awvalid,
    M_AXI_GP0_bid => S_AXI_bid,
    M_AXI_GP0_bready(0) => S_AXI_bready,
    M_AXI_GP0_bresp => S_AXI_bresp,
    M_AXI_GP0_bvalid(0) => S_AXI_bvalid,
    M_AXI_GP0_rdata => S_AXI_rdata,
    M_AXI_GP0_rid => S_AXI_rid,
    M_AXI_GP0_rlast(0) => S_AXI_rlast,
    M_AXI_GP0_rready(0) => S_AXI_rready,
    M_AXI_GP0_rresp => S_AXI_rresp,
    M_AXI_GP0_rvalid(0) => S_AXI_rvalid,
    M_AXI_GP0_wdata => S_AXI_wdata,
    M_AXI_GP0_wlast(0) => S_AXI_wlast,
    M_AXI_GP0_wready(0) => S_AXI_wready,
    M_AXI_GP0_wstrb => S_AXI_wstrb,
    M_AXI_GP0_wvalid(0) => S_AXI_wvalid,

    -- Accelerator AXI4 buses (slave interfaces of the block design)
    S_AXI_ACC0_awid => acc0_awid,
    S_AXI_ACC0_awaddr => acc0_awaddr,
    S_AXI_ACC0_awlen => acc0_awlen,
    S_AXI_ACC0_awsize => acc0_awsize,
    S_AXI_ACC0_awburst => acc0_awburst,
    S_AXI_ACC0_awlock => acc0_awlock,
    S_AXI_ACC0_awcache => acc0_awcache,
    S_AXI_ACC0_awprot => acc0_awprot,
    S_AXI_ACC0_awqos => acc0_awqos,
    S_AXI_ACC0_awvalid => acc0_awvalid,
    S_AXI_ACC0_wdata => acc0_wdata,
    S_AXI_ACC0_wstrb => acc0_wstrb,
    S_AXI_ACC0_wlast => acc0_wlast,
    S_AXI_ACC0_wvalid => acc0_wvalid,
    S_AXI_ACC0_bready => acc0_bready,
    S_AXI_ACC0_arid => acc0_arid,
    S_AXI_ACC0_araddr => acc0_araddr,
    S_AXI_ACC0_arlen => acc0_arlen,
    S_AXI_ACC0_arsize => acc0_arsize,
    S_AXI_ACC0_arburst => acc0_arburst,
    S_AXI_ACC0_arlock => acc0_arlock,
    S_AXI_ACC0_arcache => acc0_arcache,
    S_AXI_ACC0_arprot => acc0_arprot,
    S_AXI_ACC0_arqos => acc0_arqos,
    S_AXI_ACC0_arvalid => acc0_arvalid,
    S_AXI_ACC0_rready => acc0_rready,
    S_AXI_ACC0_awready => acc0_awready,
    S_AXI_ACC0_wready => acc0_wready,
    S_AXI_ACC0_bid => acc0_bid,
    S_AXI_ACC0_bresp => acc0_bresp,
    S_AXI_ACC0_bvalid => acc0_bvalid,
    S_AXI_ACC0_arready => acc0_arready,
    S_AXI_ACC0_rid => acc0_rid,
    S_AXI_ACC0_rdata => acc0_rdata,
    S_AXI_ACC0_rresp => acc0_rresp,
    S_AXI_ACC0_rlast => acc0_rlast,
    S_AXI_ACC0_rvalid => acc0_rvalid,
    S_AXI_ACC1_awid => acc1_awid,
    S_AXI_ACC1_awaddr => acc1_awaddr,
    S_AXI_ACC1_awlen => acc1_awlen,
    S_AXI_ACC1_awsize => acc1_awsize,
    S_AXI_ACC1_awburst => acc1_awburst,
    S_AXI_ACC1_awlock => acc1_awlock,
    S_AXI_ACC1_awcache => acc1_awcache,
    S_AXI_ACC1_awprot => acc1_awprot,
    S_AXI_ACC1_awqos => acc1_awqos,
    S_AXI_ACC1_awvalid => acc1_awvalid,
    S_AXI_ACC1_wdata => acc1_wdata,
    S_AXI_ACC1_wstrb => acc1_wstrb,
    S_AXI_ACC1_wlast => acc1_wlast,
    S_AXI_ACC1_wvalid => acc1_wvalid,
    S_AXI_ACC1_bready => acc1_bready,
    S_AXI_ACC1_arid => acc1_arid,
    S_AXI_ACC1_araddr => acc1_araddr,
    S_AXI_ACC1_arlen => acc1_arlen,
    S_AXI_ACC1_arsize => acc1_arsize,
    S_AXI_ACC1_arburst => acc1_arburst,
    S_AXI_ACC1_arlock => acc1_arlock,
    S_AXI_ACC1_arcache => acc1_arcache,
    S_AXI_ACC1_arprot => acc1_arprot,
    S_AXI_ACC1_arqos => acc1_arqos,
    S_AXI_ACC1_arvalid => acc1_arvalid,
    S_AXI_ACC1_rready => acc1_rready,
    S_AXI_ACC1_awready => acc1_awready,
    S_AXI_ACC1_wready => acc1_wready,
    S_AXI_ACC1_bid => acc1_bid,
    S_AXI_ACC1_bresp => acc1_bresp,
    S_AXI_ACC1_bvalid => acc1_bvalid,
    S_AXI_ACC1_arready => acc1_arready,
    S_AXI_ACC1_rid => acc1_rid,
    S_AXI_ACC1_rdata => acc1_rdata,
    S_AXI_ACC1_rresp => acc1_rresp,
    S_AXI_ACC1_rlast => acc1_rlast,
    S_AXI_ACC1_rvalid => acc1_rvalid,
    S_AXI_ACC2_awid => acc2_awid,
    S_AXI_ACC2_awaddr => acc2_awaddr,
    S_AXI_ACC2_awlen => acc2_awlen,
    S_AXI_ACC2_awsize => acc2_awsize,
    S_AXI_ACC2_awburst => acc2_awburst,
    S_AXI_ACC2_awlock => acc2_awlock,
    S_AXI_ACC2_awcache => acc2_awcache,
    S_AXI_ACC2_awprot => acc2_awprot,
    S_AXI_ACC2_awqos => acc2_awqos,
    S_AXI_ACC2_awvalid => acc2_awvalid,
    S_AXI_ACC2_wdata => acc2_wdata,
    S_AXI_ACC2_wstrb => acc2_wstrb,
    S_AXI_ACC2_wlast => acc2_wlast,
    S_AXI_ACC2_wvalid => acc2_wvalid,
    S_AXI_ACC2_bready => acc2_bready,
    S_AXI_ACC2_arid => acc2_arid,
    S_AXI_ACC2_araddr => acc2_araddr,
    S_AXI_ACC2_arlen => acc2_arlen,
    S_AXI_ACC2_arsize => acc2_arsize,
    S_AXI_ACC2_arburst => acc2_arburst,
    S_AXI_ACC2_arlock => acc2_arlock,
    S_AXI_ACC2_arcache => acc2_arcache,
    S_AXI_ACC2_arprot => acc2_arprot,
    S_AXI_ACC2_arqos => acc2_arqos,
    S_AXI_ACC2_arvalid => acc2_arvalid,
    S_AXI_ACC2_rready => acc2_rready,
    S_AXI_ACC2_awready => acc2_awready,
    S_AXI_ACC2_wready => acc2_wready,
    S_AXI_ACC2_bid => acc2_bid,
    S_AXI_ACC2_bresp => acc2_bresp,
    S_AXI_ACC2_bvalid => acc2_bvalid,
    S_AXI_ACC2_arready => acc2_arready,
    S_AXI_ACC2_rid => acc2_rid,
    S_AXI_ACC2_rdata => acc2_rdata,
    S_AXI_ACC2_rresp => acc2_rresp,
    S_AXI_ACC2_rlast => acc2_rlast,
    S_AXI_ACC2_rvalid => acc2_rvalid,
    S_AXI_ACC3_awid => acc3_awid,
    S_AXI_ACC3_awaddr => acc3_awaddr,
    S_AXI_ACC3_awlen => acc3_awlen,
    S_AXI_ACC3_awsize => acc3_awsize,
    S_AXI_ACC3_awburst => acc3_awburst,
    S_AXI_ACC3_awlock => acc3_awlock,
    S_AXI_ACC3_awcache => acc3_awcache,
    S_AXI_ACC3_awprot => acc3_awprot,
    S_AXI_ACC3_awqos => acc3_awqos,
    S_AXI_ACC3_awvalid => acc3_awvalid,
    S_AXI_ACC3_wdata => acc3_wdata,
    S_AXI_ACC3_wstrb => acc3_wstrb,
    S_AXI_ACC3_wlast => acc3_wlast,
    S_AXI_ACC3_wvalid => acc3_wvalid,
    S_AXI_ACC3_bready => acc3_bready,
    S_AXI_ACC3_arid => acc3_arid,
    S_AXI_ACC3_araddr => acc3_araddr,
    S_AXI_ACC3_arlen => acc3_arlen,
    S_AXI_ACC3_arsize => acc3_arsize,
    S_AXI_ACC3_arburst => acc3_arburst,
    S_AXI_ACC3_arlock => acc3_arlock,
    S_AXI_ACC3_arcache => acc3_arcache,
    S_AXI_ACC3_arprot => acc3_arprot,
    S_AXI_ACC3_arqos => acc3_arqos,
    S_AXI_ACC3_arvalid => acc3_arvalid,
    S_AXI_ACC3_rready => acc3_rready,
    S_AXI_ACC3_awready => acc3_awready,
    S_AXI_ACC3_wready => acc3_wready,
    S_AXI_ACC3_bid => acc3_bid,
    S_AXI_ACC3_bresp => acc3_bresp,
    S_AXI_ACC3_bvalid => acc3_bvalid,
    S_AXI_ACC3_arready => acc3_arready,
    S_AXI_ACC3_rid => acc3_rid,
    S_AXI_ACC3_rdata => acc3_rdata,
    S_AXI_ACC3_rresp => acc3_rresp,
    S_AXI_ACC3_rlast => acc3_rlast,
    S_AXI_ACC3_rvalid => acc3_rvalid,
    S_AXI_ACC4_awid => acc4_awid,
    S_AXI_ACC4_awaddr => acc4_awaddr,
    S_AXI_ACC4_awlen => acc4_awlen,
    S_AXI_ACC4_awsize => acc4_awsize,
    S_AXI_ACC4_awburst => acc4_awburst,
    S_AXI_ACC4_awlock => acc4_awlock,
    S_AXI_ACC4_awcache => acc4_awcache,
    S_AXI_ACC4_awprot => acc4_awprot,
    S_AXI_ACC4_awqos => acc4_awqos,
    S_AXI_ACC4_awvalid => acc4_awvalid,
    S_AXI_ACC4_wdata => acc4_wdata,
    S_AXI_ACC4_wstrb => acc4_wstrb,
    S_AXI_ACC4_wlast => acc4_wlast,
    S_AXI_ACC4_wvalid => acc4_wvalid,
    S_AXI_ACC4_bready => acc4_bready,
    S_AXI_ACC4_arid => acc4_arid,
    S_AXI_ACC4_araddr => acc4_araddr,
    S_AXI_ACC4_arlen => acc4_arlen,
    S_AXI_ACC4_arsize => acc4_arsize,
    S_AXI_ACC4_arburst => acc4_arburst,
    S_AXI_ACC4_arlock => acc4_arlock,
    S_AXI_ACC4_arcache => acc4_arcache,
    S_AXI_ACC4_arprot => acc4_arprot,
    S_AXI_ACC4_arqos => acc4_arqos,
    S_AXI_ACC4_arvalid => acc4_arvalid,
    S_AXI_ACC4_rready => acc4_rready,
    S_AXI_ACC4_awready => acc4_awready,
    S_AXI_ACC4_wready => acc4_wready,
    S_AXI_ACC4_bid => acc4_bid,
    S_AXI_ACC4_bresp => acc4_bresp,
    S_AXI_ACC4_bvalid => acc4_bvalid,
    S_AXI_ACC4_arready => acc4_arready,
    S_AXI_ACC4_rid => acc4_rid,
    S_AXI_ACC4_rdata => acc4_rdata,
    S_AXI_ACC4_rresp => acc4_rresp,
    S_AXI_ACC4_rlast => acc4_rlast,
    S_AXI_ACC4_rvalid => acc4_rvalid,
    S_AXI_ACC5_awid => acc5_awid,
    S_AXI_ACC5_awaddr => acc5_awaddr,
    S_AXI_ACC5_awlen => acc5_awlen,
    S_AXI_ACC5_awsize => acc5_awsize,
    S_AXI_ACC5_awburst => acc5_awburst,
    S_AXI_ACC5_awlock => acc5_awlock,
    S_AXI_ACC5_awcache => acc5_awcache,
    S_AXI_ACC5_awprot => acc5_awprot,
    S_AXI_ACC5_awqos => acc5_awqos,
    S_AXI_ACC5_awvalid => acc5_awvalid,
    S_AXI_ACC5_wdata => acc5_wdata,
    S_AXI_ACC5_wstrb => acc5_wstrb,
    S_AXI_ACC5_wlast => acc5_wlast,
    S_AXI_ACC5_wvalid => acc5_wvalid,
    S_AXI_ACC5_bready => acc5_bready,
    S_AXI_ACC5_arid => acc5_arid,
    S_AXI_ACC5_araddr => acc5_araddr,
    S_AXI_ACC5_arlen => acc5_arlen,
    S_AXI_ACC5_arsize => acc5_arsize,
    S_AXI_ACC5_arburst => acc5_arburst,
    S_AXI_ACC5_arlock => acc5_arlock,
    S_AXI_ACC5_arcache => acc5_arcache,
    S_AXI_ACC5_arprot => acc5_arprot,
    S_AXI_ACC5_arqos => acc5_arqos,
    S_AXI_ACC5_arvalid => acc5_arvalid,
    S_AXI_ACC5_rready => acc5_rready,
    S_AXI_ACC5_awready => acc5_awready,
    S_AXI_ACC5_wready => acc5_wready,
    S_AXI_ACC5_bid => acc5_bid,
    S_AXI_ACC5_bresp => acc5_bresp,
    S_AXI_ACC5_bvalid => acc5_bvalid,
    S_AXI_ACC5_arready => acc5_arready,
    S_AXI_ACC5_rid => acc5_rid,
    S_AXI_ACC5_rdata => acc5_rdata,
    S_AXI_ACC5_rresp => acc5_rresp,
    S_AXI_ACC5_rlast => acc5_rlast,
    S_AXI_ACC5_rvalid => acc5_rvalid,
    S_AXI_ACC6_awid => acc6_awid,
    S_AXI_ACC6_awaddr => acc6_awaddr,
    S_AXI_ACC6_awlen => acc6_awlen,
    S_AXI_ACC6_awsize => acc6_awsize,
    S_AXI_ACC6_awburst => acc6_awburst,
    S_AXI_ACC6_awlock => acc6_awlock,
    S_AXI_ACC6_awcache => acc6_awcache,
    S_AXI_ACC6_awprot => acc6_awprot,
    S_AXI_ACC6_awqos => acc6_awqos,
    S_AXI_ACC6_awvalid => acc6_awvalid,
    S_AXI_ACC6_wdata => acc6_wdata,
    S_AXI_ACC6_wstrb => acc6_wstrb,
    S_AXI_ACC6_wlast => acc6_wlast,
    S_AXI_ACC6_wvalid => acc6_wvalid,
    S_AXI_ACC6_bready => acc6_bready,
    S_AXI_ACC6_arid => acc6_arid,
    S_AXI_ACC6_araddr => acc6_araddr,
    S_AXI_ACC6_arlen => acc6_arlen,
    S_AXI_ACC6_arsize => acc6_arsize,
    S_AXI_ACC6_arburst => acc6_arburst,
    S_AXI_ACC6_arlock => acc6_arlock,
    S_AXI_ACC6_arcache => acc6_arcache,
    S_AXI_ACC6_arprot => acc6_arprot,
    S_AXI_ACC6_arqos => acc6_arqos,
    S_AXI_ACC6_arvalid => acc6_arvalid,
    S_AXI_ACC6_rready => acc6_rready,
    S_AXI_ACC6_awready => acc6_awready,
    S_AXI_ACC6_wready => acc6_wready,
    S_AXI_ACC6_bid => acc6_bid,
    S_AXI_ACC6_bresp => acc6_bresp,
    S_AXI_ACC6_bvalid => acc6_bvalid,
    S_AXI_ACC6_arready => acc6_arready,
    S_AXI_ACC6_rid => acc6_rid,
    S_AXI_ACC6_rdata => acc6_rdata,
    S_AXI_ACC6_rresp => acc6_rresp,
    S_AXI_ACC6_rlast => acc6_rlast,
    S_AXI_ACC6_rvalid => acc6_rvalid,
    S_AXI_ACC7_awid => acc7_awid,
    S_AXI_ACC7_awaddr => acc7_awaddr,
    S_AXI_ACC7_awlen => acc7_awlen,
    S_AXI_ACC7_awsize => acc7_awsize,
    S_AXI_ACC7_awburst => acc7_awburst,
    S_AXI_ACC7_awlock => acc7_awlock,
    S_AXI_ACC7_awcache => acc7_awcache,
    S_AXI_ACC7_awprot => acc7_awprot,
    S_AXI_ACC7_awqos => acc7_awqos,
    S_AXI_ACC7_awvalid => acc7_awvalid,
    S_AXI_ACC7_wdata => acc7_wdata,
    S_AXI_ACC7_wstrb => acc7_wstrb,
    S_AXI_ACC7_wlast => acc7_wlast,
    S_AXI_ACC7_wvalid => acc7_wvalid,
    S_AXI_ACC7_bready => acc7_bready,
    S_AXI_ACC7_arid => acc7_arid,
    S_AXI_ACC7_araddr => acc7_araddr,
    S_AXI_ACC7_arlen => acc7_arlen,
    S_AXI_ACC7_arsize => acc7_arsize,
    S_AXI_ACC7_arburst => acc7_arburst,
    S_AXI_ACC7_arlock => acc7_arlock,
    S_AXI_ACC7_arcache => acc7_arcache,
    S_AXI_ACC7_arprot => acc7_arprot,
    S_AXI_ACC7_arqos => acc7_arqos,
    S_AXI_ACC7_arvalid => acc7_arvalid,
    S_AXI_ACC7_rready => acc7_rready,
    S_AXI_ACC7_awready => acc7_awready,
    S_AXI_ACC7_wready => acc7_wready,
    S_AXI_ACC7_bid => acc7_bid,
    S_AXI_ACC7_bresp => acc7_bresp,
    S_AXI_ACC7_bvalid => acc7_bvalid,
    S_AXI_ACC7_arready => acc7_arready,
    S_AXI_ACC7_rid => acc7_rid,
    S_AXI_ACC7_rdata => acc7_rdata,
    S_AXI_ACC7_rresp => acc7_rresp,
    S_AXI_ACC7_rlast => acc7_rlast,
    S_AXI_ACC7_rvalid => acc7_rvalid,
    gpio_rtl_0_tri_i => top_gpio_rtl_0_tri_i,
    gpio_rtl_0_tri_o => top_gpio_rtl_0_tri_o,
    gpio_rtl_0_tri_t => top_gpio_rtl_0_tri_t,
    gpio_rtl_1_tri_i => top_gpio_rtl_1_tri_i,
    gpio_rtl_1_tri_o => top_gpio_rtl_1_tri_o,
    gpio_rtl_1_tri_t => top_gpio_rtl_1_tri_t
);

-- Blink LED

led(0) <= clk_1hz;
led(1) <= '0';
led(2) <= '0';
led(3) <= '0';

process(clk)
begin
    if rising_edge(clk) then
        if counter = (FCLK0_FREQ/2)-1 then
            counter <= 0;
            clk_1hz <= not clk_1hz;
        else
            counter <= counter + 1;
        end if;
    end if;
end process;


--GPIO assignation
gen_loop_ar:
for i in 0 to 13 generate
begin
    -- read pin
    top_gpio_rtl_0_tri_i(i) <= ar(i);

    -- write only if tri_t = 0
    ar(i) <= top_gpio_rtl_0_tri_o(i)
             when top_gpio_rtl_0_tri_t(i) = '0'
             else 'Z';
end generate gen_loop_ar;

gen_loop_a:
for i in 14 to 19 generate
begin
    -- read pin
    top_gpio_rtl_0_tri_i(i) <= a(i-14);

    -- write only if tri_t = 0
    a(i-14) <= top_gpio_rtl_0_tri_o(i)
             when top_gpio_rtl_0_tri_t(i) = '0'
             else 'Z';
end generate gen_loop_a;

gen_loop_rpio0:
for i in 20 to 31 generate
begin
    -- read pin
    top_gpio_rtl_0_tri_i(i) <= rpio(i-20);

    -- write only if tri_t = 0
    rpio(i-20) <= top_gpio_rtl_0_tri_o(i)
             when top_gpio_rtl_0_tri_t(i) = '0'
             else 'Z';
end generate gen_loop_rpio0;


gen_loop_rpio1:
for i in 32 to 44 generate
begin
    -- read pin
    top_gpio_rtl_1_tri_i(i-32) <= rpio(i-20);

    -- write only if tri_t = 0
    rpio(i-20) <= top_gpio_rtl_1_tri_o(i-32)
             when top_gpio_rtl_1_tri_t(i-32) = '0'
             else 'Z';
end generate gen_loop_rpio1;


end Behavioral;