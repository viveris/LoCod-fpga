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
constant BASE_ADDRESS       : std_logic_vector(AXIL_ADDR_WIDTH-1 downto 0) := x"43C00000";
constant NB_ACCELERATORS    : integer := 8;  -- must match the number of accelerators (and of S0x_AXI_0 ports of the block design)

signal counter              : integer := 0;

signal clk                  : std_logic;
signal clk_1hz              : std_logic;
signal peripheral_rstn      : std_logic_vector(0 downto 0);


-- AXI4-Lite buses between the accelerators (inside locod_top) and the
-- Xilinx AXI Interconnect (inside the block design)
signal axil_out             : AXI4Lite_m_to_s_array(NB_ACCELERATORS-1 downto 0);
signal axil_in              : AXI4Lite_s_to_m_array(NB_ACCELERATORS-1 downto 0);



-- AWLEN/ARLEN côté PS7 (4 bits)
signal S_AXI_awlen_ps : std_logic_vector(3 downto 0);
signal S_AXI_arlen_ps : std_logic_vector(3 downto 0);


-- AWLOCK/ARLOCK côté PS7 (2 bits)
signal S_AXI_awlock_ps : std_logic_vector(1 downto 0);
signal S_AXI_arlock_ps : std_logic_vector(1 downto 0);




-- AWLEN/ARLEN côté LoCod (8 bits)
signal S_AXI_awlen : std_logic_vector(7 downto 0);
signal S_AXI_arlen : std_logic_vector(7 downto 0);


-- AWLOCK/ARLOCK côté LoCod (1 bit)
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

begin


----------------------------------------------------------------------------
-- Adaptation PS7 <-> LoCod
----------------------------------------------------------------------------

-- PS7 (4 bits) -> LoCod (8 bits)
S_AXI_awlen <= "0000" & S_AXI_awlen_ps;
S_AXI_arlen <= "0000" & S_AXI_arlen_ps;


-- PS7 (2 bits) -> LoCod (1 bit)
S_AXI_awlock <= S_AXI_awlock_ps(0);
S_AXI_arlock <= S_AXI_arlock_ps(0);






