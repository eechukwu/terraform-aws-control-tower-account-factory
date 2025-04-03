# Copyright Amazon.com, Inc. or its affiliates. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
#
output "codeconnections_connection_arn" {
  value = lookup(local.connection_arn, var.vcs_provider)
}

output "account_request_codepipeline_role_arn" {
  value = aws_iam_role.account_request_codepipeline_role.arn
}

output "account_provisioning_customizations_codepipeline_role_arn" {
  value = aws_iam_role.account_provisioning_customizations_codepipeline_role.arn
}
