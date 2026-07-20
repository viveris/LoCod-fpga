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


signal M_AXI_wid            : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);



-- AWLEN/ARLEN côté PS7 (4 bits)
signal S_AXI_awlen_ps : std_logic_vector(3 downto 0);
signal S_AXI_arlen_ps : std_logic_vector(3 downto 0);

signal M_AXI_awlen_ps : std_logic_vector(3 downto 0);
signal M_AXI_arlen_ps : std_logic_vector(3 downto 0);

-- AWLOCK/ARLOCK côté PS7 (2 bits)
signal S_AXI_awlock_ps : std_logic_vector(1 downto 0);
signal S_AXI_arlock_ps : std_logic_vector(1 downto 0);

signal M_AXI_awlock_ps : std_logic_vector(1 downto 0);
signal M_AXI_arlock_ps : std_logic_vector(1 downto 0);



-- AWLEN/ARLEN côté LoCod (8 bits)
signal S_AXI_awlen : std_logic_vector(7 downto 0);
signal S_AXI_arlen : std_logic_vector(7 downto 0);

signal M_AXI_awlen : std_logic_vector(7 downto 0);
signal M_AXI_arlen : std_logic_vector(7 downto 0);

-- AWLOCK/ARLOCK côté LoCod (1 bit)
signal S_AXI_awlock : std_logic;
signal S_AXI_arlock : std_logic;

signal M_AXI_awlock : std_logic;
signal M_AXI_arlock : std_logic;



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

signal M_AXI_awid  	        : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal M_AXI_awaddr         : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);

--signal M_AXI_awlen          : std_logic_vector(3 downto 0);

signal M_AXI_awsize         : std_logic_vector(2 downto 0);
signal M_AXI_awburst        : std_logic_vector(1 downto 0);

--signal M_AXI_awlock         : std_logic_vector(1 downto 0);

signal M_AXI_awcache        : std_logic_vector(3 downto 0);
signal M_AXI_awprot         : std_logic_vector(2 downto 0);
signal M_AXI_awqos          : std_logic_vector(3 downto 0);
signal M_AXI_awvalid        : std_logic;
signal M_AXI_awready        : std_logic;
signal M_AXI_wdata          : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal M_AXI_wstrb          : std_logic_vector((M_AXI_DATA_WIDTH/8)-1 downto 0);
signal M_AXI_wlast          : std_logic;
signal M_AXI_wvalid         : std_logic;
signal M_AXI_wready         : std_logic;
signal M_AXI_bid 		    : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal M_AXI_bresp          : std_logic_vector(1 downto 0);
signal M_AXI_bvalid         : std_logic;
signal M_AXI_bready         : std_logic;
signal M_AXI_arid  	        : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal M_AXI_araddr         : std_logic_vector(M_AXI_ADDR_WIDTH-1 downto 0);

--signal M_AXI_arlen          : std_logic_vector(3 downto 0);

signal M_AXI_arsize         : std_logic_vector(2 downto 0);
signal M_AXI_arburst        : std_logic_vector(1 downto 0);

--signal M_AXI_arlock         : std_logic_vector(1 downto 0);

signal M_AXI_arcache        : std_logic_vector(3 downto 0);
signal M_AXI_arprot         : std_logic_vector(2 downto 0);
signal M_AXI_arqos          : std_logic_vector(3 downto 0);
signal M_AXI_arvalid        : std_logic;
signal M_AXI_arready        : std_logic;
signal M_AXI_rid 		    : std_logic_vector(M_AXI_ID_WIDTH-1 downto 0);
signal M_AXI_rdata          : std_logic_vector(M_AXI_DATA_WIDTH-1 downto 0);
signal M_AXI_rresp          : std_logic_vector(1 downto 0);
signal M_AXI_rlast          : std_logic;
signal M_AXI_rvalid         : std_logic;
signal M_AXI_rready         : std_logic;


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

-- LoCod (8 bits) -> PS7 (4 bits)
M_AXI_awlen_ps <= M_AXI_awlen(3 downto 0);
M_AXI_arlen_ps <= M_AXI_arlen(3 downto 0);

-- PS7 (2 bits) -> LoCod (1 bit)
S_AXI_awlock <= S_AXI_awlock_ps(0);
S_AXI_arlock <= S_AXI_arlock_ps(0);

-- LoCod (1 bit) -> PS7 (2 bits)
M_AXI_awlock_ps <= "0" & M_AXI_awlock;
M_AXI_arlock_ps <= "0" & M_AXI_arlock;


