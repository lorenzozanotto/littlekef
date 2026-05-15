package cmd

import (
	"fmt"

	"github.com/spf13/cobra"
)

var infoCmd = &cobra.Command{
	Use:   "info",
	Short: "Show static information about the speaker",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, name, err := resolveSpeaker()
		if err != nil {
			return err
		}

		fmt.Printf("Profile:    %s\n", name)
		fmt.Printf("Host:       %s\n", client.Host)

		if devName, err := client.GetSpeakerName(); err == nil {
			fmt.Printf("Device:     %s\n", devName)
		}
		if mac, err := client.GetMacAddress(); err == nil {
			fmt.Printf("MAC:        %s\n", mac)
		}
		if model, version, err := client.GetFirmwareVersion(); err == nil {
			fmt.Printf("Model:      %s\n", model)
			fmt.Printf("Firmware:   %s\n", version)
		}
		return nil
	},
}

func init() {
	addSpeakerFlag(infoCmd)
	rootCmd.AddCommand(infoCmd)
}
