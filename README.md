# orderFoodSystem
点餐系统


# 项目结构

greet/
├── etc/
│   └── greet-api.yaml     # 运行时配置（端口、超时等）
├── internal/
│   ├── config/            # 配置结构体
│   ├── handler/           # HTTP 处理器（路由绑定）
│   ├── logic/             # 业务逻辑（你需要填写的地方）
│   ├── svc/               # 服务上下文（依赖注入）
│   └── types/             # 请求/响应结构体
├── greet.go               # 程序入口
└── greet.api              # API DSL 定义文件
