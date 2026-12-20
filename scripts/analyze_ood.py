"""Analyze cup stacking OOD rollouts and generate evaluation figures."""

import argparse
import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt


# Verified positional coverage of the r2 dataset.
Y_MIN = 6.38
Y_MAX = 6.58

SUCCESS_COLOR = "#26966B"
FAILURE_COLOR = "#D9534F"
COVERAGE_COLOR = "#2878B5"


def load_rollouts(path):
    """Load completed rollout episodes from a JSONL log."""
    with open(path, encoding="utf-8") as file:
        records = [json.loads(line) for line in file if line.strip()]

    episodes = [
        record for record in records
        if record["type"] == "episode"
        and record["status"] in ("succeeded", "failed")
    ]

    if not episodes:
        raise ValueError(f"No completed episodes found in {path}")

    return episodes


def success_count(episodes):
    return sum(ep["status"] == "succeeded" for ep in episodes)


def success_rate(episodes):
    return 100 * success_count(episodes) / len(episodes)


def object_position(episode, cup):
    return episode["factors"]["object_position"][cup]


def plot_success_comparison(baseline, ood, output_dir):
    """Figure 1: In-distribution versus OOD success rates."""
    groups = [baseline, ood]
    rates = [success_rate(group) for group in groups]

    fig, ax = plt.subplots(figsize=(7, 5))

    bars = ax.bar(
        ["In-distribution", "Out-of-distribution"],
        rates,
        color=[COVERAGE_COLOR, FAILURE_COLOR],
        width=0.5,
    )

    for bar, group, rate in zip(bars, groups, rates):
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            rate + 3,
            f"{rate:.0f}% ({success_count(group)}/{len(group)})",
            ha="center",
        )

    ax.set_ylim(0, 115)
    ax.set_ylabel("Success rate (%)")
    ax.set_title("ACT Policy Performance: ID vs OOD")
    ax.grid(axis="y", alpha=0.2)

    fig.tight_layout()
    fig.savefig(
        output_dir / "01_success_comparison.png",
        dpi=300,
    )
    plt.close(fig)


def plot_boundary_analysis(ood, output_dir):
    """Figure 2: Success rate by distance outside Y coverage."""
    bins = [
        (6.36, 6.37),
        (6.35, 6.36),
        (6.34, 6.35),
        (6.33, 6.34),
    ]

    labels = []
    rates = []
    counts = []

    print("\nPositional boundary analysis:")

    for low, high in bins:
        group = [
            ep for ep in ood
            if low <= object_position(ep, "blue_cup")[1] < high
        ]

        label = (
            f"{round((Y_MIN - high) * 100)}-"
            f"{round((Y_MIN - low) * 100)} cm"
        )

        successes = success_count(group)
        rate = success_rate(group) if group else float("nan")

        labels.append(label)
        rates.append(rate)
        counts.append(f"{successes}/{len(group)}")

        print(f"{label}: {successes}/{len(group)} ({rate:.1f}%)")

    fig, ax = plt.subplots(figsize=(7, 5))

    bars = ax.bar(
        labels,
        rates,
        color=COVERAGE_COLOR,
        width=0.6,
    )

    for bar, rate, count in zip(bars, rates, counts):
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            rate + 2 if count != "0/0" else 2,
            count if count != "0/0" else "N/A",
            ha="center",
        )

    ax.set_ylim(0, 100)
    ax.set_xlabel("Distance outside blue cup Y coverage")
    ax.set_ylabel("Success rate (%)")
    ax.set_title("Success Rate Beyond Training Coverage")
    ax.grid(axis="y", alpha=0.2)

    fig.tight_layout()
    fig.savefig(
        output_dir / "02_boundary_analysis.png",
        dpi=300,
    )
    plt.close(fig)


def plot_spatial_distribution(ood, output_dir):
    """Figure 3: Initial cup positions and rollout outcomes."""
    fig, axes = plt.subplots(1, 2, figsize=(11, 5))

    cups = [
        ("blue_cup", "Blue Cup", (8.80, 9.00)),
        ("pink_cup", "Pink Cup", (9.00, 9.20)),
    ]

    for ax, (cup, title, x_range) in zip(axes, cups):
        ax.axhspan(
            Y_MIN,
            Y_MAX,
            color=COVERAGE_COLOR,
            alpha=0.12,
            label="Verified coverage",
        )

        ax.axhline(
            Y_MIN,
            linestyle="--",
            color=COVERAGE_COLOR,
        )

        for status, color, marker in [
            ("failed", FAILURE_COLOR, "x"),
            ("succeeded", SUCCESS_COLOR, "o"),
        ]:
            positions = [
                object_position(ep, cup)
                for ep in ood
                if ep["status"] == status
            ]

            ax.scatter(
                [pos[0] for pos in positions],
                [pos[1] for pos in positions],
                color=color,
                marker=marker,
                s=45,
                label=status.capitalize(),
            )

        ax.set_xlim(x_range[0] - 0.01, x_range[1] + 0.01)
        ax.set_ylim(6.32, 6.59)
        ax.set_aspect("equal")
        ax.set_xlabel("X position (m)")
        ax.set_ylabel("Y position (m)")
        ax.set_title(title)
        ax.legend(fontsize=9)
        ax.grid(alpha=0.15)

    fig.suptitle("Spatial Distribution of OOD Rollout Outcomes")
    fig.tight_layout()

    fig.savefig(
        output_dir / "03_spatial_distribution.png",
        dpi=300,
    )
    plt.close(fig)


def main():
    parser = argparse.ArgumentParser(
        description="Analyze cup stacking OOD evaluation results."
    )

    parser.add_argument(
        "--baseline",
        type=Path,
        required=True,
        help="Path to the in-distribution rollout JSONL log.",
    )

    parser.add_argument(
        "--ood",
        type=Path,
        required=True,
        help="Path to the OOD rollout JSONL log.",
    )

    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("outputs/ood_analysis"),
        help="Directory for generated figures.",
    )

    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)

    baseline = load_rollouts(args.baseline)
    ood = load_rollouts(args.ood)

    plt.rcParams.update({"font.size": 11})

    print("Evaluation results:")
    print(
        f"ID: {success_count(baseline)}/{len(baseline)} "
        f"({success_rate(baseline):.1f}%)"
    )
    print(
        f"OOD: {success_count(ood)}/{len(ood)} "
        f"({success_rate(ood):.1f}%)"
    )

    plot_success_comparison(baseline, ood, args.output_dir)
    plot_boundary_analysis(ood, args.output_dir)
    plot_spatial_distribution(ood, args.output_dir)

    print(f"\nFigures saved to: {args.output_dir}")


if __name__ == "__main__":
    main()
