package kef

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"
)

// Source represents a KEF speaker physical input source.
type Source string

const (
	SourceWiFi      Source = "wifi"
	SourceBluetooth Source = "bluetooth"
	SourceTV        Source = "tv"
	SourceOptic     Source = "optic"
	SourceCoaxial   Source = "coaxial"
	SourceAnalog    Source = "analog"
	SourceUSB       Source = "usb"
)

// AllSources lists all supported physical input sources.
var AllSources = []Source{
	SourceWiFi,
	SourceBluetooth,
	SourceTV,
	SourceOptic,
	SourceCoaxial,
	SourceAnalog,
	SourceUSB,
}

// ParseSource normalizes and validates a source name.
func ParseSource(s string) (Source, bool) {
	norm := strings.ToLower(strings.TrimSpace(s))
	if norm == "optical" {
		return SourceOptic, true
	}
	for _, src := range AllSources {
		if string(src) == norm {
			return src, true
		}
	}
	return "", false
}

// Client communicates with a KEF wireless speaker over its local HTTP API.
type Client struct {
	Host       string
	httpClient *http.Client
}

// NewClient creates a new KEF speaker client for the given host/IP.
func NewClient(host string) *Client {
	return &Client{
		Host: host,
		httpClient: &http.Client{
			Timeout: 5 * time.Second,
		},
	}
}

type apiValue struct {
	Type              string `json:"type"`
	String            string `json:"string_,omitempty"`
	I32               *int   `json:"i32_,omitempty"`
	KefSpeakerStatus  string `json:"kefSpeakerStatus,omitempty"`
	KefPhysicalSource string `json:"kefPhysicalSource,omitempty"`
}

func (c *Client) getData(path string) ([]json.RawMessage, error) {
	u := fmt.Sprintf("http://%s/api/getData?path=%s&roles=value", c.Host, url.QueryEscape(path))
	resp, err := c.httpClient.Get(u)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		body, _ := io.ReadAll(resp.Body)
		return nil, fmt.Errorf("HTTP %d: %s", resp.StatusCode, strings.TrimSpace(string(body)))
	}

	var raw []json.RawMessage
	if err := json.NewDecoder(resp.Body).Decode(&raw); err != nil {
		return nil, fmt.Errorf("decode response: %w", err)
	}
	if len(raw) == 0 {
		return nil, fmt.Errorf("empty response for path %s", path)
	}
	return raw, nil
}

func (c *Client) getValue(path string) (*apiValue, error) {
	raw, err := c.getData(path)
	if err != nil {
		return nil, err
	}
	var val apiValue
	if err := json.Unmarshal(raw[0], &val); err != nil {
		return nil, fmt.Errorf("unmarshal value: %w", err)
	}
	return &val, nil
}

func (c *Client) setData(path, role string, value any) error {
	payload := map[string]any{
		"path":  path,
		"roles": role,
		"value": value,
	}
	body, err := json.Marshal(payload)
	if err != nil {
		return err
	}

	u := fmt.Sprintf("http://%s/api/setData", c.Host)
	resp, err := c.httpClient.Post(u, "application/json", bytes.NewReader(body))
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		respBody, _ := io.ReadAll(resp.Body)
		return fmt.Errorf("HTTP %d: %s", resp.StatusCode, strings.TrimSpace(string(respBody)))
	}
	return nil
}

// GetSpeakerName returns the user-assigned name of the speaker.
func (c *Client) GetSpeakerName() (string, error) {
	val, err := c.getValue("settings:/deviceName")
	if err != nil {
		return "", err
	}
	return val.String, nil
}

// GetMacAddress returns the primary MAC address of the speaker.
func (c *Client) GetMacAddress() (string, error) {
	val, err := c.getValue("settings:/system/primaryMacAddress")
	if err != nil {
		return "", err
	}
	return val.String, nil
}

// GetFirmwareVersion returns the speaker model and firmware version string.
func (c *Client) GetFirmwareVersion() (string, string, error) {
	val, err := c.getValue("settings:/releasetext")
	if err != nil {
		return "", "", err
	}
	parts := strings.SplitN(val.String, "_V", 2)
	if len(parts) == 2 {
		return parts[0], parts[1], nil
	}
	verVal, verErr := c.getValue("settings:/version")
	if verErr == nil && verVal.String != "" {
		return val.String, verVal.String, nil
	}
	return val.String, "", nil
}

