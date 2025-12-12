# Control-plane SG we pass to the cluster (attached to CP ENIs)
resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.cluster_name}-cluster-sg"
  description = "Security group for EKS control plane"
  vpc_id      = aws_vpc.this.id
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.cluster_name}-cluster-sg" }
}

# Node SG attached to instances in the node group
resource "aws_security_group" "eks_node_sg" {
  name        = "${var.cluster_name}-node-sg"
  description = "Security group for EKS worker nodes"
  vpc_id      = aws_vpc.this.id

  # node-to-node communication
  ingress {
    description = "All node-to-node communication"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  # Control plane to node HTTPS (443)
  ingress {
    description     = "Control plane to node HTTPS"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
  }

  # control plane to kubelet (10250) 
  ingress {
    description     = "Control plane to node kubelet"
    from_port       = 10250
    to_port         = 10250
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
  }

  # Allow LB health checks / app traffic (adjust as needed)
  ingress {
    description = "VPC to NodePort range (NLB health checks + traffic)"
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = ["10.10.0.0/16"]  # your VPC CIDR
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.cluster_name}-node-sg" }
}


# Allow NODE -> CUSTOM CONTROL-PLANE SG (HTTPS to API server)
resource "aws_security_group_rule" "cluster_api_from_nodes_443" {
  description              = "Allow nodes to call Kubernetes API via custom control-plane SG"
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_cluster_sg.id
  source_security_group_id = aws_security_group.eks_node_sg.id
}

# Also allow NODE -> EKS PRIMARY CLUSTER SG (defense-in-depth)
# EKS always associates the 'cluster primary' SG with control-plane ENIs.
# Adding this rule ensures access even if the API traffic hits the primary SG path.
resource "aws_security_group_rule" "primary_cluster_api_from_nodes_443" {
  description              = "Allow nodes to call Kubernetes API via EKS primary cluster SG"
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  # This is the EKS-created primary cluster SG ID exposed by the cluster resource
  security_group_id        = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_security_group.eks_node_sg.id
}
