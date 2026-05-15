package cmd

import (
	"fmt"
	"os"

	"github.com/lorenzo/yes-chef/internal/config"
	"github.com/lorenzo/yes-chef/internal/kef"
	"github.com/spf13/cobra"
)

// speakerFlag is the global -s/--speaker override applied by commands that
// contact a speaker.
var speakerFlag string

var rootCmd = &cobra.Command{
	Use:           "kef",
	Short:         "Control KEF wireless speakers from the command line",
	Long:          "kef is a CLI for controlling KEF wireless speakers (LSX II and compatible models) over the local network.",
	SilenceUsage:  true,
	SilenceErrors: false,
}

// Execute runs the root command.
func Execute() {
	if err := rootCmd.Execute(); err != nil {
		os.Exit(1)
	}
}

// addSpeakerFlag registers the -s/--speaker flag on the given command.
func addSpeakerFlag(cmd *cobra.Command) {
	cmd.Flags().StringVarP(&speakerFlag, "speaker", "s", "", "speaker name or IP address (uses default if not set)")
}

// resolveSpeaker returns a connected client for the speaker selected by the
// user (-s flag, or default profile). If the value passed via -s is not a
// configured profile name, it is treated as a raw host/IP.
func resolveSpeaker() (*kef.Client, string, error) {
	cfg, err := config.Load()
	if err != nil {
		return nil, "", fmt.Errorf("load config: %w", err)
	}

	if speakerFlag != "" {
		if profile, ok := cfg.GetByName(speakerFlag); ok {
			return kef.NewClient(profile.Host), profile.Name, nil
		}
		// Treat as a raw host.
		return kef.NewClient(speakerFlag), speakerFlag, nil
	}

	if def, ok := cfg.GetDefault(); ok {
		return kef.NewClient(def.Host), def.Name, nil
	}

	return nil, "", fmt.Errorf("no speaker specified and no default configured. Use 'kef speaker add <name> <host>' first")
}
