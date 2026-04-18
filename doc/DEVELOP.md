# 点餐系统开发指南

本文档为开发人员提供详细的技术指导。

## 目录

1. [环境配置](#环境配置)
2. [项目结构](#项目结构)
3. [代码生成](#代码生成)
4. [新增 API 接口](#新增-api-接口)
5. [新增 RPC 服务](#新增-rpc-服务)
6. [数据库操作](#数据库操作)
7. [业务逻辑开发](#业务逻辑开发)
8. [测试与调试](#测试与调试)

---

## 环境配置

### 必要工具

```bash
# 安装 go-zero
go install github.com/zeromicro/go-zero/tools/goctl@latest

# 查看版本
goctl -v
```

### 配置文件说明

| 文件 | 用途 |
|------|------|
| `app/*/cmd/api/etc/*.yaml` | API 服务运行时配置 |
| `app/*/cmd/rpc/etc/*.yaml` | RPC 服务运行时配置 |
| `app/*/internal/config/config.go` | Go 配置结构体 |
| `.env` | 环境变量（可选） |

### 配置项详解

```yaml
# API 服务配置
Name: order-api              # 服务名称
Host: 0.0.0.0               # 监听地址
Port: 1001                  # 监听端口
Mode: dev                   # 运行模式: dev/test/prod

# JWT 认证
JwtAuth:
  AccessSecret: your-secret  # JWT 密钥
  TokenExpire: 3600         # Token 过期时间(秒)

# Redis 配置
Redis:
  Host: redis:6379
  Pass: password
  Type: node

# 数据库配置
DB:
  DataSource: user:pass@tcp(host:3306)/dbname?charset=utf8mb4

# RPC 客户端
RpcConf:
  Endpoints:
    - 127.0.0.1:2001
  NonBlock: true
```

---

## 项目结构

### 模块命名规范

```
app/
├── order/                   # 订单模块
│   ├── cmd/
│   │   ├── api/            # REST API 服务
│   │   └── rpc/            # RPC 服务
│   ├── model/              # 数据模型
│   └── *.api               # API 定义文件
└── user/                   # 用户模块（待开发）
```

---

## 代码生成

### 生成 API 服务代码

当修改了 `.api` 文件后，需要重新生成代码：

```bash
# 在项目根目录执行
goctl api go -api app/order/cmd/api/desc/order.api -dir app/order/cmd/api

# 参数说明
# -api: API 定义文件路径
# -dir: 输出目录
# -style: 命名风格 (gozero, go_zero)
```

### 生成 RPC 服务代码

```bash
# 生成 Protobuf
goctl rpc protoc app/order/cmd/rpc/pb/*.proto \
  --go_opt=Mpb=./pb \
  --gogrpc_opt=pb=./pb \
  --zrpc_out=true

# 或者使用 api2go 转换
goctl api go -api app/order/cmd/api/desc/order.api -dir app/order/cmd/api
```

### API 文件语法

```api
syntax = "v1"

info(
    title: "订单服务"
    desc: "订单服务 API"
    author: "YourName"
    email: "email@example.com"
    version: "v1"
)

import (
    "order/order.api"    # 导入类型定义
)

type (
    // 请求结构体
    CreateOrderReq {
        StoreId int64 `json:"storeId"`
        Items   []OrderItem `json:"items"`
    }

    // 响应结构体
    CreateOrderResp {
        OrderId string `json:"orderId"`
    }
)

// 路由定义
@server(
    prefix: order/v1        # URL 前缀
    group: order            # 分组
    jwt: JwtAuth            # 需要 JWT 认证
)
service order {
    @doc "创建订单"
    @handler createOrder
    post /order/create (CreateOrderReq) returns (CreateOrderResp)
}
```

---

## 新增 API 接口

### 步骤 1: 定义 API 类型

在 `app/order/cmd/api/desc/order/order.api` 中定义请求/响应类型：

```api
type (
    GetStoreReq {
        StoreId int64 `json:"storeId"`
    }
    GetStoreResp {
        Name string `json:"name"`
    }
)
```

### 步骤 2: 定义路由

在 `app/order/cmd/api/desc/order.api` 中添加路由：

```api
@server(
    prefix: order/v1
    group: store
)
service order {
    @doc "获取店铺信息"
    @handler getStore
    get /store/info (GetStoreReq) returns (GetStoreResp)
}
```

### 步骤 3: 生成代码

```bash
goctl api go -api app/order/cmd/api/desc/order.api -dir app/order/cmd/api
```

### 步骤 4: 实现业务逻辑

在 `app/order/cmd/api/internal/logic/` 中找到对应文件并实现：

```go
package logic

import (
    "context"
    
    "order/cmd/api/internal/svc"
    "order/cmd/api/internal/types"
)

type GetStoreLogic struct {
    ctx    context.Context
    svcCtx *svc.ServiceContext
}

func NewGetStoreLogic(ctx context.Context, svcCtx *svc.ServiceContext) *GetStoreLogic {
    return &GetStoreLogic{
        ctx:    ctx,
        svcCtx: svcCtx,
    }
}

func (l *GetStoreLogic) GetStore(req *types.GetStoreReq) (resp *types.GetStoreResp, err error) {
    // TODO: 实现业务逻辑
    return &types.GetStoreResp{
        Name: "示例店铺",
    }, nil
}
```

---

## 新增 RPC 服务

### 步骤 1: 定义 Protobuf

在 `app/order/cmd/rpc/pb/order.proto` 中定义：

```protobuf
syntax = "proto3";

option go_package = "./pb";

package pb;

message CreateOrderRequest {
    int64 store_id = 1;
}

message CreateOrderResponse {
    string order_id = 1;
}

service OrderRpc {
    rpc CreateOrder(CreateOrderRequest) returns (CreateOrderResponse);
}
```

### 步骤 2: 生成代码

```bash
# 先生成 protobuf
goctl rpc protoc app/order/cmd/rpc/pb/*.proto \
  --go_opt=Mpb=./pb \
  --gogrpc_opt=pb=./pb

# 在 rpc 目录执行
goctl rpc go -proto app/order/cmd/rpc/pb/order.proto -style gozero
```

### 步骤 3: 实现服务

在 `app/order/cmd/rpc/internal/server/` 中实现：

```go
package server

import (
    "context"
    
    "order/cmd/rpc/pb"
)

type OrderRpcServer struct {
    pb.UnimplementedOrderRpcServer
    svcCtx *svc.ServiceContext
}

func NewOrderRpcServer(svcCtx *svc.ServiceContext) *OrderRpcServer {
    return &OrderRpcServer{
        svcCtx: svcCtx,
    }
}

func (s *OrderRpcServer) CreateOrder(ctx context.Context, in *pb.CreateOrderRequest) (*pb.CreateOrderResponse, error) {
    // TODO: 实现业务逻辑
    return &pb.CreateOrderResponse{
        OrderId: "12345",
    }, nil
}
```

---

## 数据库操作

### 使用 goctl 生成 model

```bash
# 安装 MySQL 驱动
go get github.com/zeromicro/go-zero/tools/goctl/model/sql/mysql

# 生成 model
goctl model mysql datasource -url="user:password@tcp(127.0.0.1:3306)/database" -table="orders" -dir="./app/order/model"
```

### 常用 SQL 操作

```go
package model

import (
    "context"
    "time"
    
    "github.com/zeromicro/go-zero/core/stores/sqlx"
)

type OrderModel struct {
    db sqlx.SqlConn
}

// 创建订单
func (m *OrderModel) Insert(ctx context.Context, order *Orders) (int64, error) {
    query := `INSERT INTO orders (order_no, user_id, store_id, order_type, total_amount, actual_amount, order_time) 
              VALUES (?, ?, ?, ?, ?, ?, ?)`
    
    result, err := m.db.ExecCtx(ctx, query, 
        order.OrderNo, order.UserId, order.StoreId, order.OrderType,
        order.TotalAmount, order.ActualAmount, time.Now())
    
    if err != nil {
        return 0, err
    }
    
    return result.LastInsertId()
}

// 查询订单
func (m *OrderModel) FindOne(ctx context.Context, id int64) (*Orders, error) {
    query := "SELECT id, order_no, user_id, store_id, order_status FROM orders WHERE id = ?"
    
    var order Orders
    err := m.db.QueryRowCtx(ctx, &order, query, id)
    
    return &order, err
}

// 更新订单状态
func (m *OrderModel) UpdateStatus(ctx context.Context, id int64, status int) error {
    query := "UPDATE orders SET order_status = ?, updated_at = ? WHERE id = ?"
    
    _, err := m.db.ExecCtx(ctx, query, status, time.Now(), id)
    return err
}
```

---

## 业务逻辑开发

### 分层架构

```
handler/          # 接收请求、调用 logic
    └── routes.go
logic/            # 业务逻辑处理
    └── *logic.go
svc/              # 依赖注入容器
    └── servicecontext.go
model/            # 数据模型
types/            # 请求/响应类型
config/           # 配置结构体
```

### ServiceContext 依赖注入

```go
// app/order/cmd/api/internal/svc/servicecontext.go
package svc

import (
    "github.com/zeromicro/go-zero/core/stores/redis"
    "github.com/zeromicro/go-zero/core/stores/sqlx"
)

type ServiceContext struct {
    DB      sqlx.SqlConn
    Redis   *redis.Redis
}

func NewServiceContext(c *config.Config) *ServiceContext {
    return &ServiceContext{
        DB:    sqlx.NewMysql(c.DB.DataSource),
        Redis: redis.New(c.Redis.Host),
    }
}
```

### 在 Logic 中使用依赖

```go
type CreateOrderLogic struct {
    ctx    context.Context
    svcCtx *svc.ServiceContext
}

func NewCreateOrderLogic(ctx context.Context, svcCtx *svc.ServiceContext) *CreateOrderLogic {
    return &CreateOrderLogic{
        ctx:    ctx,
        svcCtx: svcCtx,
    }
}

func (l *CreateOrderLogic) CreateOrder(req *types.CreateOrderReq) error {
    // 使用 DB
    _, err := l.svcCtx.OrderModel.Insert(l.ctx, &model.Orders{
        // ...
    })
    
    // 使用 Redis
    _, err := l.svcCtx.Redis.Setex("key", "value", 3600)
    
    return err
}
```

---

## 测试与调试

### API 测试

```bash
# 使用 curl 测试
curl -X POST http://localhost:1001/order/v1/foodOrder/createFoodOrder \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{"TableId": 1, "StoreId": 1}'
```

### 常用调试命令

```bash
# 查看服务端口
netstat -tlnp | grep LISTEN

# 查看日志
docker logs container_name

# 实时日志
tail -f /var/log/app.log
```

### 代码检查

```bash
# 运行测试
go test ./...

# 代码格式化
go fmt ./...

# 静态分析
go vet ./...
```

---

## 常见问题

### Q: 修改 api 文件后代码没有更新？

A: 需要重新执行 `goctl api go` 命令生成代码。

### Q: RPC 调用失败？

A: 检查：
1. RPC 服务是否启动
2. 端口是否正确配置
3. 网络是否连通

### Q: 数据库连接失败？

A: 检查：
1. MySQL 服务是否运行
2. DataSource 配置是否正确
3. 用户权限是否足够

---

## 相关资源

- [go-zero 官方文档](https://go-zero.dev/cn/)
- [goctl 使用指南](https://go-zero.dev/cn/docs/goctl/goctl)
- [go-zero API 语法](https://go-zero.dev/cn/docs/zero-api/overview)
