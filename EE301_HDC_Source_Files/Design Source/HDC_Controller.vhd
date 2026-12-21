library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity HDC_Controller is
 port (
  clk, rst, start: in std_logic;
  
  --conditions coming from the datapath
  last_bit, better, last_class: in std_logic;
  
  --Control signals going to the datapath
  test_ld, addr_sel, query_ld, class_ld: out std_logic;
  class_clr, class_inc: out std_logic;
  bit_clr, bit_inc: out std_logic;
  score_clr, compare_en: out std_logic;
  best_clr, best_ld: out std_logic;
  
  --Output
  done: out std_logic
  );
end entity HDC_Controller;

architecture Behavioral of HDC_Controller is
 type state_t is(
  S0_IDLE,
  S1_INIT,
  S2_READ_Q,
  S3_SAVE_Q,
  S4_READ_C,
  S5_SAVE_C,
  S6_COMPARE,
  S7_CHECK_BEST,
  S8_UPDATE_BEST,
  S9_CHECK_CLASS,
  S10_NEXT_CLASS,
  S11_DONE
  );
  
  signal state, next_state: state_t:=S0_IDLE;
 
  begin
  
  --Stores the current state and updates it on each rising clock edge
  -- reset returns the controller to S0_IDLE
  process(clk, rst)
  begin
  if rst = '1' then
   state <= S0_IDLE;
  elsif rising_edge(clk) then
   state <= next_state;
  end if;
  end process;
  
  -- Determines the next state based on the current state and condiitons received from the datapath
  process(state, start, last_bit, better, last_class)
  begin
  -- stays in the current state unless a transiiton condition is met
   next_state <= state;
   case state is
   when S0_IDLE => if start = '1' then
    next_state <= S1_INIT;
   end if;
   
   when S1_INIT => next_state <= S2_READ_Q;
   when S2_READ_Q => next_state <= S3_SAVE_Q;
   when S3_SAVE_Q => next_state <= S4_READ_C;
   when S4_READ_C => next_state <= S5_SAVE_C;
   when S5_SAVE_C => next_state <= S6_COMPARE;
   when S6_COMPARE => 
   if last_bit = '1' then next_state <= S7_CHECK_BEST;
   end if;
   when S7_CHECK_BEST =>
   if better = '1' then next_state <= S8_UPDATE_BEST;
   else
   next_state <= S9_CHECK_CLASS;
   end if;
   when S8_UPDATE_BEST => next_state <= S9_CHECK_CLASS;
   when S9_CHECK_CLASS =>
   if last_class = '1' then next_state <= S11_DONE;
   else
   next_state <= S10_NEXT_CLASS;
   end if;
   
   when S10_NEXT_CLASS => next_state <= S4_READ_C;
   when S11_DONE => next_state <= S0_IDLE;
   
   end case;
   end process;
   
-- Controller output logic
process(state)
begin

--Sets all control signals to 0 unless the current state activates them
test_ld <= '0';
addr_sel <= '0';
query_ld <= '0';
class_ld <= '0';
class_clr <= '0';
class_inc <= '0';
bit_clr <= '0';
bit_inc <= '0';
score_clr <= '0';
compare_en <= '0';
best_clr <= '0';
best_ld <= '0';
done <= '0';

case state is
 when S1_INIT => 
  test_ld <= '1';
  class_clr <= '1';
  best_clr <= '1';
 
 when S2_READ_Q =>
  addr_sel <= '1';
 
 when S3_SAVE_Q =>
  query_ld <= '1';
  
 when S5_SAVE_C =>
  class_ld <= '1';
  bit_clr <= '1';
  score_clr <= '1';
 
 when S6_COMPARE =>
  compare_en <= '1';
  bit_inc <= '1';
  
 when S8_UPDATE_BEST =>
  best_ld <= '1';
  
 when S10_NEXT_CLASS =>
  class_inc <= '1';
  
 when S11_DONE =>
  done <= '1';
  
 when others =>
  null;
 end case;
 end process;
 end architecture Behavioral;