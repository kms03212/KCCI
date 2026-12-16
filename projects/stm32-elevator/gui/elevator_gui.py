import queue
import threading
import time
import tkinter as tk
from tkinter import messagebox, ttk

try:
    import serial
    from serial.tools import list_ports
except ImportError:
    serial = None
    list_ports = None


BG = "#eeeae0"
PANEL = "#fbfaf6"
PANEL_2 = "#e4e2db"
TEXT = "#172534"
MUTED = "#6e7479"
CYAN = "#24558c"
GREEN = "#39745a"
YELLOW = "#d98a2b"
RED = "#b63a32"
SHAFT = "#d8d5cc"
BORDER = "#c9c4b8"
SENSOR_OFF = "#b9bcb9"


class SerialWorker:
    def __init__(self, port, received):
        self.received = received
        self.serial = serial.Serial(port, 115200, timeout=0.2)
        self.running = True
        self.thread = threading.Thread(target=self._read_loop, daemon=True)
        self.thread.start()

    def _read_loop(self):
        while self.running:
            try:
                line = self.serial.readline().decode("utf-8", errors="replace").strip()
                if line:
                    self.received.put(line)
            except (serial.SerialException, OSError) as error:
                self.received.put("CONNECTION_ERROR," + str(error))
                break

    def send(self, text):
        self.serial.write(text.encode("ascii"))

    def close(self):
        self.running = False
        try:
            self.serial.close()
        except (serial.SerialException, OSError):
            pass


class ElevatorGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("Smart Elevator Control Center")
        self.root.geometry("1180x760")
        self.root.minsize(1060, 700)
        self.root.configure(bg=BG)

        self.rx_queue = queue.Queue()
        self.worker = None
        self.last_status_time = 0
        self.current_floor = 0
        self.target_floor = 0
        self.state = "OFFLINE"
        self.sensor_bits = "000"
        self.car_y = self.floor_y(1)
        self.car_target_y = self.car_y

        self.port_var = tk.StringVar()
        self.connection_var = tk.StringVar(value="연결 안 됨")
        self.state_var = tk.StringVar(value="OFFLINE")
        self.floor_var = tk.StringVar(value="-")
        self.target_var = tk.StringVar(value="-")
        self.time_var = tk.StringVar(value="--:--:--")
        self.temp_var = tk.StringVar(value="-- °C")
        self.hum_var = tk.StringVar(value="-- %")
        self.light_var = tk.StringVar(value="----")
        self.lamp_var = tk.StringVar(value="꺼짐")
        self.operation_var = tk.StringVar(value="보드 연결 대기 중")
        self.operation_detail_var = tk.StringVar(value="COM 포트를 선택한 뒤 연결을 눌러주세요")
        self.auto_floor_var = tk.StringVar(value="시간대별 자동 대기층: -")
        self.log_visible = False

        self.setup_styles()
        self.build_header()
        self.build_main()
        self.refresh_ports()
        self.draw_building()
        self.root.protocol("WM_DELETE_WINDOW", self.on_close)
        self.root.after(40, self.animate)
        self.root.after(50, self.poll_serial)
        self.root.after(1000, self.check_connection)

    def setup_styles(self):
        style = ttk.Style()
        style.theme_use("clam")
        style.configure(
            "Dark.TCombobox",
            fieldbackground=PANEL_2,
            background=PANEL_2,
            foreground=TEXT,
            arrowcolor=TEXT,
            bordercolor=BORDER,
            padding=7,
        )

    def build_header(self):
        header = tk.Frame(self.root, bg=BG)
        header.pack(fill="x", padx=28, pady=(20, 14))

        title_box = tk.Frame(header, bg=BG)
        title_box.pack(side="left")
        tk.Label(
            title_box,
            text="ELEVATOR / 01",
            bg=BG,
            fg=TEXT,
            font=("Malgun Gothic", 22, "bold"),
        ).pack(anchor="w")
        tk.Label(
            title_box,
            text="3층 승강기 운행 제어반",
            bg=BG,
            fg=MUTED,
            font=("Malgun Gothic", 10),
        ).pack(anchor="w")

        connect_box = tk.Frame(header, bg=BG)
        connect_box.pack(side="right", pady=4)
        self.port_combo = ttk.Combobox(
            connect_box,
            textvariable=self.port_var,
            width=16,
            state="readonly",
            style="Dark.TCombobox",
        )
        self.port_combo.pack(side="left", padx=(0, 8))
        tk.Button(
            connect_box,
            text="새로고침",
            command=self.refresh_ports,
            bg=PANEL_2,
            fg=TEXT,
            activebackground="#d6d2c8",
            activeforeground=TEXT,
            relief="flat",
            padx=12,
            pady=7,
            cursor="hand2",
        ).pack(side="left", padx=(0, 8))
        self.connect_button = tk.Button(
            connect_box,
            text="연결",
            command=self.toggle_connection,
            bg=CYAN,
            fg="white",
            activebackground="#173f6d",
            relief="flat",
            padx=20,
            pady=7,
            font=("Malgun Gothic", 10, "bold"),
            cursor="hand2",
        )
        self.connect_button.pack(side="left")
        self.stop_button = tk.Button(
            connect_box,
            text="■ 긴급 정지",
            command=self.emergency_stop,
            state="disabled",
            bg="#d8cbc7",
            disabledforeground="#9f8d89",
            fg="white",
            activebackground=RED,
            activeforeground="white",
            relief="flat",
            padx=16,
            pady=7,
            font=("Malgun Gothic", 10, "bold"),
            cursor="hand2",
        )
        self.stop_button.pack(side="left", padx=(8, 0))

    def build_main(self):
        body = tk.Frame(self.root, bg=BG)
        body.pack(fill="both", expand=True, padx=28, pady=(0, 24))
        body.grid_columnconfigure(0, weight=4)
        body.grid_columnconfigure(1, weight=5)
        body.grid_rowconfigure(0, weight=1)

        self.building_panel = tk.Frame(body, bg=PANEL, highlightthickness=1, highlightbackground=BORDER)
        self.building_panel.grid(row=0, column=0, sticky="nsew", padx=(0, 14))
        self.building_panel.grid_rowconfigure(1, weight=1)
        self.building_panel.grid_columnconfigure(0, weight=1)

        panel_header = tk.Frame(self.building_panel, bg=PANEL)
        panel_header.grid(row=0, column=0, sticky="ew", padx=18, pady=(16, 8))
        tk.Label(panel_header, text="운행 현황", bg=PANEL, fg=TEXT,
                 font=("Malgun Gothic", 14, "bold")).pack(side="left")
        self.connection_badge = tk.Label(
            panel_header,
            textvariable=self.connection_var,
            bg="#ead8d4",
            fg=RED,
            padx=10,
            pady=4,
            font=("Malgun Gothic", 9, "bold"),
        )
        self.connection_badge.pack(side="right")

        self.canvas = tk.Canvas(
            self.building_panel,
            bg=PANEL,
            highlightthickness=0,
            width=430,
            height=560,
        )
        self.canvas.grid(row=1, column=0, sticky="nsew", padx=12, pady=(0, 12))

        right = tk.Frame(body, bg=BG)
        right.grid(row=0, column=1, sticky="nsew")
        right.grid_columnconfigure(0, weight=1)
        right.grid_rowconfigure(5, weight=1)

        self.build_status_cards(right)
        self.build_call_panel(right)
        self.build_log_panel(right)

    def build_status_cards(self, parent):
        operation = tk.Frame(parent, bg=PANEL, highlightthickness=1, highlightbackground=BORDER)
        operation.grid(row=0, column=0, sticky="ew")
        tk.Label(operation, text="현재 운행", bg=PANEL, fg=MUTED,
                 font=("Malgun Gothic", 10, "bold")).pack(anchor="w", padx=22, pady=(18, 2))
        self.operation_label = tk.Label(
            operation, textvariable=self.operation_var, bg=PANEL, fg=MUTED,
            font=("Malgun Gothic", 22, "bold"),
        )
        self.operation_label.pack(anchor="w", padx=22, pady=(2, 3))
        tk.Label(operation, textvariable=self.operation_detail_var, bg=PANEL, fg=MUTED,
                 font=("Malgun Gothic", 10)).pack(anchor="w", padx=22, pady=(0, 18))
        self.state_card = operation
        self.state_value = self.operation_label

        cards = tk.Frame(parent, bg=BG)
        cards.grid(row=1, column=0, sticky="ew", pady=(14, 0))
        for column in range(3):
            cards.grid_columnconfigure(column, weight=1)

        self.make_card(cards, 0, "현재 층", self.floor_var, CYAN)
        self.make_card(cards, 1, "목표 층", self.target_var, YELLOW)
        self.make_card(cards, 2, "현재 시각", self.time_var, TEXT)

        env = tk.Frame(parent, bg=PANEL, highlightthickness=1, highlightbackground=BORDER)
        env.grid(row=2, column=0, sticky="ew", pady=(14, 0))
        for column in range(3):
            env.grid_columnconfigure(column, weight=1)
        self.make_metric(env, 0, "온도", self.temp_var, "🌡")
        self.make_metric(env, 1, "습도", self.hum_var, "💧")
        self.make_metric(env, 2, "실내 조명", self.lamp_var, "💡")

    def make_card(self, parent, column, caption, variable, color):
        frame = tk.Frame(parent, bg=PANEL, highlightthickness=1, highlightbackground=BORDER)
        frame.grid(row=0, column=column, sticky="nsew", padx=(0 if column == 0 else 5, 0))
        tk.Label(frame, text=caption, bg=PANEL, fg=MUTED,
                 font=("Malgun Gothic", 9)).pack(anchor="w", padx=14, pady=(12, 2))
        value = tk.Label(frame, textvariable=variable, bg=PANEL, fg=color,
                         font=("Malgun Gothic", 17, "bold"))
        value.pack(anchor="w", padx=14, pady=(0, 12))
        return frame, value

    def make_metric(self, parent, column, caption, variable, icon):
        box = tk.Frame(parent, bg=PANEL)
        box.grid(row=0, column=column, sticky="nsew", padx=12, pady=12)
        tk.Label(box, text=icon, bg=PANEL, fg=CYAN,
                 font=("Segoe UI Emoji", 17)).pack()
        tk.Label(box, text=caption, bg=PANEL, fg=MUTED,
                 font=("Malgun Gothic", 9)).pack()
        tk.Label(box, textvariable=variable, bg=PANEL, fg=TEXT,
                 font=("Malgun Gothic", 12, "bold")).pack(pady=(2, 0))

    def build_call_panel(self, parent):
        panel = tk.Frame(parent, bg=PANEL, highlightthickness=1, highlightbackground=BORDER)
        panel.grid(row=3, column=0, sticky="ew", pady=(14, 0))
        tk.Label(panel, text="자동 대기 운행", bg=PANEL, fg=MUTED,
                 font=("Malgun Gothic", 9, "bold")).pack(anchor="w", padx=16, pady=(12, 2))
        tk.Label(panel, textvariable=self.auto_floor_var, bg=PANEL, fg=TEXT,
                 font=("Malgun Gothic", 12, "bold")).pack(anchor="w", padx=16, pady=(0, 12))

    def build_log_panel(self, parent):
        self.log_toggle_button = tk.Button(
            parent, text="상세 통신 기록 보기 ▾", command=self.toggle_log,
            bg=BG, fg=MUTED, activebackground=BG, activeforeground=TEXT,
            relief="flat", anchor="w", cursor="hand2", font=("Malgun Gothic", 9),
        )
        self.log_toggle_button.grid(row=4, column=0, sticky="ew", pady=(10, 0))
        panel = tk.Frame(parent, bg=PANEL, highlightthickness=1, highlightbackground=BORDER)
        panel.grid(row=5, column=0, sticky="nsew", pady=(4, 0))
        panel.grid_rowconfigure(1, weight=1)
        panel.grid_columnconfigure(0, weight=1)
        tk.Label(panel, text="통신 기록", bg=PANEL, fg=TEXT,
                 font=("Malgun Gothic", 12, "bold")).grid(row=0, column=0, sticky="w", padx=14, pady=(12, 6))
        self.log = tk.Text(
            panel,
            height=7,
            bg="#f1efe8",
            fg=TEXT,
            insertbackground=TEXT,
            relief="flat",
            font=("Consolas", 9),
            state="disabled",
        )
        self.log.grid(row=1, column=0, sticky="nsew", padx=12, pady=(0, 12))
        self.log_panel = panel
        self.log_panel.grid_remove()

    def toggle_log(self):
        self.log_visible = not self.log_visible
        if self.log_visible:
            self.log_panel.grid()
            self.log_toggle_button.configure(text="상세 통신 기록 접기 ▴")
        else:
            self.log_panel.grid_remove()
            self.log_toggle_button.configure(text="상세 통신 기록 보기 ▾")

    def floor_y(self, floor):
        return {3: 75, 2: 235, 1: 395}.get(floor, 395)

    def draw_building(self):
        self.canvas.delete("all")
        width = max(self.canvas.winfo_width(), 420)
        shaft_left = width // 2 - 65
        shaft_right = width // 2 + 75
        self.shaft_left = shaft_left
        self.shaft_right = shaft_right

        self.canvas.create_rectangle(shaft_left, 42, shaft_right, 540, fill=SHAFT, outline="#928f87", width=2)
        self.floor_lights = {}
        self.floor_buttons = []
        for floor in (3, 2, 1):
            y = self.floor_y(floor)
            self.canvas.create_line(30, y + 115, width - 30, y + 115, fill=BORDER, width=2)
            button = tk.Button(
                self.canvas, text=f"{floor}층 호출",
                command=lambda selected=floor: self.call_floor(selected),
                state="disabled", bg=PANEL_2, disabledforeground="#9a9994", fg=TEXT,
                activebackground=CYAN, activeforeground="white", relief="flat",
                padx=10, pady=8, font=("Malgun Gothic", 10, "bold"), cursor="hand2",
            )
            self.canvas.create_window(62, y + 50, window=button, width=100)
            self.floor_buttons.append(button)
            self.canvas.create_text(width - 48, y + 38, text=f"{floor}층 위치", fill=MUTED,
                                    font=("Malgun Gothic", 8))
            light = self.canvas.create_oval(width - 60, y + 55, width - 36, y + 79,
                                            fill=SENSOR_OFF, outline="")
            self.floor_lights[floor] = light

        self.target_marker = self.canvas.create_rectangle(
            shaft_left - 7, self.floor_y(1) - 7, shaft_right + 7, self.floor_y(1) + 105,
            outline=YELLOW, width=2, dash=(5, 5), state="hidden"
        )
        self.car = self.canvas.create_rectangle(
            shaft_left + 12, self.car_y, shaft_right - 12, self.car_y + 90,
            fill=CYAN, outline="#173c66", width=2
        )
        self.car_floor_text = self.canvas.create_text(
            width // 2, self.car_y + 34, text="-", fill="white",
            font=("Malgun Gothic", 24, "bold")
        )
        self.car_state_text = self.canvas.create_text(
            width // 2, self.car_y + 65, text="OFFLINE", fill="#dce8f5",
            font=("Malgun Gothic", 9, "bold")
        )

    def refresh_ports(self):
        if list_ports is None:
            self.port_combo["values"] = []
            return
        ports = [port.device for port in list_ports.comports()]
        self.port_combo["values"] = ports
        if ports and self.port_var.get() not in ports:
            self.port_var.set(ports[0])

    def toggle_connection(self):
        if self.worker:
            self.disconnect()
            return
        if serial is None:
            messagebox.showerror("pyserial 필요", "명령창에서 pip install pyserial 을 실행해주세요.")
            return
        if not self.port_var.get():
            messagebox.showwarning("포트 선택", "STM32가 연결된 COM 포트를 선택해주세요.")
            return
        try:
            self.worker = SerialWorker(self.port_var.get(), self.rx_queue)
            self.last_status_time = 0
            self.connection_var.set("연결됨")
            self.operation_var.set("보드 응답 대기 중")
            self.operation_detail_var.set("엘리베이터 상태를 확인하고 있습니다")
            self.connection_badge.configure(bg="#dce9df", fg=GREEN)
            self.connect_button.configure(text="연결 해제", bg=RED, fg="white")
            for button in self.floor_buttons:
                button.configure(state="normal")
            self.stop_button.configure(state="normal", bg=RED)
            self.write_log("SYS", self.port_var.get() + " 연결")
            self.worker.send("PING\n")
        except (serial.SerialException, OSError) as error:
            messagebox.showerror("연결 실패", str(error))

    def disconnect(self):
        if self.worker:
            self.worker.close()
        self.worker = None
        self.last_status_time = 0
        self.connection_var.set("연결 안 됨")
        self.connection_badge.configure(bg="#ead8d4", fg=RED)
        self.connect_button.configure(text="연결", bg=CYAN, fg="white")
        for button in self.floor_buttons:
            button.configure(state="disabled")
        self.stop_button.configure(state="disabled", bg="#d8cbc7")
        self.state = "OFFLINE"
        self.state_var.set("OFFLINE")
        self.operation_var.set("보드 연결 대기 중")
        self.operation_detail_var.set("COM 포트를 선택한 뒤 연결을 눌러주세요")
        self.operation_label.configure(fg=MUTED)
        self.write_log("SYS", "연결 해제")

    def call_floor(self, floor):
        if not self.worker:
            return
        command = f"CALL:{floor}\n"
        try:
            self.worker.send(command)
            self.operation_var.set(f"{floor}층 호출 요청 전송")
            self.operation_detail_var.set("보드의 운행 응답을 기다리는 중입니다")
            self.write_log("TX", command.strip())
        except (serial.SerialException, OSError) as error:
            self.write_log("ERR", str(error))
            self.disconnect()

    def emergency_stop(self):
        if not self.worker:
            return
        try:
            self.worker.send("STOP\n")
            self.operation_var.set("■ 긴급 정지 요청")
            self.operation_detail_var.set("모터를 정지하고 있습니다")
            self.write_log("TX", "STOP")
        except (serial.SerialException, OSError) as error:
            self.write_log("ERR", str(error))
            self.disconnect()

    def poll_serial(self):
        while True:
            try:
                line = self.rx_queue.get_nowait()
            except queue.Empty:
                break
            if line.startswith("CONNECTION_ERROR,"):
                self.write_log("ERR", line.split(",", 1)[1])
                self.disconnect()
            else:
                if not line.startswith("STATUS,"):
                    self.write_log("RX", line)
                self.handle_line(line)
        self.root.after(50, self.poll_serial)

    def handle_line(self, line):
        if not line.startswith("STATUS,"):
            return
        values = {}
        for item in line.split(",")[1:]:
            if "=" in item:
                key, value = item.split("=", 1)
                values[key] = value

        self.last_status_time = time.time()
        self.connection_var.set("연결됨")
        self.connection_badge.configure(bg="#dce9df", fg=GREEN)
        self.current_floor = self.to_int(values.get("F"), 0)
        self.target_floor = self.to_int(values.get("T"), 0)
        self.state = values.get("S", "OFFLINE")
        self.sensor_bits = values.get("SENS", "000")

        self.floor_var.set(str(self.current_floor) if self.current_floor else "-")
        self.target_var.set(str(self.target_floor) if self.target_floor else "-")
        self.state_var.set({"IDLE": "정지", "UP": "상승 ↑", "DOWN": "하강 ↓", "FAULT": "오류"}.get(self.state, self.state))

        temp = self.to_int(values.get("TEMP"), -1)
        hum = self.to_int(values.get("HUM"), -1)
        self.temp_var.set(f"{temp} °C" if temp >= 0 else "-- °C")
        self.hum_var.set(f"{hum} %" if hum >= 0 else "-- %")
        self.light_var.set(values.get("LIGHT", "----"))
        self.lamp_var.set("켜짐" if values.get("LAMP") == "1" else "꺼짐")

        clock_valid = values.get("CLOCK") == "1"
        hour = self.to_int(values.get("H"), 0)
        if clock_valid:
            self.time_var.set(
                f"{hour:02d}:"
                f"{self.to_int(values.get('M'), 0):02d}:"
                f"{self.to_int(values.get('SEC'), 0):02d}"
            )
            if 7 <= hour < 10:
                self.auto_floor_var.set("시간대별 자동 대기층: 1층")
            elif 10 <= hour < 17:
                self.auto_floor_var.set("시간대별 자동 대기층: 2층")
            elif 17 <= hour < 21:
                self.auto_floor_var.set("시간대별 자동 대기층: 3층")
            else:
                self.auto_floor_var.set("시간대별 자동 대기: 운영 시간 외")
        else:
            self.time_var.set("--:--:--")
            self.auto_floor_var.set("시간대별 자동 대기층: 시계 확인 중")

        self.update_operation_display()
        self.update_state_colors()
        self.update_sensor_lights()
        self.update_call_buttons()
        self.update_car_target()

    @staticmethod
    def to_int(value, default):
        try:
            return int(value)
        except (TypeError, ValueError):
            return default

    def update_state_colors(self):
        color = {"IDLE": GREEN, "UP": CYAN, "DOWN": CYAN, "FAULT": RED}.get(self.state, MUTED)
        self.state_value.configure(fg=color)
        if self.state == "FAULT":
            self.state_card.configure(highlightbackground=RED)
        else:
            self.state_card.configure(highlightbackground=BORDER)

    def update_operation_display(self):
        current = f"{self.current_floor}층" if self.current_floor else "위치 확인 중"
        target = f"{self.target_floor}층" if self.target_floor else "-"

        if self.state == "UP":
            self.operation_var.set(f"▲ {target}으로 상승 중")
            self.operation_detail_var.set(f"현재 {current}  ·  목표 {target}")
        elif self.state == "DOWN":
            self.operation_var.set(f"▼ {target}으로 하강 중")
            self.operation_detail_var.set(f"현재 {current}  ·  목표 {target}")
        elif self.state == "FAULT":
            self.operation_var.set("⚠ 운행 오류가 발생했습니다")
            self.operation_detail_var.set("층 위치 센서와 모터 상태를 확인해주세요")
        elif self.current_floor:
            self.operation_var.set(f"● {self.current_floor}층 대기 중")
            self.operation_detail_var.set("원하는 층의 호출 버튼을 눌러주세요")
        else:
            self.operation_var.set("엘리베이터 위치 확인 중")
            self.operation_detail_var.set("위치 센서 신호를 기다리고 있습니다")

    def update_call_buttons(self):
        for floor, button in zip((3, 2, 1), self.floor_buttons):
            if self.state in ("UP", "DOWN") and floor == self.target_floor:
                button.configure(bg=YELLOW, fg="white")
            elif self.state == "IDLE" and floor == self.current_floor:
                button.configure(bg=GREEN, fg="white")
            else:
                button.configure(bg=PANEL_2, fg=TEXT)

    def update_sensor_lights(self):
        bits = self.sensor_bits.rjust(3, "0")[-3:]
        for index, floor in enumerate((1, 2, 3)):
            active = bits[index] == "1"
            self.canvas.itemconfigure(self.floor_lights[floor], fill=GREEN if active else SENSOR_OFF)

    def update_car_target(self):
        if self.state in ("UP", "DOWN") and self.target_floor:
            self.car_target_y = self.floor_y(self.target_floor)
            y = self.floor_y(self.target_floor)
            self.canvas.coords(self.target_marker, self.shaft_left - 7, y - 7, self.shaft_right + 7, y + 97)
            self.canvas.itemconfigure(self.target_marker, state="normal")
        elif self.current_floor:
            self.car_target_y = self.floor_y(self.current_floor)
            self.canvas.itemconfigure(self.target_marker, state="hidden")

    def animate(self):
        difference = self.car_target_y - self.car_y
        if abs(difference) > 1:
            step = max(-4, min(4, difference))
            self.car_y += step
        else:
            self.car_y = self.car_target_y

        self.canvas.coords(self.car, self.shaft_left + 12, self.car_y, self.shaft_right - 12, self.car_y + 90)
        center_x = (self.shaft_left + self.shaft_right) // 2
        self.canvas.coords(self.car_floor_text, center_x, self.car_y + 34)
        self.canvas.coords(self.car_state_text, center_x, self.car_y + 65)
        self.canvas.itemconfigure(self.car_floor_text, text=str(self.current_floor) if self.current_floor else "-")
        self.canvas.itemconfigure(self.car_state_text, text=self.state)
        self.root.after(40, self.animate)

    def check_connection(self):
        if self.worker and self.last_status_time and time.time() - self.last_status_time > 3:
            self.connection_var.set("응답 지연")
            self.connection_badge.configure(bg="#f2e4c9", fg=YELLOW)
        self.root.after(1000, self.check_connection)

    def write_log(self, kind, message):
        self.log.configure(state="normal")
        self.log.insert("end", f"[{time.strftime('%H:%M:%S')}] {kind:<3} {message}\n")
        self.log.see("end")
        self.log.configure(state="disabled")

    def on_close(self):
        if self.worker:
            self.worker.close()
        self.root.destroy()


if __name__ == "__main__":
    window = tk.Tk()
    ElevatorGUI(window)
    window.mainloop()

