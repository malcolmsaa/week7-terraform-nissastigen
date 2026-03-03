resource "kubernetes_ingress_v1" "team_dashboard" {
  metadata {
    name      = "team-dashboard"
    namespace = var.namespace

    labels = {
      app = "team-dashboard"
    }

    annotations = {
      "cert-manager.io/cluster-issuer"                 = "letsencrypt-prod"
      "kubernetes.io/ingress.class"                    = "nginx"
      "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
      "nginx.ingress.kubernetes.io/ssl-protocols"      = "TLSv1.2 TLSv1.3"
    }
  }

  spec {
    rule {
      host = "nissastigen.chas.retro87.se"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "frontend-service"
              port {
                number = 80
              }
            }
          }
        }
      }
    }

    tls {
      hosts       = ["nissastigen.chas.retro87.se"]
      secret_name = "team-dashboard-tls"
    }
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations,
    ]
  }
}
