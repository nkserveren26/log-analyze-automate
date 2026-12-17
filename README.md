### AWSプロファイルを指定

```powershell
$env:AWS_PROFILE = "my-profile"
```

### SSOログイン（SSOプロファイルの場合）

```powershell
aws sso login --profile my-profile
```

### Terraform実行

```powershell
terraform init
terraform plan
terraform apply
```

### API パスの確認

```
terraform output -raw api_endpoint
```