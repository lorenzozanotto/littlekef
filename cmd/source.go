package cmd

import (
	"fmt"

	"github.com/lorenzo/yes-chef/internal/kef"
	"github.com/spf13/cobra"
)

var sourceCmd = &cobra.Command{
	Use:   "source",
	Short: "Control input source",
}

var sourceGetCmd = &cobra.Command{
	Use:   "get",
	Short: "Print the active input source",
	RunE: func(cmd *cobra.Command, args []string) error {
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		s, err := client.GetSource()
		if err != nil {
			return err
		}
		fmt.Printf("Source: %s\n", s)
		return nil
	},
}

var sourceSetCmd = &cobra.Command{
	Use:   "set <source>",
	Short: "Change the input source",
	Args:  cobra.ExactArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		src, ok := kef.ParseSource(args[0])
		if !ok {
			return fmt.Errorf("invalid source %q. Run 'kef source list' to see options", args[0])
		}
		client, _, err := resolveSpeaker()
		if err != nil {
			return err
		}
		if err := client.SetSource(src); err != nil {
			return err
		}
		fmt.Printf("Source set to %s\n", src)
		return nil
	},
}

var sourceListCmd = &cobra.Command{
	Use:   "list",
	Short: "List supported input sources",
	RunE: func(cmd *cobra.Command, args []string) error {
		fmt.Println("Available sources:")
		for _, s := range kef.AllSources {
			fmt.Printf("  %s\n", s)
		}
		return nil
	},
}

func init() {
	sourceCmd.AddCommand(sourceGetCmd, sourceSetCmd, sourceListCmd)
	addSpeakerFlag(sourceGetCmd)
	addSpeakerFlag(sourceSetCmd)
	rootCmd.AddCommand(sourceCmd)
}
