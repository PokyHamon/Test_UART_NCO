-- Module Name : ultrason_conversion.vhd
-- Purpose : Conversion des données captées par le détecteur HC-SR04
-- Knokwn issue :
-- version | date       | author | comment
--     0.1 | 2025/10/02 | HMN    | 
------------------------------------------
library IEEE; 
use IEEE.std_logic_1164.all; 
use IEEE.numeric_std.all;

library work;
use work.type_constant_pkg.all;

-- us = ultrason
entity ultrason_conversion is 
    generic(
        G_CLOCK_VALUE       : positive      := 50.0e6;
        G_TRIGGER_PULSE     : positive      := 83.3e3
    );
    port(
        -- general inputs
        i_clk_us            : in std_logic;
        i_rst_us            : in std_logic;
        -- specific port for us conversion
        i_echo              : in std_logic;
        i_start             : in std_logic;
        o_distance_raw      : out std_logic_vector(20 downto 0);
        o_distance_valid    : out std_logic;
        o_trigger           : out std_logic;    
        o_timeout           : out std_logic
    );
end ultrason_conversion;
		
architecture rtl of ultrason_conversion is 

type FSM_US is (idle, trig, wait_echo, measurement, valid);
signal FSM_US_STATE     : FSM_US;
 
signal s_compt_trig     : integer;
signal s_compt_measure  : integer;

begin

p_us_conversion : process(i_clk_us, i_rst_us)
begin
    -- reset check
    if i_rst_us = '1' then
        if rising_edge(i_clk_us) then
            case FSM_US_STATE is 
                when idle =>
                    s_compt_trig                <= 0;
                    s_compt_measure             <= 0;
                    o_trigger                   <= '0';
                    o_distance_raw              <= (others => '0');
                    o_distance_valid            <= '0';
                    if i_start = '1' then
                        FSM_US_STATE            <= trig;
                    end if;
                when trig =>
                    if s_compt_trig < 600 then
                        s_compt_trig            <= s_compt_trig + 1;
                        o_trigger               <= '1';
                    else 
                        o_trigger               <= '0';
                        s_compt_trig            <= 0;
                        FSM_US_STATE            <= wait_echo;
                    end if;
                when wait_echo =>
                    if i_echo = '1' then
                        FSM_US_STATE            <= measurement;
                    end if;
                when measurement =>
                    if i_echo = '1' then
                        s_compt_measure         <= s_compt_measure + 1;
                            if s_compt_measure = 1500000 then
                                o_timeout       <= '1';
                                FSM_US_STATE    <= valid;
                            end if;
                    else 
                        o_distance_raw          <= std_logic_vector(to_unisgned(s_compt_measure));
                        o_distance_valid        <= '1';
                        FSM_US_STATE            <= valid;
                    end if;
                when valid =>
                        s_compt_measure         <= 0;
                        o_distance_valid        <= '0';
                        o_timeout               <= '0';
                        FSM_US_STATE            <= idle;
            end case;
        end if;    
    end if;
end process;
end architecture; 








