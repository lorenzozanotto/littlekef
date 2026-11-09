package cmd

import (
	"fmt"
	"text/tabwriter"
	"os"

	"github.com/lorenzo/yes-chef/internal/config"
	"github.com/lorenzo/yes-chef/internal/kef"
	"github.com/spf13/cobra"
)

var speakerSetDefaultOnAdd bool

var speakerCmd = &cobra.Command{
	Use:   "speaker",
	Short: "Manage saved speaker profiles",
}

var speakerAddCmd = &cobra.Command{
	Use:   "add <name> <host>",
	Short: "Add (or update) a saved speaker profile",
	Args:  cobra.ExactArgs(2),
	RunE: func(cmd *cobra.Command, args []string) error {
		name, host := args[0], args[1]

		// Test reachability before saving.
		client := kef.NewClient(host)
		if _, err := client.GetStatus(); err != nil {
			return fmt.Errorf("could not reach speaker at %s: %w", host, err)
		}

		cfg, err := config.Load()
		if err != nil {
			return err
		}
		if _, err := cfg.AddSpeaker(name, host, speakerSetDefaultOnAdd); err != nil {
			return err
		}
		fmt.Printf("Added speaker %q at %s\n", name, host)
		return nil
	},
}

var speakerListCmd = &cobra.Command{
	Use:   "list",
	Short: "List saved speakers",
	RunE: func(cmd *cobra.Command, args []string) error {
		cfg, err := config.Load()
		if err != nil {
			return err
		}
		if len(cfg.Speakers) == 0 {
			fmt.Println("No speakers configured. Add one with: kef speaker add <name> <host>")
			return nil
		}
		w := tabwriter.NewWriter(os.Stdout, 0, 0, 2, ' ', 0)
		fmt.Fprintln(w, "NAME\tHOST\tDEFAULT\tLAST SEEN")
		for _, s := range cfg.Speakers {
			def := ""
			if s.IsDefault {
				def = "*"
			}
			fmt.Fprintf(w, "%s\t%s\t%s\t%s\n", s.Name, s.Host, def, s.LastSeen.Format("2006-01-02 15:04"))
		}
		return w.Flush()
	},
}

var speakerRemoveCmd = &cobra.Command{
	Use:   "remove <name>",
	Short: "Remove a saved speaker profile",
	Args:  cobra.ExactArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		cfg, err := config.Load()
		if err != nil {
			return err
		}
		if err := cfg.RemoveSpeaker(args[0]); err != nil {
			return err
		}
		fmt.Printf("Removed speaker %q\n", args[0])
		return nil
	},
}

var speakerSetDefaultCmd = &cobra.Command{
	Use:     "set-default <name>",
	Aliases: []string{"default"},
	Short: "Mark a speaker as the default",
	Args:  cobra.ExactArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		cfg, err := config.Load()
		if err != nil {
			return err
		}
		if err := cfg.SetDefault(args[0]); err != nil {
			return err
		}
		fmt.Printf("Default speaker set to %q\n", args[0])
		return nil
	},
}

func init() {
	speakerAddCmd.Flags().BoolVarP(&speakerSetDefaultOnAdd, "default", "d", false, "set as default speaker")
	speakerCmd.AddCommand(speakerAddCmd, speakerListCmd, speakerRemoveCmd, speakerSetDefaultCmd)
	rootCmd.AddCommand(speakerCmd)
}
