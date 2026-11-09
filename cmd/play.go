package cmd

import (
	"fmt"

	"github.com/spf13/cobra"
)

var playCmd = &cobra.Command{
	Use:   "play",
	Short: "Control playback",
}

var playPauseCmd = &cobra.Command{
	Use:     "pause",
	Aliases: []string{"toggle"},
	Short: "Toggle play/pause",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.TogglePlayPause(); err != nil {
			return err
		}
		fmt.Println("Play/pause toggled")
		return nil
	},
}

var playNextCmd = &cobra.Command{
	Use:   "next",
	Short: "Skip to next track",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.NextTrack(); err != nil {
			return err
		}
		fmt.Println("Skipped to next track")
		return nil
	},
}

var playPreviousCmd = &cobra.Command{
	Use:     "previous",
	Aliases: []string{"prev"},
	Short:   "Go to previous track",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.PreviousTrack(); err != nil {
			return err
		}
		fmt.Println("Went to previous track")
		return nil
	},
}

var playInfoCmd = &cobra.Command{
	Use:   "info",
	Short: "Show information about the currently playing track",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		pd, err := client.GetPlayerData()
		if err != nil {
			return err
		}
		if !pd.IsPlaying() {
			fmt.Println("Nothing is playing")
			return nil
		}
		if pd.Song.Title != "" {
			fmt.Printf("Title:  %s\n", pd.Song.Title)
		}
		if pd.Song.Artist != "" {
			fmt.Printf("Artist: %s\n", pd.Song.Artist)
		}
		if pd.Song.Album != "" {
			fmt.Printf("Album:  %s\n", pd.Song.Album)
		}
		return nil
	},
}

func init() {
	playCmd.AddCommand(playPauseCmd, playNextCmd, playPreviousCmd, playInfoCmd)
	addSpeakerFlag(playPauseCmd)
	addSpeakerFlag(playNextCmd)
	addSpeakerFlag(playPreviousCmd)
	addSpeakerFlag(playInfoCmd)
	rootCmd.AddCommand(playCmd)
}
