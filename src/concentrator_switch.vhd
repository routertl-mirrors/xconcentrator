-------------------------------------------------------------------------------
-- Title      : Switch for Benes or baseline network 
-- Project    : Benes or baseline network-based concentrator
-------------------------------------------------------------------------------
-- File       : concentrator_switch.vhd
-- Author     : Marek Guminski  <marek.guminski@pw.edu.pl>
--            : Wojciech Zabołotny <wojciech.zabolotny@pw.edu.pl>
-- Company    : Warsaw University of Technology
-- Created    : 2023-01-21
-- Last update: 2023-09-12
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: This block implements a single switch (swapper) in a Benes
--              or baseline network.
--
--              Development of this core is partially supported by the
--              European Union’s Horizon 2020 research and innovation programme
--              under grant agreement No 871072.
-------------------------------------------------------------------------------
-- Copyright (c) 2023
-- License    : Dual: GPL/BSD
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author          Description
-- 2023-01-21  1.0      M.Guminski      Created
-- 2023-04-20  1.0      W.Zabołotny     Adapted for a scalable cocncetrator
-- 2023-05-03  1.1      W.Zabołotny     Modified so that the target accompanies
--                                      the data.
-------------------------------------------------------------------------------


library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;               -- for type conversions

library work;
use work.bnet_pkg.all;

entity concentrator_switch is
  generic (
    layer      : integer range 0 to C_BNET_NLAYERS-1;
    registered : std_logic := '0');
  port (
    clk_i  : in  std_logic;
    data_i : in  BNET_SWITCH_DATA_T(1 downto 0);
    data_o : out BNET_SWITCH_DATA_T(1 downto 0)
    );
end concentrator_switch;

architecture concentrator_switch_arc of concentrator_switch is

  signal data_r : BNET_SWITCH_DATA_T(1 downto 0);
  signal swap_s : std_logic;

begin

  -- Decide if we should switch the data or not
  swpro : process(data_i) is
  begin  -- process
    if data_i(0).valid='1' then
      swap_s <= data_i(0).target(layer);
    elsif data_i(1).valid='1' then
      swap_s <= not data_i(1).target(layer);
    else
      swap_s <= '0';
    end if;
  end process swpro;

  spro : process (data_i, swap_s)
  begin
    if swap_s = '1' then
      data_r(1) <= data_i(0);
      data_r(0) <= data_i(1);
    else
      data_r <= data_i;
    end if;
  end process spro;

  g0 : if registered='1' generate
    regpro : process (clk_i)
    begin
      if (rising_edge(clk_i)) then
        data_o <= data_r;
      end if;
    end process regpro;
  end generate g0;

  g1 : if registered='0' generate
    data_o <= data_r;
  end generate g1;

end concentrator_switch_arc;

