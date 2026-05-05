-------------------------------------------------------------------------------
-- Title      : Baseline network controller target finder
-- Project    : 
-------------------------------------------------------------------------------
-- File       : bnet_find_target.vhd
-- Author     : Wojciech Zabołotny  <wzab@wzab.nasz.dom>
-- Company    : 
-- Created    : 2023-04-16
-- Last update: 2023-05-03
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description:
-------------------------------------------------------------------------------
-- Copyright (c) 2023
-- License    : Dual: GPL/BSD
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2023-04-16  1.0      wzab    Created
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;               -- for type conversions

library work;
use work.bnet_def_pkg.all;
use work.bnet_pkg.all;


entity bnet_find_target is
  port (
    occupancy      : in  unsigned(NR_WIDTH-1 downto 0);
    valid          : in  std_logic_vector((2**NR_WIDTH)-1 downto 0);
    out_valid      : out std_logic_vector((2**NR_WIDTH)-1 downto 0);
    aux_valid      : out std_logic_vector((2**NR_WIDTH)-1 downto 0);
    is_filled      : out std_logic;
    next_occupancy : out unsigned(NR_WIDTH-1 downto 0);
    targets        : out bnet_target_arr_t;
    clk            : in  std_logic);

end entity bnet_find_target;

architecture beh of bnet_find_target is




begin  -- architecture beh

  tgt1 : process (occupancy, valid) is
    variable nt     : integer;
    variable filled : std_logic;
  begin  -- process tgt1
    nt        := to_integer(occupancy);
    filled    := '0';
    targets   <= (others => (others => '-'));
    out_valid <= (others => '0');
    aux_valid <= (others => '0');
    for i in 0 to (2**NR_WIDTH)-1 loop
      if valid(i) = '1' then
        targets(i) <= to_unsigned(nt, NR_WIDTH);
        out_valid(i) <= '1';
        if filled = '1' then
          aux_valid(i) <= '1';
        end if;
        nt := nt + 1;
        if nt > (2**NR_WIDTH)-1 then
          nt     := 0;
          filled := '1';
        end if;
      end if;
    end loop;  -- i
    next_occupancy <= to_unsigned(nt, NR_WIDTH);
    is_filled      <= filled;
  end process tgt1;

end architecture beh;
