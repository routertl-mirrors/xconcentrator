-------------------------------------------------------------------------------
-- Title      : Baseline network controller package
-- Project    : 
-------------------------------------------------------------------------------
-- File       : bnet_pkg.vhd
-- Author     : Wojciech Zabołotny  <wzab01@gmail.com>
-- Company    : 
-- Created    : 2023-04-16
-- Last update: 2023-12-08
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


package bnet_pkg is

  type BNET_INPUT_T is record
    valid   : std_logic;
    payload : BNET_PAYLOAD_T;
  end record BNET_INPUT_T;

  type BNET_INT_DATA_T is record
    valid     : std_logic;
    aux       : std_logic;
    is_filled : std_logic;
    target    : unsigned(NR_WIDTH-1 downto 0);
    payload   : BNET_PAYLOAD_T;
  end record BNET_INT_DATA_T;

  type BNET_INPUT_ARR_T is array (natural range <>) of BNET_INPUT_T;
  type BNET_OUTPUT_ARR_T is array (natural range <>) of BNET_PAYLOAD_T;
  type BNET_SWITCH_DATA_T is array (natural range <>) of BNET_INT_DATA_T;

  subtype bnet_target_t is unsigned(NR_WIDTH-1 downto 0);

  type bnet_target_arr_t is array ((2**NR_WIDTH)-1 downto 0) of bnet_target_t;

  constant C_BNET_NINPUTS            : integer := 2**NR_WIDTH;
  constant C_BNET_NLAYERS            : integer := NR_WIDTH;
  constant C_BNET_SWITCHES_PER_LAYER : integer := 2**(NR_WIDTH-1);
  constant C_BNET_NSWITCHES          : integer := C_BNET_NLAYERS * C_BNET_SWITCHES_PER_LAYER;

  -- For convenience we create constrained types for inputs and outputs
  -- of th concentrator
  subtype BNET_INPUT_ARR_CT is BNET_INPUT_ARR_T(C_BNET_NINPUTS-1 downto 0);
  subtype BNET_OUTPUT_ARR_CT is BNET_OUTPUT_ARR_T(C_BNET_NINPUTS-1 downto 0);

  constant C_BNET_INPUTS_EMPTY : BNET_INPUT_ARR_CT := (others => (valid => '-', payload => C_PAYLOAD_EMPTY));

  function bnet_next_input (
    constant layer  : integer range 0 to NR_WIDTH;
    constant output : integer range 0 to (2**NR_WIDTH)-1)
    return integer;

  -- function f_net_routing
  --   return bnet_routing_t;

  -- In the scalable version, the constants below must be recalculated...

end package bnet_pkg;

package body bnet_pkg is

  function bnet_next_input (
    constant layer  : integer range 0 to NR_WIDTH;
    constant output : integer range 0 to (2**NR_WIDTH)-1)
    return integer is
    variable res      : integer;
    variable out_nr   : unsigned(NR_WIDTH-1 downto 0);
    variable in_nr    : unsigned(NR_WIDTH-1 downto 0);
    variable repl_bit : integer;
  begin  -- function bnet_next_input
    out_nr := to_unsigned(output, NR_WIDTH);
    if layer = NR_WIDTH then
      -- This is the last layer, so we do the complete bits inversion
      for i in 0 to NR_WIDTH-1 loop
        in_nr(i) := out_nr(NR_WIDTH-1-i);
      end loop;  -- i
    elsif layer = 0 then
      in_nr := out_nr;
    else
      -- Initially copy out_nr to in_nr
      in_nr                      := out_nr;
      -- Calculate the number of the replaced bit
      repl_bit                   := NR_WIDTH-layer;
      -- 
      in_nr(repl_bit)            := out_nr(0);
      in_nr(repl_bit-1 downto 0) := out_nr(repl_bit downto 1);
    end if;
    res := to_integer(in_nr);
    return res;
  end function bnet_next_input;

end package body bnet_pkg;
