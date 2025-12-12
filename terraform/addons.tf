#############################################
# EKS managed add-ons: VPC CNI, kube-proxy, coredns
# Ensures validated versions and ordered creation.
#############################################

resource "aws_eks_addon" "vpc_cni" {
  cluster_name                 = aws_eks_cluster.this.name
  addon_name                   = "vpc-cni"
  resolve_conflicts_on_create  = "OVERWRITE"
  resolve_conflicts_on_update  = "OVERWRITE"
  timeouts {
  create = "10m"
  update = "10m"
  delete = "10m"
  }
  # (Optional IRSA) Uncomment after you add iam_irsa.tf below:
  # service_account_role_arn     = aws_iam_role.cni_irsa.arn
}

resource "aws_eks_addon" "kube_proxy" {
  cluster_name                 = aws_eks_cluster.this.name
  addon_name                   = "kube-proxy"
  resolve_conflicts_on_create  = "OVERWRITE"
  resolve_conflicts_on_update  = "OVERWRITE"
  depends_on                   = [aws_eks_node_group.spot_nodes]
  timeouts {
  create = "10m"
  update = "10m"
  delete = "10m"
  }
}

resource "aws_eks_addon" "coredns" {
  cluster_name                 = aws_eks_cluster.this.name
  addon_name                   = "coredns"
  addon_version               = "v1.11.4-eksbuild.24"
  resolve_conflicts_on_create  = "OVERWRITE"
  resolve_conflicts_on_update  = "OVERWRITE"
  depends_on                   = [aws_eks_node_group.spot_nodes]
  timeouts {
  create = "10m"
  update = "10m"
  delete = "10m"
  }
}
