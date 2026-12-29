/** The tray icon, from brand/tray/tray_*.svg; uses currentColor like a macOS template image. */
type TrayIconState = "idle" | "recording" | "transcribing";

const PATHS: Record<TrayIconState, string> = {
  idle: "M5 28a3 3 0 0 1 6 0v8a3 3 0 0 1 -6 0ZM16 21a3 3 0 0 1 6 0v22a3 3 0 0 1 -6 0ZM42 21a3 3 0 0 1 6 0v22a3 3 0 0 1 -6 0ZM53 28a3 3 0 0 1 6 0v8a3 3 0 0 1 -6 0ZM25.25 5H38.75A2.75 2.75 0 0 1 38.75 10.5H37Q35 10.5 35 12.5V51.5Q35 53.5 37 53.5H38.75A2.75 2.75 0 0 1 38.75 59H25.25A2.75 2.75 0 0 1 25.25 53.5H27Q29 53.5 29 51.5V12.5Q29 10.5 27 10.5H25.25A2.75 2.75 0 0 1 25.25 5Z",
  recording:
    "M32 1a31 31 0 1 1 0 62a31 31 0 1 1 0-62ZM10.25 29.75a2.75 2.75 0 0 1 5.5 0v4.5a2.75 2.75 0 0 1 -5.5 0ZM19.75 22.75a2.75 2.75 0 0 1 5.5 0v18.5a2.75 2.75 0 0 1 -5.5 0ZM29.25 15.75a2.75 2.75 0 0 1 5.5 0v32.5a2.75 2.75 0 0 1 -5.5 0ZM38.75 22.75a2.75 2.75 0 0 1 5.5 0v18.5a2.75 2.75 0 0 1 -5.5 0ZM48.25 29.75a2.75 2.75 0 0 1 5.5 0v4.5a2.75 2.75 0 0 1 -5.5 0Z",
  transcribing:
    "M32 1a31 31 0 1 1 0 62a31 31 0 1 1 0-62ZM13.75 22h14.5a2.75 2.75 0 0 1 0 5.5h-14.5a2.75 2.75 0 0 1 0 -5.5ZM13.75 36.5h8.5a2.75 2.75 0 0 1 0 5.5h-8.5a2.75 2.75 0 0 1 0 -5.5ZM37 14H47A2.5 2.5 0 0 1 47 19H46.25Q44.75 19 44.75 20.5V43.5Q44.75 45 46.25 45H47A2.5 2.5 0 0 1 47 50H37A2.5 2.5 0 0 1 37 45H37.75Q39.25 45 39.25 43.5V20.5Q39.25 19 37.75 19H37A2.5 2.5 0 0 1 37 14Z",
};

const TrayIcon = ({
  state,
  size,
}: {
  state: TrayIconState;
  size: number | string;
}) => (
  <svg
    width={size}
    height={size}
    viewBox="0 0 64 64"
    className="fill-current"
    xmlns="http://www.w3.org/2000/svg"
  >
    <path fillRule="evenodd" d={PATHS[state]} />
  </svg>
);

export default TrayIcon;