locod_top_inst : entity work.locod_top
generic map(
    S_AXI_ADDR_WIDTH    => S_AXI_ADDR_WIDTH,
    S_AXI_DATA_WIDTH    => S_AXI_DATA_WIDTH,
    S_AXI_ID_WIDTH      => S_AXI_ID_WIDTH,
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

    -- AXI4-Lite masters of the accelerators (data road)
    M_AXIL_out_array    => axil_out,
    M_AXIL_in_array     => axil_in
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

    -- Accelerators (AXI4-Lite masters) -> Xilinx AXI Interconnect -> PS S_AXI_GP0 -> DDR
    -- accelerator 0
    S00_AXI_0_araddr           => axil_out(0).araddr,
    S00_AXI_0_arprot           => axil_out(0).arprot,
    S00_AXI_0_arready       => axil_in(0).arready,
    S00_AXI_0_arvalid       => axil_out(0).arvalid,
    S00_AXI_0_awaddr           => axil_out(0).awaddr,
    S00_AXI_0_awprot           => axil_out(0).awprot,
    S00_AXI_0_awready       => axil_in(0).awready,
    S00_AXI_0_awvalid       => axil_out(0).awvalid,
    S00_AXI_0_bready        => axil_out(0).bready,
    S00_AXI_0_bresp            => axil_in(0).bresp,
    S00_AXI_0_bvalid        => axil_in(0).bvalid,
    S00_AXI_0_rdata            => axil_in(0).rdata,
    S00_AXI_0_rready        => axil_out(0).rready,
    S00_AXI_0_rresp            => axil_in(0).rresp,
    S00_AXI_0_rvalid        => axil_in(0).rvalid,
    S00_AXI_0_wdata            => axil_out(0).wdata,
    S00_AXI_0_wready        => axil_in(0).wready,
    S00_AXI_0_wstrb            => axil_out(0).wstrb,
    S00_AXI_0_wvalid        => axil_out(0).wvalid,
    -- accelerator 1
    S01_AXI_0_araddr           => axil_out(1).araddr,
    S01_AXI_0_arprot           => axil_out(1).arprot,
    S01_AXI_0_arready       => axil_in(1).arready,
    S01_AXI_0_arvalid       => axil_out(1).arvalid,
    S01_AXI_0_awaddr           => axil_out(1).awaddr,
    S01_AXI_0_awprot           => axil_out(1).awprot,
    S01_AXI_0_awready       => axil_in(1).awready,
    S01_AXI_0_awvalid       => axil_out(1).awvalid,
    S01_AXI_0_bready        => axil_out(1).bready,
    S01_AXI_0_bresp            => axil_in(1).bresp,
    S01_AXI_0_bvalid        => axil_in(1).bvalid,
    S01_AXI_0_rdata            => axil_in(1).rdata,
    S01_AXI_0_rready        => axil_out(1).rready,
    S01_AXI_0_rresp            => axil_in(1).rresp,
    S01_AXI_0_rvalid        => axil_in(1).rvalid,
    S01_AXI_0_wdata            => axil_out(1).wdata,
    S01_AXI_0_wready        => axil_in(1).wready,
    S01_AXI_0_wstrb            => axil_out(1).wstrb,
    S01_AXI_0_wvalid        => axil_out(1).wvalid,
    -- accelerator 2
    S02_AXI_0_araddr           => axil_out(2).araddr,
    S02_AXI_0_arprot           => axil_out(2).arprot,
    S02_AXI_0_arready       => axil_in(2).arready,
    S02_AXI_0_arvalid       => axil_out(2).arvalid,
    S02_AXI_0_awaddr           => axil_out(2).awaddr,
    S02_AXI_0_awprot           => axil_out(2).awprot,
    S02_AXI_0_awready       => axil_in(2).awready,
    S02_AXI_0_awvalid       => axil_out(2).awvalid,
    S02_AXI_0_bready        => axil_out(2).bready,
    S02_AXI_0_bresp            => axil_in(2).bresp,
    S02_AXI_0_bvalid        => axil_in(2).bvalid,
    S02_AXI_0_rdata            => axil_in(2).rdata,
    S02_AXI_0_rready        => axil_out(2).rready,
    S02_AXI_0_rresp            => axil_in(2).rresp,
    S02_AXI_0_rvalid        => axil_in(2).rvalid,
    S02_AXI_0_wdata            => axil_out(2).wdata,
    S02_AXI_0_wready        => axil_in(2).wready,
    S02_AXI_0_wstrb            => axil_out(2).wstrb,
    S02_AXI_0_wvalid        => axil_out(2).wvalid,
    -- accelerator 3
    S03_AXI_0_araddr           => axil_out(3).araddr,
    S03_AXI_0_arprot           => axil_out(3).arprot,
    S03_AXI_0_arready       => axil_in(3).arready,
    S03_AXI_0_arvalid       => axil_out(3).arvalid,
    S03_AXI_0_awaddr           => axil_out(3).awaddr,
    S03_AXI_0_awprot           => axil_out(3).awprot,
    S03_AXI_0_awready       => axil_in(3).awready,
    S03_AXI_0_awvalid       => axil_out(3).awvalid,
    S03_AXI_0_bready        => axil_out(3).bready,
    S03_AXI_0_bresp            => axil_in(3).bresp,
    S03_AXI_0_bvalid        => axil_in(3).bvalid,
    S03_AXI_0_rdata            => axil_in(3).rdata,
    S03_AXI_0_rready        => axil_out(3).rready,
    S03_AXI_0_rresp            => axil_in(3).rresp,
    S03_AXI_0_rvalid        => axil_in(3).rvalid,
    S03_AXI_0_wdata            => axil_out(3).wdata,
    S03_AXI_0_wready        => axil_in(3).wready,
    S03_AXI_0_wstrb            => axil_out(3).wstrb,
    S03_AXI_0_wvalid        => axil_out(3).wvalid,
    -- accelerator 4
    S04_AXI_0_araddr           => axil_out(4).araddr,
    S04_AXI_0_arprot           => axil_out(4).arprot,
    S04_AXI_0_arready       => axil_in(4).arready,
    S04_AXI_0_arvalid       => axil_out(4).arvalid,
    S04_AXI_0_awaddr           => axil_out(4).awaddr,
    S04_AXI_0_awprot           => axil_out(4).awprot,
    S04_AXI_0_awready       => axil_in(4).awready,
    S04_AXI_0_awvalid       => axil_out(4).awvalid,
    S04_AXI_0_bready        => axil_out(4).bready,
    S04_AXI_0_bresp            => axil_in(4).bresp,
    S04_AXI_0_bvalid        => axil_in(4).bvalid,
    S04_AXI_0_rdata            => axil_in(4).rdata,
    S04_AXI_0_rready        => axil_out(4).rready,
    S04_AXI_0_rresp            => axil_in(4).rresp,
    S04_AXI_0_rvalid        => axil_in(4).rvalid,
    S04_AXI_0_wdata            => axil_out(4).wdata,
    S04_AXI_0_wready        => axil_in(4).wready,
    S04_AXI_0_wstrb            => axil_out(4).wstrb,
    S04_AXI_0_wvalid        => axil_out(4).wvalid,
    -- accelerator 5
    S05_AXI_0_araddr           => axil_out(5).araddr,
    S05_AXI_0_arprot           => axil_out(5).arprot,
    S05_AXI_0_arready       => axil_in(5).arready,
    S05_AXI_0_arvalid       => axil_out(5).arvalid,
    S05_AXI_0_awaddr           => axil_out(5).awaddr,
    S05_AXI_0_awprot           => axil_out(5).awprot,
    S05_AXI_0_awready       => axil_in(5).awready,
    S05_AXI_0_awvalid       => axil_out(5).awvalid,
    S05_AXI_0_bready        => axil_out(5).bready,
    S05_AXI_0_bresp            => axil_in(5).bresp,
    S05_AXI_0_bvalid        => axil_in(5).bvalid,
    S05_AXI_0_rdata            => axil_in(5).rdata,
    S05_AXI_0_rready        => axil_out(5).rready,
    S05_AXI_0_rresp            => axil_in(5).rresp,
    S05_AXI_0_rvalid        => axil_in(5).rvalid,
    S05_AXI_0_wdata            => axil_out(5).wdata,
    S05_AXI_0_wready        => axil_in(5).wready,
    S05_AXI_0_wstrb            => axil_out(5).wstrb,
    S05_AXI_0_wvalid        => axil_out(5).wvalid,
    -- accelerator 6
    S06_AXI_0_araddr           => axil_out(6).araddr,
    S06_AXI_0_arprot           => axil_out(6).arprot,
    S06_AXI_0_arready       => axil_in(6).arready,
    S06_AXI_0_arvalid       => axil_out(6).arvalid,
    S06_AXI_0_awaddr           => axil_out(6).awaddr,
    S06_AXI_0_awprot           => axil_out(6).awprot,
    S06_AXI_0_awready       => axil_in(6).awready,
    S06_AXI_0_awvalid       => axil_out(6).awvalid,
    S06_AXI_0_bready        => axil_out(6).bready,
    S06_AXI_0_bresp            => axil_in(6).bresp,
    S06_AXI_0_bvalid        => axil_in(6).bvalid,
    S06_AXI_0_rdata            => axil_in(6).rdata,
    S06_AXI_0_rready        => axil_out(6).rready,
    S06_AXI_0_rresp            => axil_in(6).rresp,
    S06_AXI_0_rvalid        => axil_in(6).rvalid,
    S06_AXI_0_wdata            => axil_out(6).wdata,
    S06_AXI_0_wready        => axil_in(6).wready,
    S06_AXI_0_wstrb            => axil_out(6).wstrb,
    S06_AXI_0_wvalid        => axil_out(6).wvalid,
    -- accelerator 7
    S07_AXI_0_araddr           => axil_out(7).araddr,
    S07_AXI_0_arprot           => axil_out(7).arprot,
    S07_AXI_0_arready       => axil_in(7).arready,
    S07_AXI_0_arvalid       => axil_out(7).arvalid,
    S07_AXI_0_awaddr           => axil_out(7).awaddr,
    S07_AXI_0_awprot           => axil_out(7).awprot,
    S07_AXI_0_awready       => axil_in(7).awready,
    S07_AXI_0_awvalid       => axil_out(7).awvalid,
    S07_AXI_0_bready        => axil_out(7).bready,
    S07_AXI_0_bresp            => axil_in(7).bresp,
    S07_AXI_0_bvalid        => axil_in(7).bvalid,
    S07_AXI_0_rdata            => axil_in(7).rdata,
    S07_AXI_0_rready        => axil_out(7).rready,
    S07_AXI_0_rresp            => axil_in(7).rresp,
    S07_AXI_0_rvalid        => axil_in(7).rvalid,
    S07_AXI_0_wdata            => axil_out(7).wdata,
    S07_AXI_0_wready        => axil_in(7).wready,
    S07_AXI_0_wstrb            => axil_out(7).wstrb,
    S07_AXI_0_wvalid        => axil_out(7).wvalid,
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