package server

import (
	"github.com/go-sphere/sphere-simple-layout/internal/server/api"
	wire "github.com/wireinject/silk"
)

var ProviderSet = wire.NewSet(
	api.NewWebServer,
)
