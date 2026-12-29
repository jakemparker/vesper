/** Vesper's mark (brand/vesper-mark.svg). Handy's name and props are kept so
 * updates merge cleanly. */
const HandyHand = ({
  width,
  height,
}: {
  width?: number | string;
  height?: number | string;
  // The sidebar passes a className for its icons; the mark ignores it.
  className?: string;
}) => (
  <svg
    width={width || 126}
    height={height || 135}
    viewBox="0 0 64 64"
    className="fill-current"
    xmlns="http://www.w3.org/2000/svg"
  >
    <path d="M5 28a3 3 0 0 1 6 0v8a3 3 0 0 1 -6 0ZM16 21a3 3 0 0 1 6 0v22a3 3 0 0 1 -6 0ZM42 21a3 3 0 0 1 6 0v22a3 3 0 0 1 -6 0ZM53 28a3 3 0 0 1 6 0v8a3 3 0 0 1 -6 0ZM25.25 5H38.75A2.75 2.75 0 0 1 38.75 10.5H37Q35 10.5 35 12.5V51.5Q35 53.5 37 53.5H38.75A2.75 2.75 0 0 1 38.75 59H25.25A2.75 2.75 0 0 1 25.25 53.5H27Q29 53.5 29 51.5V12.5Q29 10.5 27 10.5H25.25A2.75 2.75 0 0 1 25.25 5Z" />
  </svg>
);

export default HandyHand;
