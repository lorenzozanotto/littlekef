package cmd

import (
	"fmt"
	"strconv"
	"strings"

	"github.com/spf13/cobra"
)

var volumeCmd = &cobra.Command{
	Use:   "volume",
	Short: "Control speaker volume",
}

var volumeGetCmd = &cobra.Command{
	Use:   "get",
	Short: "Print the current volume",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		v, err := client.GetVolume()
		if err != nil {
			return err
		}
		fmt.Printf("Volume: %d%%\n%s\n", v, progressBar(v, 100, 30))
		return nil
	},
}

var volumeSetCmd = &cobra.Command{
	Use:   "set <level>",
	Short: "Set volume to a specific level (0-100)",
	Args:  cobra.ExactArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		level, err := strconv.Atoi(args[0])
		if err != nil {
			return fmt.Errorf("invalid level: %s", args[0])
		}
		if level < 0 || level > 100 {
			return fmt.Errorf("level must be between 0 and 100")
		}
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.SetVolume(level); err != nil {
			return err
		}
		fmt.Printf("Volume set to %d%%\n%s\n", level, progressBar(level, 100, 30))
		return nil
	},
}

var volumeUpCmd = &cobra.Command{
	Use:   "up [amount]",
	Short: "Increase volume (default step: 5)",
	Args:  cobra.MaximumNArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		return adjustVolume(args, +1)
	},
}

var volumeDownCmd = &cobra.Command{
	Use:   "down [amount]",
	Short: "Decrease volume (default step: 5)",
	Args:  cobra.MaximumNArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		return adjustVolume(args, -1)
	},
}

func adjustVolume(args []string, sign int) error {
	step := 5
	if len(args) == 1 {
		n, err := strconv.Atoi(args[0])
		if err != nil || n < 0 {
			return fmt.Errorf("invalid amount: %s", args[0])
		}
		step = n
	}
	client, _, err := resolveSpeaker()
	if err != nil {
		return err
	}
	current, err := client.GetVolume()
	if err != nil {
		return err
	}
	newLevel := current + sign*step
	if newLevel < 0 {
		newLevel = 0
	} else if newLevel > 100 {
		newLevel = 100
	}
	if err := client.SetVolume(newLevel); err != nil {
		return err
	}
	fmt.Printf("Volume: %d%% -> %d%%\n%s\n", current, newLevel, progressBar(newLevel, 100, 30))
	return nil
}

// progressBar renders a simple ASCII progress bar for terminal display.
func progressBar(value, max, width int) string {
	if max <= 0 {
		max = 1
	}
	filled := value * width / max
	if filled < 0 {
		filled = 0
	} else if filled > width {
		filled = width
	}
	return "[" + strings.Repeat("#", filled) + strings.Repeat("-", width-filled) + "]"
}

func init() {
	volumeCmd.AddCommand(volumeGetCmd, volumeSetCmd, volumeUpCmd, volumeDownCmd)
	addSpeakerFlag(volumeGetCmd)
	addSpeakerFlag(volumeSetCmd)
	addSpeakerFlag(volumeUpCmd)
	addSpeakerFlag(volumeDownCmd)
	rootCmd.AddCommand(volumeCmd)
}
