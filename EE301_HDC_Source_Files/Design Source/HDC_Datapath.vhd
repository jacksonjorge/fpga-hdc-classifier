library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity HDC_Datapath is
 port(
  clk, rst: in std_logic;
  --external data input for selecting the test hypervector
  -- selecting the test hypervector can be done through the HDC_TB by chaning its for t in x1 to x2 loop
  -- to choose test hypervector 3 the user would change the code to, for t in 3 to 3 loop
  -- if this code was applied to a fpga board or some hardware the test index can come from changing 7 switches representing the 7 bits to choose either of the 128 test HVs
  test_index: in std_logic_vector(6 downto 0);
  
  --Control signals received from the controller
  test_ld, addr_sel, query_ld, class_ld: in std_logic;
  class_clr, class_inc: in std_logic;
  bit_clr, bit_inc: in std_logic;
  score_clr, compare_en: in std_logic;
  best_clr, best_ld: in std_logic;
  -- Conditions returned to controller
  last_bit, better, last_class: out std_logic;
  --Predicted Class
  guess: out std_logic_vector(4 downto 0)
  );
 end entity HDC_Datapath;
 
 architecture RTL of HDC_Datapath is
 
 --Datapath registers
 
 --stores the selected test HV number
 signal test_sel: unsigned(6 downto 0) := (others => '0');
 -- tracks the current class being compared
 signal class_idx: unsigned(4 downto 0) := (others => '0');
 -- tracks the current bit being compared
 signal bit_idx: unsigned (9 downto 0) := (others => '0');
 -- stores the current score and the highest score found
 signal score, best_score: unsigned(10 downto 0) := (others => '0');
 --stores the class with the highest score
 signal best_class: unsigned (4 downto 0) := (others => '0');
 signal queryHV, classHV: std_logic_vector(1023 downto 0) := (others => '0');
 --RAM connections
 signal ram_addr_r: std_logic_vector(7 downto 0);
 signal ram_data_out: std_logic_vector(1023 downto 0);
 
 --Result of comparing the selected test and class bits
 signal bit_match: std_logic;
 
 begin
 
 --RAM Address multiplexer
 -- addr_sel = 1 means selected test HV
 -- addr_sel= 0 means current class HV
 ram_addr_r <= std_logic_vector(to_unsigned(26, 8) + resize(test_sel, 8))
 when addr_sel = '1' else
 std_logic_vector(resize(class_idx, 8));
 -- Existing RAM module
 u_ram: entity work.Single_port_RAM_VHDL
 port map(
 RAM_ADDR_W => (others => '0'),
 RAM_ADDR_R => ram_addr_r,
 RAM_DATA_IN => (others => '0'),
 RAM_WR => '0',
 RAM_CLOCK => clk,
 RAM_DATA_OUT => ram_data_out
 );
 -- Checks whether the selected bits match, this is a XNOR operation
 bit_match <= '1'
 when queryHV(to_integer(bit_idx)) = classHV(to_integer(bit_idx))
 else '0';
 
 -- Conditions going back to controller
 last_bit <= '1' when bit_idx = to_unsigned(1023, 10) 
 else '0';
 last_class <= '1'
 when class_idx = to_unsigned(25, 5)
 else '0';
 better <= '1'
 when score > best_score
 else '0';
 --Final predicted class
 guess <= std_logic_vector(best_class);
 --Clocked register operations
 process(clk, rst)
 begin
 
 if rst = '1' then
 
 test_sel <= (others => '0');
 class_idx <=(others => '0');
 bit_idx <=(others => '0');
 score <= (others => '0');
 best_score <= (others => '0');
 best_class <= (others => '0');
 queryHV <=(others => '0');
 classHV <=(others => '0');
 
 elsif rising_edge(clk) then
 -- Saves the selected test index
 if test_ld = '1' then
  test_sel <= unsigned (test_index);
  end if;
  --Loads the hypervectors from the RAM
  if query_ld = '1' then
  queryHV <= ram_data_out;
  end if;
  
  if class_ld = '1' then
   classHV <= ram_data_out;
   end if;
   
   --Class counter
   if class_clr = '1' then
   class_idx <= (others => '0');
   elsif class_inc = '1' then
   class_idx <= class_idx + 1;
   end if;
   
   -- Bit counter
   if bit_clr = '1' then
   bit_idx <= (others => '0');
   elsif bit_inc = '1' then
   bit_idx <= bit_idx + 1;
   end if;
   
   --Matching bit score
   if score_clr = '1' then
   score <= (others => '0');
   elsif compare_en = '1' and bit_match = '1' then
   score <= score + 1;
   end if;
   
   --Stores the best score and its class
   if best_clr = '1' then 
   best_score <=(others => '0');
   best_class <=(others => '0');
   elsif best_ld = '1' then
   best_score <= score;
   best_class <= class_idx;
   end if;
   
   end if;
  end process;
 end architecture RTL;