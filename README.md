# orderFoodSystem 点餐系统

![Go](https://img.shields.io/badge/Go-1.25+-00ADD8?style=flat&logo=go)
![go-zero](https://img.shields.io/badge/go--zero-1.10.0+-007d9c?style=flat)
![License](https://img.shields.io/badge/License-MIT-yellowgreen)

## 项目简介

这是一个基于 go-zero 框架开发的餐饮点餐系统，支持扫码点餐、外卖、堂食等多种点餐场景。

## 技术栈

| 类别 | 技术 |
|------|------|
| 后端框架 | go-zero v1.10.0 |
| 语言 | Go 1.25 |
| 数据库 | MySQL 8.0 |
| 缓存 | Redis |
| 网关 | Nginx |
| 容器化 | Docker |

## 项目架构

```
├── app/                          # 所有业务代码
│   ├── usercenter/               # 用户中心服务
│   │   ├── cmd/api/              # API服务
│   │   │   ├── desc/             # .api接口定义
│   │   │   ├── etc/              # 配置文件
│   │   │   └── internal/         # 业务逻辑
│   │   │       ├── config/       # 配置结构体
│   │   │       ├── handler/      # HTTP 处理器
│   │   │       ├── logic/        # 业务逻辑
│   │   │       ├── svc/          # 服务上下文
│   │   │       └── types/        # 请求/响应结构体
│   │   └── cmd/rpc/              # RPC服务
│   │       ├── pb/               # protobuf定义
│   │       └── internal/         # 业务逻辑
│   │           ├── config/
│   │           ├── server/
│   │           └── logic/
│   ├── travel/                   # 民宿服务 (同结构)
│   ├── order/                    # 订单服务
│   │   └── cmd/mq/               # 消息消费者
│   ├── payment/                  # 支付服务
│   └── mqueue/                   # 消息队列服务
│       ├── cmd/job/              # Asynq任务处理
│       └── cmd/scheduler/        # 定时任务
│
├── common/                       # 通用组件
│   ├── error/                    # 错误定义
│   ├── middleware/               # 中间件
│   ├── interceptor/              # 拦截器
│   ├── tool/                     # 工具函数
│   └── ctxdata/                  # 上下文数据
│
├── deploy/                       # 部署配置
│   ├── nginx/                    # Nginx配置
│   ├── filebeat/                 # 日志收集配置
│   ├── go-stash/                 # 日志处理配置
│   ├── prometheus/               # 监控配置
│   ├── script/                   # 脚本
│   │   ├── gencode/              # 代码生成命令
│   │   └── mysql/                # Model生成脚本
│   └── goctl/                    # goctl自定义模板
│
├── doc/                          # 项目文档
│   ├── chinese/                  # 中文文档
│   └── english/                  # 英文文档
│
├── data/                         # 中间件数据 (git忽略)
│
└── docker-compose.yml            # 项目启动配置

orderFoodSystem/
├── app/                      # 业务应用目录
│   ├── greet/               # 示例模块（模板）
│   │   ├── cmd/api/         # HTTP API 服务
│   │   ├── etc/             # 配置文件
│   │   └── internal/        # 内部包
│   │       ├── config/      # 配置结构体
│   │       ├── handler/     # HTTP 处理器
│   │       ├── logic/       # 业务逻辑
│   │       ├── svc/         # 服务上下文
│   │       └── types/       # 请求/响应结构体
│   └── order/               # 订单服务模块
│       ├── cmd/api/         # 订单 API 服务
│       ├── cmd/rpc/         # 订单 RPC 服务
│       └── model/           # 数据模型
├── deploy/                  # 部署配置
│   ├── sql/                 # 数据库脚本
│   └── nginx/               # Nginx 配置
└── README.md
```

## 目录说明

### app 模块结构

每个业务模块遵循以下目录结构：

```
module/
├── cmd/                      # 服务入口
│   ├── api/                 # HTTP REST API
│   │   ├── etc/             # 配置文件 (YAML)
│   │   ├── desc/            # API 定义文件 (.api)
│   │   └── internal/        # 内部实现
│   │       ├── config/      # 配置结构体
│   │       ├── handler/     # 路由和处理器
│   │       ├── svc/         # 依赖注入服务上下文
│   │       └── types/       # 请求/响应类型定义
│   └── rpc/                 # gRPC/RPC 服务
│       ├── etc/             # 配置文件
│       ├── pb/              # Protobuf 定义
│       └── internal/
│           ├── config/
│           ├── server/
│           └── logic/
├── model/                    # 数据模型
└── *.api                     # API DSL 定义
```

## 快速开始

### 环境要求

- Go 1.25+
- Docker & Docker Compose
- MySQL 8.0+
- Redis

### 运行服务

```bash
# 启动 MySQL 和 Redis（使用 Docker）
docker-compose up -d mysql redis

# 生成 API 代码（修改 api 文件后）
goctl api go -api app/order/cmd/api/desc/order.api -dir app/order/cmd/api

# 生成 RPC 代码（修改 proto 文件后）
goctl rpc protoc app/order/cmd/rpc/pb/order.proto --go_opt=Mpb=./pb --gogrpc_opt=pb=./pb

# 运行 API 服务
go run app/order/cmd/api/order.go -f app/order/cmd/api/etc/order.yaml

# 运行 RPC 服务
go run app/order/cmd/rpc/order.go -f app/order/cmd/rpc/etc/order.yaml
```

### Docker 部署

```bash
# 构建并启动所有服务
docker-compose up -d

# 查看服务状态
docker-compose ps
```

## 业务模块

### 1. 用户模块 (orderfood_user)

数据库表：
- `users` - 用户表
- `addresses` - 地址表
- `favorite_restaurants` - 收藏店铺
- `favorite_dishes` - 收藏菜品

### 2. 店铺模块 (orderfood_store)

数据库表：
- `stores` - 商家/店铺表
- `tables` - 桌位表（扫码点餐用）

### 3. 菜品模块 (orderfood_dish)

数据库表：
- `dishes` - 菜品表
- `dish_categories` - 菜品分类
- `specs` - 菜品规格
- `spec_values` - 规格值
- `dish_specs` - 菜品规格关联
- `combos` - 套餐表
- `combo_items` - 套餐项

### 4. 订单模块 (orderfood_order)

数据库表：
- `orders` - 订单主表
- `order_items` - 订单项

## 配置说明

### API 服务配置 (app/*/cmd/api/etc/*.yaml)

```yaml
Name: order-api
Host: 0.0.0.0
Port: 1001
Mode: dev

# JWT 配置
JwtAuth:
  AccessSecret: your-secret-key

# Redis 配置
Redis:
  Host: redis:6379
  Pass: your-password

# RPC 客户端配置
OrderRpcConf:
  Endpoints:
    - 127.0.0.1:2001
```

### RPC 服务配置 (app/*/cmd/rpc/etc/*.yaml)

```yaml
Name: order-rpc
ListenOn: 0.0.0.0:2001

# 数据库配置
DB:
  DataSource: user:password@tcp(host:3306)/database?charset=utf8mb4

# Redis 配置
Redis:
  Host: redis:6379
```

## 开发指南

详细开发指南请参考 [DEVELOP.md](./DEVELOP.md)

## API 文档

详细 API 接口文档请参考 [API.md](./API.md)

## 贡献指南

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/xxx`)
3. 提交更改 (`git commit -m 'Add xxx'`)
4. 推送到分支 (`git push origin feature/xxx`)
5. 创建 Pull Request

## 许可证

MIT License
