library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity HDC_Top is
    port(
     clk, rst, start: in std_logic;
     test_index: in std_logic_vector(6 downto 0);
     guess: out std_logic_vector(4 downto 0);
     done: out std_logic
     );
end entity HDC_Top;

architecture Structural of HDC_Top is

--Status signals fromm the datapath to the controller
signal last_bit, better, last_class: std_logic;

--These are the control signals from the controller to the datapath
signal test_ld, addr_sel, query_ld, class_ld: std_logic;
signal class_clr, class_inc: std_logic;
signal bit_clr, bit_inc: std_logic;
signal score_clr, compare_en: std_logic;
signal best_clr, best_ld: std_logic;

begin
-- Controller FSM
u_controller: entity work.HDC_Controller
 port map(
  clk => clk,
  rst => rst,
  start => start,
  last_bit => last_bit,
  better => better,
  last_class => last_class,
  test_ld => test_ld,
  addr_sel => addr_sel,
  query_ld => query_ld,
  class_ld => class_ld,
  class_clr => class_clr,
  class_inc => class_inc,
  bit_clr => bit_clr,
  bit_inc => bit_inc,
  score_clr => score_clr,
  compare_en => compare_en,
  best_clr => best_clr,
  best_ld => best_ld,
  done => done
  );
 
 --Datapath and RAM
u_datapath: entity work.HDC_Datapath
 port map(
 clk => clk,
 rst => rst,
 test_index => test_index,
 test_ld => test_ld,
 addr_sel => addr_sel,
 query_ld => query_ld,
 class_ld => class_ld,
 class_clr => class_clr,
 class_inc => class_inc,
 bit_clr => bit_clr,
 bit_inc => bit_inc,
 score_clr => score_clr,
 compare_en => compare_en,
 best_clr => best_clr,
 best_ld => best_ld,
 last_bit => last_bit,
 better => better,
 last_class => last_class,
 guess => guess
 );
end architecture Structural;