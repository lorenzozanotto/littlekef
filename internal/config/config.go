package config

import (
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"time"
)

// SpeakerProfile represents a saved speaker entry.
type SpeakerProfile struct {
	ID        string    `json:"id"`
	Name      string    `json:"name"`
	Host      string    `json:"host"`
	IsDefault bool      `json:"isDefault"`
	LastSeen  time.Time `json:"lastSeen"`
}

// Config is the on-disk configuration.
type Config struct {
	Speakers []SpeakerProfile `json:"speakers"`
}

// Path returns the absolute path to the config file.
func Path() (string, error) {
	home, err := os.UserHomeDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(home, ".config", "kef", "config.json"), nil
}

// Load reads and parses the config file. If the file does not exist, an empty
// config is returned.
func Load() (*Config, error) {
	p, err := Path()
	if err != nil {
		return nil, err
	}
	data, err := os.ReadFile(p)
	if err != nil {
		if os.IsNotExist(err) {
			return &Config{}, nil
		}
		return nil, err
	}
	var c Config
	if err := json.Unmarshal(data, &c); err != nil {
		return nil, fmt.Errorf("parse config: %w", err)
	}
	return &c, nil
}

// Save writes the config file (creating parent directories if needed).
func (c *Config) Save() error {
	p, err := Path()
	if err != nil {
		return err
	}
	if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
		return err
	}
	data, err := json.MarshalIndent(c, "", "  ")
	if err != nil {
		return err
	}
	return os.WriteFile(p, data, 0o644)
}

func newID() string {
	var b [16]byte
	_, _ = rand.Read(b[:])
	return hex.EncodeToString(b[:])
}

// AddSpeaker inserts (or updates by host) a speaker profile and persists.
func (c *Config) AddSpeaker(name, host string, setDefault bool) (*SpeakerProfile, error) {
	// If a speaker with this host already exists, update its name and lastSeen.
	for i := range c.Speakers {
		if c.Speakers[i].Host == host {
			c.Speakers[i].Name = name
			c.Speakers[i].LastSeen = time.Now()
			if setDefault {
				c.clearDefaults()
				c.Speakers[i].IsDefault = true
			}
			return &c.Speakers[i], c.Save()
		}
	}

	if setDefault {
		c.clearDefaults()
	}
	// If this is the first speaker, make it default automatically.
	if len(c.Speakers) == 0 {
		setDefault = true
	}
	sp := SpeakerProfile{
		ID:        newID(),
		Name:      name,
		Host:      host,
		IsDefault: setDefault,
		LastSeen:  time.Now(),
	}
	c.Speakers = append(c.Speakers, sp)
	return &sp, c.Save()
}

// RemoveSpeaker removes a speaker by name.
func (c *Config) RemoveSpeaker(name string) error {
	out := c.Speakers[:0]
	removed := false
	for _, s := range c.Speakers {
		if s.Name == name {
			removed = true
			continue
		}
		out = append(out, s)
	}
	if !removed {
		return fmt.Errorf("speaker %q not found", name)
	}
	c.Speakers = out
	// If we removed the default and other speakers exist, promote the first.
	if !c.hasDefault() && len(c.Speakers) > 0 {
		c.Speakers[0].IsDefault = true
	}
	return c.Save()
}

// SetDefault marks a speaker as the default.
func (c *Config) SetDefault(name string) error {
	idx := -1
	for i, s := range c.Speakers {
		if s.Name == name {
			idx = i
			break
		}
	}
	if idx == -1 {
		return fmt.Errorf("speaker %q not found", name)
	}
	c.clearDefaults()
	c.Speakers[idx].IsDefault = true
	return c.Save()
}

// GetByName returns a speaker profile by its name (case sensitive).
func (c *Config) GetByName(name string) (*SpeakerProfile, bool) {
	for i := range c.Speakers {
		if c.Speakers[i].Name == name {
			return &c.Speakers[i], true
		}
	}
	return nil, false
}

// GetDefault returns the default speaker, if any.
func (c *Config) GetDefault() (*SpeakerProfile, bool) {
	for i := range c.Speakers {
		if c.Speakers[i].IsDefault {
			return &c.Speakers[i], true
		}
	}
	return nil, false
}

func (c *Config) clearDefaults() {
	for i := range c.Speakers {
		c.Speakers[i].IsDefault = false
	}
}

func (c *Config) hasDefault() bool {
	for _, s := range c.Speakers {
		if s.IsDefault {
			return true
		}
	}
	return false
}
