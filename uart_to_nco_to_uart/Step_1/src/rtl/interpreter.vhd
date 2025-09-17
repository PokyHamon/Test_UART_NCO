-- Module Name : interpreter.vhd
-- Purpose : interprets the signal coming from the UART
-- Knokwn issue :
-- version | date       | author | comment
--         | 2025/09/10 | HMN    | 
---------------------------------------------------------------------------
library IEEE; 
  use IEEE.std_logic_1164.all; 
  use IEEE.numeric_std.all;

--library work;
--  use work.local_component_pkg.all;
--  use work.type_constant_pkg.all;

entity interpreter is 
  generic (
    G_SIZE_DATA_UART    : integer := 8;
    G_SIZE_PERIOD       : integer := 10;
    G_SIZE_GAIN         : integer := 10
  );
  port (
    --control signal
    i_reset_interpreter : in    std_logic;
    i_clk_interpreter   : in    std_logic;
    --data in
    i_rx_data_flag      : in    std_logic;
    i_rx_data           : in    std_logic_vector(G_SIZE_DATA_UART-1 downto 0);
    --data out
--    o_tx_data           : out   std_logic_vector(G_SIZE_DATA_UART-1 downto 0);
    o_dds_start         : out   std_logic;
    o_gain              : out   std_logic_vector(G_SIZE_GAIN-1 downto 0);
    o_period            : out   std_logic_vector(G_SIZE_PERIOD-1 downto 0)     
  );	
end interpreter;
		
architecture rtl of interpreter is 
--FSM declaration
type FSM_interpreter is (idle, check, gain, period, dds, fsm_error );
signal FSM_interpreter_state : FSM_interpreter;
--Signaux temporaires
signal s_2msb_rx_data           : std_logic_vector(1 downto 0);

signal s_change_to_do           : std_logic;
signal s_gain_chiffre           : integer                       :=0;
signal s_gain_exposant          : integer                       :=0; 
signal s_gain                   : integer                       :=1;
signal s_period_chiffre         : integer                       :=0;
signal s_period_exposant        : integer                       :=0;
signal s_period                 : integer                       :=1; 

signal s_gain_ok_flag           : std_logic;
signal compt_gain               : integer                       := 0;

signal s_period_ok_flag         : std_logic;
signal compt_period             : integer                       := 0;

signal s_dds_start              : std_logic;

signal s_flag_fsm_error         : std_logic;

signal f_fsm_idle               : std_logic;
signal f_fsm_check              : std_logic;
signal f_fsm_gain               : std_logic;
signal f_fsm_period             : std_logic;
signal f_fsm_dds                : std_logic;
signal f_fsm_error              : std_logic;

begin

