# Inception of Things

Cluster Kubernetes leggeri creati da zero con Vagrant, K3s e K3d, fino a un deploy automatico in stile GitOps con Argo CD. Progetto della 42 Firenze.

| Parte | Contenuto | Strumenti |
| --- | --- | --- |
| `p1` | cluster K3s con due macchine, server e agent | Vagrant, K3s |
| `p2` | tre applicazioni su un nodo, instradate per nome host | K3s, Ingress |
| `p3` | deploy continuo da un repository Git | K3d, Argo CD |
| `bonus` | GitLab nel cluster (non completato) | Helm, GitLab, PostgreSQL, Redis, MinIO |

## Requisiti

Vagrant e VirtualBox. Ogni parte si avvia dalla propria cartella:

```bash
cd p1
vagrant up
```

Le parti usano lo stesso indirizzo IP, quindi va avviata una sola parte alla volta. Per eliminare le macchine: `vagrant destroy`.

`p1` legge il token del cluster (`K3S_CLUSTER_TOKEN`) da un file `.env`; il bonus legge da `bonus/scripts/.env` le credenziali dei servizi. Le chiavi SSH di `p1` non sono nel repository: le genera la prima macchina che parte.

I file con token e password non sono nel repository. Per provare il progetto, copia gli esempi e cambia i valori:

```bash
cp p1/.env.example p1/.env
cp bonus/scripts/.env.example bonus/scripts/.env
cp bonus/confs/s3-connection.example.yaml bonus/confs/s3-connection.yaml
```

Le chiavi di MinIO devono essere uguali in `bonus/scripts/.env` e in `s3-connection.yaml`.

## Parte 1: cluster a due nodi

- `gpirozziS` (192.168.56.110) è il server K3s, `gpirozziSW` (192.168.56.111) è l'agent.
- L'agent aspetta che l'API del server risponda sulla porta 6443 prima di unirsi al cluster.

```bash
vagrant ssh gpirozziS -c "kubectl get nodes -o wide"
```

## Parte 2: tre applicazioni e un Ingress

Tre Deployment nginx, ognuno con il proprio Service e una pagina presa da una ConfigMap. L'Ingress sceglie l'applicazione in base all'host:

| Host | Applicazione | Repliche |
| --- | --- | --- |
| `app1.com` | app 1 | 1 |
| `app2.com` | app 2 | 3 |
| qualsiasi altro | app 3 | 1 |

```bash
curl -H "Host: app2.com" http://192.168.56.110
```

## Parte 3: GitOps con Argo CD

K3d crea un cluster K3s dentro Docker. Argo CD osserva il repository [gpirozzi](https://github.com/giopiro99/gpirozzi) e applica i manifest della cartella `dev` nel namespace `dev`.

- `selfHeal` riporta il cluster allo stato descritto in Git se qualcuno lo modifica a mano.
- `prune` elimina le risorse tolte dal repository.

Per aggiornare l'applicazione basta un commit: nessun `kubectl apply` manuale.

```bash
vagrant ssh gpirozziS3 -c "kubectl get applications -n argocd && kubectl get pods -n dev"
```

## Bonus: GitLab nel cluster (non completato)

L'obiettivo era usare un GitLab locale al posto di GitHub come sorgente di Argo CD. La configurazione è scritta, ma il bonus non è stato portato a termine: la macchina virtuale richiede 7 GB di RAM e 3 CPU, troppi per il computer usato. Argo CD punta ancora al repository su GitHub.

Gli script installano GitLab con Helm nel namespace `gitlab`. PostgreSQL, Redis e MinIO (object storage) sono installati a parte e collegati tramite Secret, invece di usare quelli inclusi nel chart.

Una volta avviato GitLab, l'interfaccia si raggiunge con:

```bash
kubectl port-forward --address 0.0.0.0 svc/gitlab-webservice-default -n gitlab 8080:8181
```
