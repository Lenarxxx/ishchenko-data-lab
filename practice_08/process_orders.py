from pathlib import Path

import json

def parse_line(line: str) -> dict | None:
    line_d = json.loads(line)
    if line_d.get("total_amount") is not None:
        line_d["total_amount"] = float(line_d["total_amount"])
        return line_d
    else:
        return None 

def summarize_file(path: Path) -> dict:
    summary = {"orders_cnt": 0, "total_amount": 0.0}
    with path.open(encoding="utf-8") as f:
        for line in f:
            order = parse_line(line)
            if order is not None:
                 summary["orders_cnt"] += 1
                 summary["total_amount"] += order["total_amount"]
    return summary


def load_report(path: Path) -> dict:
    if path.exists():
        with path.open(encoding="utf-8") as f:
            report = json.load(f)
            return report
    else:
        return {}

def save_report(report: dict, path: Path) -> None:
   path.parent.mkdir(exist_ok=True)
   with path.open("w", encoding="utf-8") as f:
       json.dump(report, f, ensure_ascii=False, indent=2)

def move_to_processed(path: Path) -> None:
    processed_dir = Path("processed")
    processed_dir.mkdir(exist_ok=True)
    destination = processed_dir / path.name
    path.rename(destination)

def main() -> None:
    data_dir = Path("incoming")
    order_paths = data_dir.glob("*.jsonl")
    order_paths_sorted = sorted(order_paths)
    report_path = Path("output") / "daily_report.json"
    if not order_paths_sorted:
        print ("Нових файлів немає")
        return
    report = load_report(report_path)
    for f in order_paths_sorted:
        daily_summary = summarize_file(f)
        date = f.stem.removeprefix("orders_")
        report[date] = daily_summary
    save_report(report, report_path)
    for file_path in order_paths_sorted:
        move_to_processed(file_path)

if __name__ == "__main__":
    main()