# Idea: Kubernetes and Argo CD panel

Status: researched on 2026-12-25 against T3 Code `v0.1.18-nightly.20261225.6761`. The first version is built as [`07-kubernetes-tab`](../patches/07-kubernetes-tab.patch) and only reads. Actions that change something are [proposed below](#actions-to-decide-on), not built.

See whether the apps of the GitOps repo you are in are synced and healthy, and why a pod fails, without leaving T3 Code. It is not meant to replace k9s, Lens or the Argo CD web UI.

## What was found

| Question | Answer |
| --- | --- |
| Tools needed | Only `kubectl`. |
| Is an `argocd` login needed? | No. Apps are Kubernetes objects (`applications.argoproj.io`), and `kubectl get` returns their sync state, health, errors and list of resources. It needs read access to them in Argo CD's namespace. |
| A GitOps repo with ApplicationSets | They create one app per service and environment. The apps live in a namespace that often no kubectl context points at. |
| A repo with only Helm charts | Nothing in it says which apps deploy it. They are defined somewhere else. |

So an app can't be found by reading the repo's files. What always holds is that the app names the repo it deploys from.

## Design

```
my-cluster ⌄ / shop-dev ⌄                           ↻
This workspace
⚠ gateway-dev                               Progressing
    ⚠ gateway-6bf984669c-dgmm4               5 restarts
      CrashLoopBackOff · exit code 3 · back-off 2m40s…
● portal-dev
12 more apps in other namespaces · 1 failing
› Other apps                                          8
› Pods outside these apps                             1
14 apps  31 pods  1 failing
```

- **The cluster and namespace are always on top**, also while loading and on errors. An answer is kept with the scope it was read from, so one cluster's pods never show under another's name.
- **It never guesses a cluster.** The first time, it lists the contexts and contacts none of them. Those whose namespace the repo mentions come first. The choice is remembered per project, separately from kubectl's current context, which is neither used nor changed.
- **This workspace first.** An app belongs to it when one of its sources is one of the workspace's git remotes. HTTPS, SSH and Bitbucket's `/scm/` addresses count as the same.
- **Pods are matched through the app's resource list**: pod → ReplicaSet → Deployment, or Job → CronJob. The `app.kubernetes.io/instance` label is the fallback, for pods an operator makes.
- **Failing pods are always in sight** under their app, with the reason. A click adds the full message and events.
- **An app's warnings are shown too.** With a full quota there is no pod to look at, and only an event on the ReplicaSet says why.
- **Kubernetes' own words stay**, such as `CrashLoopBackOff`, because that is what people search for.

## Reading the cluster

It uses the Docker tab's hidden terminal. The rules in [docker-panel.md](./docker-panel.md#helper-terminal-test) apply here too.

1. Every call passes `--context` and a namespace, or `--all-namespaces`. A test fails if one doesn't, or if a script contains a command that changes something.
2. Templates pick single fields. A pod's environment variables, an app's Helm values and Secrets are never requested. A template error makes kubectl print the whole object, so only its first line may reach the screen.
3. Apps are read from all namespaces. If that is forbidden: the namespaces the repo's own Argo CD files name, then `argocd`, `openshift-gitops` and the namespace in view.
4. It refreshes every 15 seconds while the tab is visible. A refresh took 0.15 to 0.4 s on a local cluster.
5. `--request-timeout` is not enough: kubectl looks up the API several times, and a cluster behind a VPN that is off kept it busy for longer than 30 s. The tab stops it then.
6. When a cluster can't be reached, kubectl's own message is shown too, because it tells a proxy that wants a login from a VPN that is off. A login inside an address is removed from it.
7. Logs open in a normal terminal tab, with the context and namespace in the command.

## Limits

- The hidden terminal doesn't run your shell's startup files, so a `KUBECONFIG` set only there is ignored.
- Without read access to Argo CD's apps there is only a pod list, and it can't tell which pods belong to the workspace.
- Pods of an app that Argo CD deploys to another cluster are not shown.
- For apps in other namespaces, "failing" is only what Argo CD says. It calls a crash loop Progressing at first.
- The tab compares nothing with your branch. Argo CD deploys the revision the app names, which the open app row shows.

## Actions to decide on

None of these are built. Clusters are often shared and may be production, so each needs a yes first.

| Action | Would run | Suggestion |
| --- | --- | --- |
| Refresh app | Sets the `argocd.argoproj.io/refresh` annotation | Good first step: Argo CD only looks at git again. With auto-sync on, that can start a deployment. |
| Sync | Sets the app's `operation` field, or `argocd app sync` | Ask first and list what is out of sync. Leave out prune. Through `kubectl` this skips Argo CD's own permissions, so `argocd` with its login is the safer way. |
| Restart | `kubectl rollout restart` | Ask first and name the cluster and namespace. |
| Delete pod | `kubectl delete pod` | Ask first. Only for pods that have a controller. |
| Open shell | `kubectl exec -it` | Not on clusters marked as production. |
| Scale, edit, delete app, roll back | | Leave out. In a GitOps repo these belong in git, and auto-sync undoes most of them. |

Any of them should come with a per-context switch that is off by default.

Ideas that change nothing: Add to chat with the reason and last log lines, a row in the thread details card, a link to the app in Argo CD's web UI, and a diff between the thread's branch and the deployed revision.

## Tested

With T3 Code's end-to-end harness (real server and browser) against a throwaway k3s 1.33 cluster with Argo CD 3.2.1: healthy, crashing, bad image, missing Secret, unschedulable, over quota, never synced and wrong path; an admin, a user with access to apps and one namespace, a user with pods only, an expired login, and an unreachable cluster.

Looks: compared with T3 Code's Linked items tab in light and dark, with and without the Facelift theme, at the default width (540 px) and the narrowest (360 px). Right-to-left text is handled by T3 Code's rules but not seen, because T3 Code has no such language yet.

Also read-only against a plain local cluster without Argo CD, and against remote ones with an expired login or no connection. Proxy errors were simulated. **The tab has not been seen with a real production app yet.**

Not tested: Linux and Windows machines, OpenShift's project list, apps deployed to a second cluster, and clusters with thousands of pods.
