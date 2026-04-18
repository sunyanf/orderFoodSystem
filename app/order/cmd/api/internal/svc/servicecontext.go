// Code scaffolded by goctl. Safe to edit.
// goctl 1.9.2

package svc

import (
	"orderFoodSystem/app/order/cmd/api/internal/config"
)

type ServiceContext struct {
	Config config.Config
}

func NewServiceContext(c config.Config) *ServiceContext {
	return &ServiceContext{
		Config: c,
	}
}
