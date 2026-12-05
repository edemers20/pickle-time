"use client";

import Link from "next/link";
import { Medal, Trophy } from "lucide-react";
import { EmptyState, PlayerAvatar, TeamDot, WithState } from "@/components/bits";
import {
  resultsRecap,
  teamLabel,
  teamRoster,
  tournamentComplete,
  type ResultsEntry,
  type TourneyState,
} from "@/lib/tourney";
import { cn } from "@/lib/utils";

export default function ResultsPage() {
  return <WithState>{(state) => <Results state={state} />}</WithState>;
}

function Results({ state }: { state: TourneyState }) {
  if (!tournamentComplete(state.matches)) {
    return (
      <div className="space-y-4">
        <header className="space-y-1">
          <p className="text-xs font-semibold uppercase tracking-[0.2em] text-muted-foreground">Results</p>
          <h1 className="font-display text-3xl font-bold uppercase">Not yet</h1>
        </header>
        <EmptyState title="The recap unlocks when the final score is in." />
        <p className="text-center text-sm text-muted-foreground">
          <Link href="/bracket" className="text-primary hover:underline">
            Watch the bracket
          </Link>{" "}
          until then.
        </p>
      </div>
    );
  }

  const entries = resultsRecap(state.teams, state.matches);
  return (
    <div className="space-y-4" data-testid="results-recap">
      <header className="space-y-1">
        <p className="text-xs font-semibold uppercase tracking-[0.2em] text-muted-foreground">Results</p>
        <h1 className="font-display text-3xl font-bold uppercase">The recap</h1>
        <p className="text-sm text-muted-foreground">Scroll through every pair, starting with the champions.</p>
      </header>

      <div
        className="results-scroll -mx-4 flex snap-y snap-mandatory flex-col gap-4 overflow-y-auto px-4 pb-8"
        style={{ maxHeight: "min(70vh, 36rem)" }}
      >
        {entries.map((entry) => (
          <ResultsCard key={`${entry.place}-${entry.team.id}`} entry={entry} state={state} />
        ))}
      </div>
    </div>
  );
}

function ResultsCard({ entry, state }: { entry: ResultsEntry; state: TourneyState }) {
  const players = teamRoster(entry.team.id, state.players);
  const record = `${entry.record.wins}-${entry.record.losses}`;
  const tone =
    entry.place === "champion"
      ? "from-amber-400/30 via-amber-300/10 to-transparent ring-amber-300/40"
      : entry.place === "second"
        ? "from-slate-300/25 via-slate-200/10 to-transparent ring-slate-300/30"
        : entry.place === "third"
          ? "from-orange-400/20 via-orange-300/5 to-transparent ring-orange-300/30"
          : entry.place === "semifinalist"
            ? "from-sky-400/15 via-transparent to-transparent ring-sky-300/20"
            : "from-muted/80 via-transparent to-transparent ring-border/60";

  return (
    <article
      data-testid={`results-card-${entry.order}`}
      className={cn(
        "snap-start rounded-2xl bg-gradient-to-br p-5 ring-1 fade-in",
        tone,
        entry.place === "champion" && "min-h-[14rem]",
      )}
      style={{ animationDelay: `${Math.min(entry.order, 8) * 40}ms` }}
    >
      <div className="mb-3 flex items-center justify-between gap-3">
        <p
          className={cn(
            "text-xs font-semibold uppercase tracking-[0.18em]",
            entry.place === "champion" ? "text-amber-300" : "text-muted-foreground",
          )}
        >
          {entry.title}
        </p>
        {entry.place === "champion" ? (
          <Trophy className="size-5 text-amber-300" />
        ) : entry.place === "second" || entry.place === "third" ? (
          <Medal className={cn("size-5", entry.place === "second" ? "text-slate-300" : "text-orange-300")} />
        ) : null}
      </div>

      <div className="flex items-start gap-3">
        <TeamDot color={entry.team.color} className="mt-2 size-3" />
        <div className="min-w-0 flex-1">
          <h2
            className={cn(
              "font-display font-bold uppercase leading-tight",
              entry.place === "champion" ? "text-3xl" : entry.place === "field" ? "text-xl" : "text-2xl",
            )}
          >
            {teamLabel(entry.team, state)}
          </h2>
          <p className="mt-1 text-sm text-muted-foreground">
            <span className="font-semibold tabular-nums text-foreground">{record}</span>
            {entry.record.played > 0 ? (
              <span>
                {" "}
                · {entry.record.pf} scored · {entry.record.pa} allowed
              </span>
            ) : null}
          </p>
        </div>
      </div>

      {players.length > 0 && (
        <ul className="mt-4 flex flex-wrap gap-3">
          {players.map((p) => (
            <li key={p.id} className="flex items-center gap-2">
              <PlayerAvatar player={p} size={36} />
              <div className="min-w-0">
                <p className="truncate text-sm font-medium">{p.name}</p>
                {p.nickname ? <p className="truncate text-xs text-muted-foreground">{p.nickname}</p> : null}
              </div>
            </li>
          ))}
        </ul>
      )}
    </article>
  );
}
