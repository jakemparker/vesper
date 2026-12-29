/** Vesper's wordmark (brand/vesper-wordmark.svg). Handy's name and props are
 * kept so updates merge cleanly. */
const HandyTextLogo = ({
  width,
  height,
  className,
}: {
  width?: number;
  height?: number;
  className?: string;
}) => {
  return (
    <svg
      width={width}
      height={height}
      className={className}
      viewBox="0 0 1182 176"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
    >
      <defs>
        <linearGradient id="vesper-v" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#5ef0e4" />
          <stop offset=".5" stopColor="#46b4dc" />
          <stop offset="1" stopColor="#2f74d6" />
        </linearGradient>
      </defs>
      <path
        d="M0 0H44L101 114L79 160ZM394 0H282C249 0 234 17 234 48V127C234 158 249 175 282 175H394V139H290Q274 139 274 123V104H381.5V70H274V52Q274 35 290 35H394ZM582 0H474C436 0 418 18 418 52C418 87 436 104 474 104H539Q555 104 555 121.500Q555 139 539 139H422V175H542C578 175 594 157 594 122C594 87 578 70 542 70H474Q458 70 458 52Q458 35 474 35H582ZM619 0H729C769 0 791 22 791 60C791 100 769 122 729 122H659V175H619V87H727Q751 87 751 61Q751 35 727 35H619ZM974 0H862C829 0 814 17 814 48V127C814 158 829 175 862 175H974V139H870Q854 139 854 123V104H961.5V70H854V52Q854 35 870 35H974ZM1003 0H1122C1158 0 1177 23 1177 60C1177 91 1162 110 1135 114L1182 175H1136L1089 118H1043V175H1003V82H1113Q1137 82 1137 59Q1137 36 1113 36H1003Z"
        className="logo-primary"
      />
      <path
        d="M176.500 0H222L142.500 157Q133 175 113 175Q98 176 91 172Q97 166 102 156Z"
        fill="url(#vesper-v)"
      />
    </svg>
  );
};

export default HandyTextLogo;
