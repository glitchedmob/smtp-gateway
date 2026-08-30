/*
Copyright 2026.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

// Package provider defines the contract between a delivery listener and a
// provider-specific message sender.
package provider

import "context"

// Message contains the SMTP envelope and raw RFC 5322 message submitted for
// delivery. Envelope values are kept separate because they can differ from the
// visible message headers.
type Message struct {
	EnvelopeFrom string
	Recipients   []string
	Data         []byte
}

// Receipt identifies a message accepted by a provider.
type Receipt struct {
	MessageID string
}

// Sender delivers raw messages through a provider API.
type Sender interface {
	Send(ctx context.Context, message Message) (Receipt, error)
}
