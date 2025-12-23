```bash
vboxuser@ubuntu:~/AWS-SysOps-Journey$ which aws_completer
/usr/local/bin/aws_completer
vboxuser@ubuntu:~/AWS-SysOps-Journey$ echo $SHELL
/bin/bash
vboxuser@ubuntu:~/AWS-SysOps-Journey$ ps
    PID TTY          TIME CMD
   8351 pts/0    00:00:00 bash
   9019 pts/0    00:00:00 ps
vboxuser@ubuntu:~/AWS-SysOps-Journey$ vim ~/.bash
export PATH=/usr/local/bin/:$PATH
complete -C '/usr/local/bin/aws_completer' aws

vboxuser@ubuntu:~/AWS-SysOps-Journey$ source ~/.bashrc 
vboxuser@ubuntu:~/AWS-SysOps-Journey$ aws s
s3                              sagemaker-metrics               servicecatalog                  snow-device-management          sso-admin
s3api                           sagemaker-runtime               servicecatalog-appregistry      sns                             sso-oidc
s3control                       savingsplans                    servicediscovery                socialmessaging                 stepfunctions
s3outposts                      scheduler                       service-quotas                  sqs                             storagegateway
s3tables                        schemas                         ses                             ssm                             sts
s3vectors                       sdb                             sesv2                           ssm-contacts                    supplychain
sagemaker                       secretsmanager                  shield                          ssm-guiconnect                  support
sagemaker-a2i-runtime           securityhub                     signer                          ssm-incidents                   support-app
sagemaker-edge                  security-ir                     simspaceweaver                  ssm-quicksetup                  swf
sagemaker-featurestore-runtime  securitylake                    sms                             ssm-sap                         synthetics
sagemaker-geospatial            serverlessrepo                  snowball                        sso                             
vboxuser@ubuntu:~/AWS-SysOps-Journey$
```
