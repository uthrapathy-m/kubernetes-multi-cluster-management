terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }

  backend "s3" {
    bucket = "uthrapathy-terraform-state"
    key    = "k8s-multi-cluster/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.primary_region
  alias  = "primary"
}

provider "aws" {
  region = var.dr_region
  alias  = "dr"
}

# Production Cluster (Primary Region)
module "eks_production" {
  source = "../modules/eks"
  providers = {
    aws = aws.primary
  }

  cluster_name    = "production-cluster"
  cluster_version = "1.28"
  region          = var.primary_region
  
  vpc_cidr = "10.0.0.0/16"
  
  node_groups = {
    general = {
      desired_size = 3
      min_size     = 2
      max_size     = 5
      instance_types = ["t3.medium"]
    }
    monitoring = {
      desired_size = 2
      min_size     = 1
      max_size     = 3
      instance_types = ["t3.small"]
      labels = {
        role = "monitoring"
      }
    }
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
    Project     = "k8s-multi-cluster"
  }
}

# Staging Cluster (Primary Region)
module "eks_staging" {
  source = "../modules/eks"
  providers = {
    aws = aws.primary
  }

  cluster_name    = "staging-cluster"
  cluster_version = "1.28"
  region          = var.primary_region
  
  vpc_cidr = "10.1.0.0/16"
  
  node_groups = {
    general = {
      desired_size = 2
      min_size     = 1
      max_size     = 3
      instance_types = ["t3.small"]
    }
  }

  tags = {
    Environment = "staging"
    ManagedBy   = "terraform"
    Project     = "k8s-multi-cluster"
  }
}

# DR Cluster (DR Region)
module "eks_dr" {
  source = "../modules/eks"
  providers = {
    aws = aws.dr
  }

  cluster_name    = "dr-cluster"
  cluster_version = "1.28"
  region          = var.dr_region
  
  vpc_cidr = "10.2.0.0/16"
  
  node_groups = {
    general = {
      desired_size = 2
      min_size     = 2
      max_size     = 4
      instance_types = ["t3.medium"]
    }
  }

  tags = {
    Environment = "disaster-recovery"
    ManagedBy   = "terraform"
    Project     = "k8s-multi-cluster"
  }
}