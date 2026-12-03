# Introduction 
This rerpository contains the terraform scripts to provision the resources for landing zone. It has the resuable modules. Based on the new requirements or changes, the modules or scripts will grow eventually.

# Getting Started

## Modules
### welldyne-ec2
### welldyne-eip
### welldyne-gwlb
### welldyne-gwlbe
### welldyne-nlb
### welldyne-routetable
### welldyne-s3-bucket
### welldyne-scp
### welldyne-subnet
### welldyne-vpc

# Build and Test
Execute the below commands 
```
bash
terraform init
terraform fmt
terraform validate
terraform plan -out <name_changeid>.out Ex: CHG0035912.out
terraform apply -lock=true -auto-approve CHG0035912.out

``` 

# Contribute
Please discuss with DevOps operations team