// GetStatus returns the power status ("powerOn" or "standby").
func (c *Client) GetStatus() (string, error) {
	val, err := c.getValue("settings:/kef/host/speakerStatus")
	if err != nil {
		return "", err
	}
	return val.KefSpeakerStatus, nil
}

// PowerOn wakes the speaker from standby.
func (c *Client) PowerOn() error {
	return c.setData("settings:/kef/play/physicalSource", "value", map[string]any{
		"type":              "kefPhysicalSource",
		"kefPhysicalSource": "powerOn",
	})
}

// Shutdown puts the speaker into standby.
func (c *Client) Shutdown() error {
	return c.setData("settings:/kef/play/physicalSource", "value", map[string]any{
		"type":              "kefPhysicalSource",
		"kefPhysicalSource": "standby",
	})
}

// GetSource returns the active input source.
func (c *Client) GetSource() (Source, error) {
	val, err := c.getValue("settings:/kef/play/physicalSource")
	if err != nil {
		return "", err
	}
	return Source(val.KefPhysicalSource), nil
}

// SetSource switches the speaker to the given input source.
func (c *Client) SetSource(src Source) error {
	return c.setData("settings:/kef/play/physicalSource", "value", map[string]any{
		"type":              "kefPhysicalSource",
		"kefPhysicalSource": string(src),
	})
}

// GetVolume returns the current volume percentage (0-100).
func (c *Client) GetVolume() (int, error) {
	val, err := c.getValue("player:volume")
	if err != nil {
		return 0, err
	}
	if val.I32 == nil {
		return 0, fmt.Errorf("missing volume value")
	}
	return *val.I32, nil
}

// SetVolume sets the speaker volume percentage (0-100).
func (c *Client) SetVolume(level int) error {
	if level < 0 {
		level = 0
	} else if level > 100 {
		level = 100
	}
	return c.setData("player:volume", "value", map[string]any{
		"type": "i32_",
		"i32_": level,
	})
}

// TogglePlayPause toggles playback state.
func (c *Client) TogglePlayPause() error {
	return c.setData("player:player/control", "activate", map[string]any{
		"control": "pause",
	})
}

// NextTrack skips to the next track.
func (c *Client) NextTrack() error {
	return c.setData("player:player/control", "activate", map[string]any{
		"control": "next",
	})
}

// PreviousTrack returns to the previous track.
func (c *Client) PreviousTrack() error {
	return c.setData("player:player/control", "activate", map[string]any{
		"control": "previous",
	})
}

// SongInfo holds metadata about the currently playing track.
type SongInfo struct {
	Title  string
	Artist string
	Album  string
}

// PlayerData holds the current playback status and track metadata.
type PlayerData struct {
	State string
	Song  SongInfo
}

// IsPlaying reports whether the speaker is actively playing media.
func (pd *PlayerData) IsPlaying() bool {
	return pd != nil && pd.State == "playing"
}

type rawPlayerData struct {
	State      string `json:"state"`
	TrackRoles struct {
		Title     string `json:"title"`
		MediaData struct {
			MetaData struct {
				Artist string `json:"artist"`
				Album  string `json:"album"`
			} `json:"metaData"`
		} `json:"mediaData"`
	} `json:"trackRoles"`
}

// GetPlayerData queries the current player state and track metadata.
func (c *Client) GetPlayerData() (*PlayerData, error) {
	raw, err := c.getData("player:player/data")
	if err != nil {
		return nil, err
	}
	var rpd rawPlayerData
	if err := json.Unmarshal(raw[0], &rpd); err != nil {
		return nil, fmt.Errorf("unmarshal player data: %w", err)
	}
	return &PlayerData{
		State: rpd.State,
		Song: SongInfo{
			Title:  rpd.TrackRoles.Title,
			Artist: rpd.TrackRoles.MediaData.MetaData.Artist,
			Album:  rpd.TrackRoles.MediaData.MetaData.Album,
		},
	}, nil
}
