package cmd

import (
	"fmt"

	"github.com/spf13/cobra"
)

var statusCmd = &cobra.Command{
	Use:   "status",
	Short: "Show a snapshot of the speaker's current state",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, name, err := resolveSpeaker()
		if err != nil {
			return err
		}

		fmt.Printf("Speaker: %s\n", name)

		if status, err := client.GetStatus(); err == nil {
			fmt.Printf("Power:   %s\n", status)
		} else {
			fmt.Printf("Power:   (unavailable: %v)\n", err)
		}

		if src, err := client.GetSource(); err == nil {
			fmt.Printf("Source:  %s\n", src)
		} else {
			fmt.Printf("Source:  (unavailable: %v)\n", err)
		}

		if vol, err := client.GetVolume(); err == nil {
			fmt.Printf("Volume:  %d%%\n%s\n", vol, progressBar(vol, 100, 30))
		} else {
			fmt.Printf("Volume:  (unavailable: %v)\n", err)
		}

		if pd, err := client.GetPlayerData(); err == nil && pd.IsPlaying() {
			fmt.Println("Playing: yes")
			if pd.Song.Title != "" {
				fmt.Printf("  Title:  %s\n", pd.Song.Title)
			}
			if pd.Song.Artist != "" {
				fmt.Printf("  Artist: %s\n", pd.Song.Artist)
			}
		} else {
			fmt.Println("Playing: no")
		}
		return nil
	},
}

func init() {
	addSpeakerFlag(statusCmd)
	rootCmd.AddCommand(statusCmd)
}
