import { useState } from "react"
import { ExternalLink, Minus, Plus, RotateCcw } from "lucide-react"

import reactLogo from "@/assets/react.svg"
import { ThemeToggle } from "@/components/theme-toggle"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import {
  Card,
  CardAction,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card"

export function App() {
  const [count, setCount] = useState(0)

  return (
    <main className="relative flex min-h-svh items-center justify-center overflow-hidden bg-muted/30 p-6">
      <div className="absolute inset-0 bg-[linear-gradient(to_right,var(--border)_1px,transparent_1px),linear-gradient(to_bottom,var(--border)_1px,transparent_1px)] bg-[size:36px_36px] opacity-35 [mask-image:linear-gradient(to_bottom,black,transparent_85%)]" />

      <div className="relative w-full max-w-xl">
        <div className="mb-5 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <img alt="Vite" className="size-10" src="/vite.svg" />
            <Plus className="size-4 text-muted-foreground" />
            <img alt="React" className="size-10" src={reactLogo} />
          </div>
          <ThemeToggle />
        </div>

        <Card>
          <CardHeader>
            <div className="mb-2 flex flex-wrap">
              <Badge>Vite</Badge>
              <Badge variant="secondary">React</Badge>
              <Badge variant="outline">shadcn/ui</Badge>
            </div>
            <CardTitle className="text-2xl">Your app is ready.</CardTitle>
            <CardDescription>
              Edit <code className="font-mono text-foreground">src/App.tsx</code>{" "}
              and save to test hot module replacement.
            </CardDescription>
            <CardAction>
              <Button
                aria-label="Reset counter"
                disabled={count === 0}
                onClick={() => setCount(0)}
                size="icon-sm"
                title="Reset counter"
                variant="ghost"
              >
                <RotateCcw />
              </Button>
            </CardAction>
          </CardHeader>

          <CardContent>
            <div className="flex min-h-32 items-center justify-center gap-5 rounded-xl border bg-background/70">
              <Button
                aria-label="Decrease count"
                onClick={() => setCount((value) => value - 1)}
                size="icon"
                variant="outline"
              >
                <Minus />
              </Button>
              <output className="min-w-20 text-center font-mono text-4xl font-semibold tabular-nums">
                {count}
              </output>
              <Button
                aria-label="Increase count"
                onClick={() => setCount((value) => value + 1)}
                size="icon"
              >
                <Plus />
              </Button>
            </div>
          </CardContent>

          <CardFooter className="flex-wrap gap-2 border-t">
            <Button
              nativeButton={false}
              render={<a href="https://vite.dev" rel="noreferrer" target="_blank" />}
              variant="outline"
            >
              Vite docs
              <ExternalLink data-icon="inline-end" />
            </Button>
            <Button
              nativeButton={false}
              render={<a href="https://ui.shadcn.com" rel="noreferrer" target="_blank" />}
              variant="ghost"
            >
              shadcn/ui
              <ExternalLink data-icon="inline-end" />
            </Button>
          </CardFooter>
        </Card>

        <p className="mt-4 text-center text-xs text-muted-foreground">
          Press <kbd className="rounded border bg-background px-1.5 py-0.5 font-mono">d</kbd>{" "}
          to toggle the theme.
        </p>
      </div>
    </main>
  )
}

export default App
