
module "iam_assumable_role_ebs_csi" {
  source       = "terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc"
  version      = "~> 5.58.0"

  create_role  = true
  role_name    = "${var.environment_name}-ebs-csi"
  provider_url = module.eks_cluster.cluster_oidc_issuer_url

  role_policy_arns = [
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  ]

  oidc_fully_qualified_subjects = [
    "system:serviceaccount:kube-system:ebs-csi-controller-sa"
  ]
}

resource "aws_eks_addon" "ebs_csi" {
  cluster_name             = module.eks_cluster.cluster_name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = module.iam_assumable_role_ebs_csi.iam_role_arn
  tags = var.tags
}
