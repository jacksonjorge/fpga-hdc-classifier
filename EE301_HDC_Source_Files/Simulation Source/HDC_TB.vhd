library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity HDC_TB is
end entity HDC_TB;
architecture Simulation of HDC_TB is

signal clk: std_logic := '0';
signal rst: std_logic := '1';
signal start: std_logic := '0';

signal test_index:
 std_logic_vector(6 downto 0) := (others => '0');
 
 signal guess: std_logic_vector(4 downto 0);
 signal done: std_logic;
 signal finished: boolean := false;
 
 begin
 
 -- This makes the clock period be 10ns for a target of 100MHz
 -- Since if this was programmed on the Basys 3FPGA it has a built in 100MHz oscillator
 clk <= not clk after 5ns
  when not finished else '0';
  
  -- unit under test
  uut: entity work.HDC_Top
   port map(
    clk => clk,
    rst => rst,
    start => start,
    test_index => test_index,
    guess => guess,
    done => done
    );
    
stimulus: process
 variable result_class: integer;
 begin
 --The reset will begin at time 0
 -- reset will release n at the first falling edge of the clock at 10ns
 -- The first risign edge will occur at 5ns
 wait until falling_edge(clk);
 rst<= '0';
 
 --The testbench can test all 128 test hypervectors from this loop
 -- you can change it to for t in x1 to x2 loop where x1 is the the minimum Test HV
 -- and x2 is the max test HV from 127 to choose a test HV from our design
 -- but for this test bench it will be left as to test all 128 test hyper vectors
 -- to compare agaisnt all 26 class HVs by the controller and datapath
 for t in 0 to 127 loop
 
 -- the first test HV 0 stars by skipping the extra wait since 0>0 is false
 -- but all remaining test HVs start at a falling edge
 if t > 0 then 
 wait until falling_edge(clk);
 end if;
 
 -- selects the test HV using the 7 bit index, for the testbench it will start from test HV 0
 -- and then go up to the last test HV if the loop remains at for t in 0 to 127
 test_index <=
 std_logic_vector(to_unsigned(t, 7));
 
 --Begin the inference
 start <= '1';
 wait until falling_edge(clk);
 start <= '0';
 
 --wait for the inference to finish for 500us
 -- one inference took about 267.6us, 500us is plenty of time for the inference to finish
 --if it doesnt then it will report an error and prove something is wrong
 wait until done ='1' for 500us;
 assert done = '1'
 report "Timeout on test HV" & integer'image(t)severity failure;
 
  -- Read predicted class
  result_class:= to_integer(unsigned(guess));
  report "Test HV" & integer'image(t) & "predicted class" & integer'image(result_class);
  
  --This section checks selected predictions agains the existing expected predictions from the
  -- slightly modified python code where all the test HVs were tested against all 26 class HVs and output their predicted class
  -- the goal is to check if the VHDL simulation and code can replicate the same goal to confirm its functionality
  
  case t is 
   when 0 =>
    assert result_class = 4
    report "Test 0 mismatch" severity failure;
    
   when 1 =>
    assert result_class = 1
    report "Test 1 mismatch" severity failure;
    
   when 2 =>
    assert result_class = 9
    report "Test 2 mismatch" severity failure;
    
   when 3 =>
    assert result_class = 20
    report "Test 3 mismatch" severity failure;
    
    --code would be too long to check agaisnt them all, a text hyperlink file will be attached to the lab report
    -- to confirm from the terminal tcl console that it did match the expected 'guess' values just like in python
   when others =>
   null;
   end case;
 -- This waits for the controller to return to IDLE
 --since thats where done is 0 after the first inference went through all 11 states we created for our HLSM design
 wait until done = '0';
 end loop;
 
 report "PASS: Selected test hypervectors finished!"
 severity note;
 finished <= true;
 wait;
 end process;
 end architecture Simulation;