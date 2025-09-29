# Copyright Amazon.com, Inc. or its affiliates. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
#
resource "aws_codepipeline" "aft_codecommit_customizations_codepipeline" {
  count         = local.vcs.is_codecommit ? 1 : 0
  name          = "${var.account_id}-customizations-pipeline"
  role_arn      = data.aws_iam_role.aft_codepipeline_customizations_role.arn
  pipeline_type = "V2"

  artifact_store {
    location = data.aws_s3_bucket.aft_codepipeline_customizations_bucket.id
    type     = "S3"

    encryption_key {
      id   = data.aws_kms_alias.aft_key.arn
      type = "KMS"
    }
  }

  stage {
    name = "Source"

    action {
      name             = "aft-global-customizations"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeCommit"
      version          = "1"
      output_artifacts = ["source-aft-global-customizations"]

      configuration = {
        RepositoryName       = data.aws_ssm_parameter.aft_global_customizations_repo_name.value
        BranchName           = data.aws_ssm_parameter.aft_global_customizations_repo_branch.value
        PollForSourceChanges = false
      }
    }

    action {
      name             = "aft-account-customizations"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeCommit"
      version          = "1"
      output_artifacts = ["source-aft-account-customizations"]

      configuration = {
        RepositoryName       = data.aws_ssm_parameter.aft_account_customizations_repo_name.value
        BranchName           = data.aws_ssm_parameter.aft_account_customizations_repo_branch.value
        PollForSourceChanges = false
      }
    }
  }

  stage {
    name = "Global-Customizations-Plan"
    
    action {
      name             = "Plan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-global-customizations"]
      output_artifacts = ["global-plan-output"]
      version          = "1"
      
      configuration = {
        ProjectName = var.aft_global_customizations_terraform_codebuild_name
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "PLAN",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-global-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }

  stage {
    name = "Global-Customizations-Approval"

    action {
      name     = "ManualApproval"
      category = "Approval"
      owner    = "AWS"
      provider = "Manual"
      version  = "1"
    }
  }

  stage {
    name = "Global-Customizations"
    action {
      name             = "Apply"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-global-customizations", "global-plan-output"]
      version          = "1"
      configuration = {
        ProjectName   = var.aft_global_customizations_terraform_codebuild_name
        PrimarySource = "source-aft-global-customizations"
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "APPLY",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-global-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }

  stage {
    name = "Account-Customizations-Plan"

    action {
      name             = "Plan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-account-customizations"]
      output_artifacts = ["account-plan-output"]
      version          = "1"
      
      configuration = {
        ProjectName = var.aft_account_customizations_terraform_codebuild_name
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "PLAN",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-account-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }

  stage {
    name = "Account-Customizations-Approval"

    action {
      name     = "ManualApproval"
      category = "Approval"
      owner    = "AWS"
      provider = "Manual"
      version  = "1"
    }
  }

  stage {
    name = "Account-Customizations"

    action {
      name             = "Apply"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-account-customizations", "account-plan-output"]
      version          = "1"
      configuration = {
        ProjectName   = var.aft_account_customizations_terraform_codebuild_name
        PrimarySource = "source-aft-account-customizations"
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "APPLY",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-account-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }
}

moved {
  from = aws_codepipeline.aft_codestar_customizations_codepipeline
  to   = aws_codepipeline.aft_codeconnections_customizations_codepipeline
}

resource "aws_codepipeline" "aft_codeconnections_customizations_codepipeline" {
  count         = local.vcs.is_codecommit ? 0 : 1
  name          = "${var.account_id}-customizations-pipeline"
  role_arn      = data.aws_iam_role.aft_codepipeline_customizations_role.arn
  pipeline_type = "V2"

  artifact_store {
    location = data.aws_s3_bucket.aft_codepipeline_customizations_bucket.id
    type     = "S3"

    encryption_key {
      id   = data.aws_kms_alias.aft_key.arn
      type = "KMS"
    }
  }

  stage {
    name = "Source"

    action {
      name             = "aft-global-customizations"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source-aft-global-customizations"]

      configuration = {
        ConnectionArn        = data.aws_ssm_parameter.codeconnections_connection_arn.value
        FullRepositoryId     = data.aws_ssm_parameter.aft_global_customizations_repo_name.value
        BranchName           = data.aws_ssm_parameter.aft_global_customizations_repo_branch.value
        DetectChanges        = false
        OutputArtifactFormat = "CODE_ZIP"
      }
    }

    action {
      name             = "aft-account-customizations"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source-aft-account-customizations"]

      configuration = {
        ConnectionArn        = data.aws_ssm_parameter.codeconnections_connection_arn.value
        FullRepositoryId     = data.aws_ssm_parameter.aft_account_customizations_repo_name.value
        BranchName           = data.aws_ssm_parameter.aft_account_customizations_repo_branch.value
        DetectChanges        = false
        OutputArtifactFormat = "CODE_ZIP"
      }
    }
  }

  stage {
    name = "Global-Customizations-Plan"

    action {
      name             = "Plan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-global-customizations"]
      output_artifacts = ["global-plan-output"]
      version          = "1"
      
      configuration = {
        ProjectName = var.aft_global_customizations_terraform_codebuild_name
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "PLAN",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-global-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }

  stage {
    name = "Global-Customizations-Approval"

    action {
      name     = "ManualApproval"
      category = "Approval"
      owner    = "AWS"
      provider = "Manual"
      version  = "1"
    }
  }

  stage {
    name = "Global-Customizations"

    action {
      name             = "Apply"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-global-customizations", "global-plan-output"]
      version          = "1"
      configuration = {
        ProjectName   = var.aft_global_customizations_terraform_codebuild_name
        PrimarySource = "source-aft-global-customizations"
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "APPLY",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-global-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }

  stage {
    name = "Account-Customizations-Plan"

    action {
      name             = "Plan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-account-customizations"]
      output_artifacts = ["account-plan-output"]
      version          = "1"
      
      configuration = {
        ProjectName = var.aft_account_customizations_terraform_codebuild_name
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "PLAN",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-account-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }

  stage {
    name = "Account-Customizations-Approval"

    action {
      name     = "ManualApproval"
      category = "Approval"
      owner    = "AWS"
      provider = "Manual"
      version  = "1"
    }
  }

  stage {
    name = "Account-Customizations"
    action {
      name             = "Apply"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source-aft-account-customizations", "account-plan-output"]
      version          = "1"
      configuration = {
        ProjectName   = var.aft_account_customizations_terraform_codebuild_name
        PrimarySource = "source-aft-account-customizations"
        EnvironmentVariables = jsonencode([
          {
            name  = "VENDED_ACCOUNT_ID",
            value = var.account_id,
            type  = "PLAINTEXT"
          },
          {
            name  = "MODE",
            value = "APPLY",
            type  = "PLAINTEXT"
          },
          {
            name  = "OUTPUT_FILE_NAME",
            value = "tf-account-customizations",
            type  = "PLAINTEXT"
          }
        ])
      }
    }
  }
}