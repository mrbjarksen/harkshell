use chrono::{DateTime, Local, Timelike};

use iced::Task;
use iced::futures;
use iced::futures::SinkExt;
use iced::stream;
use iced::widget;

use iced_layershell::build_pattern::{MainSettings, daemon};
use iced_layershell::reexport::Anchor;
use iced_layershell::settings::{LayerShellSettings, StartMode};
use iced_layershell::to_layer_message;

use tokio::time::{Duration, sleep};

pub fn main() -> Result<(), iced_layershell::Error> {
    daemon(Hud::namespace, Hud::update, Hud::view, Hud::remove_id)
        .subscription(Hud::subscription)
        .settings(MainSettings {
            layer_settings: LayerShellSettings {
                size: Some((0, 20)),
                exclusive_zone: 20,
                anchor: Anchor::Top | Anchor::Left | Anchor::Right,
                start_mode: StartMode::AllScreens,
                ..Default::default()
            },
            ..Default::default()
        })
        .run_with(|| (Hud::new(), Task::none()))
}

#[derive(Debug, Default)]
struct Hud {
    time: DateTime<Local>,
}

#[to_layer_message(multi)]
#[derive(Debug, Clone)]
enum Message {
    NewSecond(DateTime<Local>),
}

impl Hud {
    fn new() -> Self {
        Self { time: Local::now() }
    }

    fn namespace(&self) -> String {
        String::from("HUD")
    }

    fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::NewSecond(time) => {
                self.time = time;
                Task::none()
            }
            _ => unreachable!(),
        }
    }

    fn view(&self, _id: iced::window::Id) -> iced::Element<'_, Message> {
        widget::text(format!("{}", self.time.format("%H:%M:%S.%9f"))).into()
    }

    fn remove_id(&mut self, _id: iced::window::Id) {}

    fn subscription(&self) -> iced::Subscription<Message> {
        iced::Subscription::run(clock).map(Message::NewSecond)
    }
}

fn clock() -> impl futures::Stream<Item = DateTime<Local>> {
    stream::channel(1, |mut output| async move {
        loop {
            let now = Local::now();
            let _ = tokio::join!(
                output.send(now),
                sleep(Duration::from_nanos(
                    1_000_000_000 - now.nanosecond() as u64 % 1_000_000_000
                ))
            );
        }
    })
}