-- Affectation par défaut de M_AXI_wid
--M_AXI_wid <= (others => "0");
M_AXI_wid <= M_AXI_awid(M_AXI_wid'range);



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

    M_AXI_awid  	    => M_AXI_awid,
	M_AXI_awaddr        => M_AXI_awaddr,
	M_AXI_awlen         => M_AXI_awlen,
	M_AXI_awsize        => M_AXI_awsize,
	M_AXI_awburst       => M_AXI_awburst,
	M_AXI_awlock        => M_AXI_awlock,
	M_AXI_awcache       => M_AXI_awcache,
	M_AXI_awprot        => M_AXI_awprot,
	M_AXI_awqos         => M_AXI_awqos,
	M_AXI_awvalid       => M_AXI_awvalid,
	M_AXI_awready       => M_AXI_awready,
	M_AXI_wdata         => M_AXI_wdata,
	M_AXI_wstrb         => M_AXI_wstrb,
	M_AXI_wlast         => M_AXI_wlast,
	M_AXI_wvalid        => M_AXI_wvalid,
	M_AXI_wready        => M_AXI_wready,
	M_AXI_bid 		    => M_AXI_bid,
	M_AXI_bresp         => M_AXI_bresp,
	M_AXI_bvalid        => M_AXI_bvalid,
	M_AXI_bready        => M_AXI_bready,
	M_AXI_arid  	    => M_AXI_arid,
	M_AXI_araddr        => M_AXI_araddr,
	M_AXI_arlen         => M_AXI_arlen,
	M_AXI_arsize        => M_AXI_arsize,
	M_AXI_arburst       => M_AXI_arburst,
	M_AXI_arlock        => M_AXI_arlock,
	M_AXI_arcache       => M_AXI_arcache,
	M_AXI_arprot        => M_AXI_arprot,
	M_AXI_arqos         => M_AXI_arqos ,
	M_AXI_arvalid       => M_AXI_arvalid,
	M_AXI_arready       => M_AXI_arready,
	M_AXI_rid 		    => M_AXI_rid,
	M_AXI_rdata         => M_AXI_rdata,
	M_AXI_rresp         => M_AXI_rresp,
	M_AXI_rlast         => M_AXI_rlast,
	M_AXI_rvalid        => M_AXI_rvalid,
	M_AXI_rready        => M_AXI_rready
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

    S_AXI_GP0_araddr => M_AXI_araddr,
    S_AXI_GP0_arburst => M_AXI_arburst,
    S_AXI_GP0_arcache => M_AXI_arcache,
    S_AXI_GP0_arid => M_AXI_arid,

    --adaptation
    S_AXI_GP0_arlen => M_AXI_arlen_ps,
    S_AXI_GP0_arlock => M_AXI_arlock_ps,

    S_AXI_GP0_arprot => M_AXI_arprot,
    S_AXI_GP0_arqos => M_AXI_arqos,
    S_AXI_GP0_arready => M_AXI_arready,
    S_AXI_GP0_arsize => M_AXI_arsize,
    --S_AXI_GP0_aruser => '0',
    S_AXI_GP0_arvalid => M_AXI_arvalid,
    S_AXI_GP0_awaddr => M_AXI_awaddr,
    S_AXI_GP0_awburst => M_AXI_awburst,
    S_AXI_GP0_awcache => M_AXI_awcache,
    S_AXI_GP0_awid => M_AXI_awid,

    --adaptation
    S_AXI_GP0_awlen => M_AXI_awlen_ps,
    S_AXI_GP0_awlock => M_AXI_awlock_ps,

    S_AXI_GP0_awprot => M_AXI_awprot,
    S_AXI_GP0_awqos => M_AXI_awqos,
    S_AXI_GP0_awready => M_AXI_awready,
    S_AXI_GP0_awsize => M_AXI_awsize,
    --S_AXI_GP0_awuser => '0',
    S_AXI_GP0_awvalid => M_AXI_awvalid,
    S_AXI_GP0_bid => M_AXI_bid,
    S_AXI_GP0_bready => M_AXI_bready,
    S_AXI_GP0_bresp => M_AXI_bresp,
    S_AXI_GP0_bvalid => M_AXI_bvalid,
    S_AXI_GP0_rdata => M_AXI_rdata,
    S_AXI_GP0_rid => M_AXI_rid,
    S_AXI_GP0_rlast => M_AXI_rlast,
    S_AXI_GP0_rready => M_AXI_rready,
    S_AXI_GP0_rresp => M_AXI_rresp,
    S_AXI_GP0_rvalid => M_AXI_rvalid,
    S_AXI_GP0_wdata => M_AXI_wdata,
    S_AXI_GP0_wlast => M_AXI_wlast,
    S_AXI_GP0_wready => M_AXI_wready,
    S_AXI_GP0_wstrb => M_AXI_wstrb,
    S_AXI_GP0_wvalid => M_AXI_wvalid,
    S_AXI_GP0_wid => M_AXI_wid,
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
