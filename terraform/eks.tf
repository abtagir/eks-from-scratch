#EKS cluster
resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = var.kubernetes_version


  # For your admin access via AWS IAM caller
  access_config {
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {
    endpoint_public_access = true
    subnet_ids             = aws_subnet.public[*].id
    security_group_ids     = [aws_security_group.eks_cluster_sg.id]
  }

  tags = { Name = var.cluster_name }
}

# Node group IAM role is aws_iam_role.node
resource "aws_eks_node_group" "spot_nodes" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "${var.cluster_name}-spot-nodes"
  node_role_arn   = aws_iam_role.eks_node_role.arn
  subnet_ids      = aws_subnet.public[*].id
  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }

  capacity_type  = "SPOT"
  ami_type       = "AL2_x86_64" # AL2023 also works: "AL2023_x86_64_STANDARD"
  instance_types = var.node_instance_type

  update_config {
    max_unavailable = 1
  }

  launch_template {
    id      = aws_launch_template.node_lt.id
    version = aws_launch_template.node_lt.latest_version
  }

  depends_on = [
    aws_iam_role_policy_attachment.node_AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.node_AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.node_AmazonEC2ContainerRegistryReadOnly,
    aws_eks_cluster.this,
    aws_eks_addon.vpc_cni
  ]

  tags = {
    Name = "${var.cluster_name}-spot-nodes"
  }
}