fsm_process : process (i_reset_interpreter, i_clk_interpreter)
begin
    --Mise en place reset + clock
    if i_reset_interpreter = '1' then 
        if rising_edge(i_clk_interpreter) then
            s_2msb_rx_data <= i_rx_data(G_SIZE_DATA_UART-1 downto G_SIZE_DATA_UART-2);
            case FSM_interpreter_state is 
                when idle =>
                    ----------------------------------------------------------------------------
                    -- FLAG CHECK
                    ----------------------------------------------------------------------------
                    f_fsm_check     <= '0';
                    f_fsm_dds       <= '0';
                    f_fsm_error     <= '0';
                    f_fsm_gain      <= '0';
                    f_fsm_period    <= '0';
                    f_fsm_idle      <= '1';
                    ----------------------------------------------------------------------------
                    if i_rx_data_flag = '1' then
                        FSM_interpreter_state <= check;
                    end if;
                    s_gain_ok_flag      <= '0';
                    s_period_ok_flag    <= '0';
                    s_dds_start         <= '0';
                    s_flag_fsm_error    <= '0';
                when check =>
                    ----------------------------------------------------------------------------
                    -- FLAG CHECK
                    ----------------------------------------------------------------------------
                    f_fsm_check     <= '1';
                    f_fsm_dds       <= '0';
                    f_fsm_error     <= '0';
                    f_fsm_gain      <= '0';
                    f_fsm_period    <= '0';
                    f_fsm_idle      <= '0';
                    ----------------------------------------------------------------------------
                    case s_2msb_rx_data is
                        when "01" =>
                            FSM_interpreter_state <= dds;
                        when "10" =>
                            FSM_interpreter_state <= gain;
                        when "11" => 
                            FSM_interpreter_state <= period;
                        when others =>
                            FSM_interpreter_state <= fsm_error;
                    end case;
                when dds =>
                    ----------------------------------------------------------------------------
                    -- FLAG CHECK
                    ----------------------------------------------------------------------------
                    f_fsm_check     <= '0';
                    f_fsm_dds       <= '1';
                    f_fsm_error     <= '0';
                    f_fsm_gain      <= '0';
                    f_fsm_period    <= '0';
                    f_fsm_idle      <= '0';
                    ----------------------------------------------------------------------------
                    ---------------------------------------------------
                    -- Send the signal of ok to send a sinus : TO DO --
                    ---------------------------------------------------
                    if i_rx_data(G_SIZE_DATA_UART-3 downto 0) = "010101" then
                        s_dds_start <= '1';
                        FSM_interpreter_state <= idle;
                    else 
                        FSM_interpreter_state <= fsm_error;
                    end if;
                when gain =>
                    ----------------------------------------------------------------------------
                    -- FLAG CHECK
                    ----------------------------------------------------------------------------
                    f_fsm_check     <= '0';
                    f_fsm_dds       <= '0';
                    f_fsm_error     <= '0';
                    f_fsm_gain      <= '1';
                    f_fsm_period    <= '0';
                    f_fsm_idle      <= '0';
                    ----------------------------------------------------------------------------
                    s_gain_chiffre      <= to_integer(unsigned(i_rx_data (2 downto 0)));
                    s_gain_exposant     <= to_integer(unsigned(i_rx_data (5 downto 3)));
                    if compt_gain < s_gain_exposant then 
                        s_gain      <= s_gain * 10;
                        compt_gain  <= compt_gain + 1;
                    elsif compt_gain = s_gain_exposant then
                        s_gain <= s_gain_chiffre * s_gain * 10;
                        compt_gain <= 0; 
                        s_gain_ok_flag <= '1';
                    end if;
                    if s_gain_ok_flag = '1' then
                        FSM_interpreter_state <= idle;
                    end if;
                when period =>
                    ----------------------------------------------------------------------------
                    -- FLAG CHECK
                    ----------------------------------------------------------------------------
                    f_fsm_check     <= '0';
                    f_fsm_dds       <= '0';
                    f_fsm_error     <= '0';
                    f_fsm_gain      <= '0';
                    f_fsm_period    <= '1';
                    f_fsm_idle      <= '0';
                    ----------------------------------------------------------------------------
                    s_period_chiffre      <= to_integer(unsigned(i_rx_data (2 downto 0)));
                    s_period_exposant     <= to_integer(unsigned(i_rx_data (5 downto 3)));
                    if compt_period < s_period_exposant then 
                        s_period      <= s_period * 10;
                        compt_period  <= compt_period + 1;
                    elsif compt_period = s_gain_exposant then
                        s_period <= s_period_chiffre * s_period;
                        compt_period <= 0; 
                        s_period_ok_flag <= '1';
                    end if;
                    if s_period_ok_flag = '1' then
                        FSM_interpreter_state <= idle;
                        o_period        <= std_logic_vector(to_unsigned(s_period, o_period'length));
                    end if;
                when fsm_error =>
                    ----------------------------------------------------------------------------
                    -- FLAG CHECK
                    ----------------------------------------------------------------------------
                    f_fsm_check     <= '0';
                    f_fsm_dds       <= '0';
                    f_fsm_error     <= '1';
                    f_fsm_gain      <= '0';
                    f_fsm_period    <= '0';
                    f_fsm_idle      <= '0';
                    ----------------------------------------------------------------------------                  s_flag_fsm_error    <= '1';
                    FSM_interpreter_state <= idle;
            end case;
        end if;
    end if;
end process;            
o_dds_start     <= s_dds_start;
o_gain          <= std_logic_vector(to_unsigned(s_gain, o_gain'length));
--o_period        <= std_logic_vector(to_unsigned(s_period, o_period'length));
end architecture; 

























