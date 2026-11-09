package cmd

import (
	"fmt"

	"github.com/spf13/cobra"
)

var powerCmd = &cobra.Command{
	Use:   "power",
	Short: "Control speaker power",
}

var powerOnCmd = &cobra.Command{
	Use:   "on",
	Short: "Wake the speaker",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, name, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.PowerOn(); err != nil {
			return err
		}
		fmt.Printf("%s powered on\n", name)
		return nil
	},
}

var powerOffCmd = &cobra.Command{
	Use:   "off",
	Short: "Put the speaker in standby",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, name, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.Shutdown(); err != nil {
			return err
		}
		fmt.Printf("%s powered off\n", name)
		return nil
	},
}

var powerStatusCmd = &cobra.Command{
	Use:   "status",
	Short: "Print the current power state",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		status, err := client.GetStatus()
		if err != nil {
			return err
		}
		fmt.Printf("Power: %s\n", status)
		return nil
	},
}

func init() {
	powerCmd.AddCommand(powerOnCmd, powerOffCmd, powerStatusCmd)
	addSpeakerFlag(powerOnCmd)
	addSpeakerFlag(powerOffCmd)
	addSpeakerFlag(powerStatusCmd)
	rootCmd.AddCommand(powerCmd)
}
