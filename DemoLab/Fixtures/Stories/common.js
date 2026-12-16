// SPDX-License-Identifier: AGPL-3.0-only
const params = new URLSearchParams(location.search);
const {locale,source,film} = window.storyArgs || {locale:params.get('lang')||'ko',source:params.get('from')||'en',film:params.get('film')||''};
const by = id=>document.getElementById(id);
const english = source==='en';
document.documentElement.lang=source;
function report(state,extra={}) {
  document.documentElement.dataset.state=state;
  const rect=id=>by(id)?.getBoundingClientRect().toJSON();
  const props={state,film,source,locale,time:performance.now(),panel:rect('target'),book:rect('book'),key:rect('key'),...extra};
  window.webkit?.messageHandlers?.source?.postMessage(JSON.stringify(props));
}
function notebook(kind) {
  const labels={
    en:['Notebook','All notes','Equipment','Reading','Camera controls','A line to remember','Open notes','Today','Travel journal'],
    ko:['메모','모든 메모','촬영 장비','독서 노트','카메라 사용법','기억해 두고 싶은 문장','메모 열기','오늘','여행 잡지'],
    ja:['メモ','すべてのメモ','撮影機材','読書ノート','カメラの使い方','覚えておきたい一節','メモを開く','今日','旅の雑誌'],
    'zh-Hans':['备忘录','全部备忘录','摄影器材','读书笔记','相机使用方法','想记住的句子','打开备忘录','今天','旅行杂志'],
    'zh-Hant':['備忘錄','所有備忘錄','攝影器材','閱讀筆記','相機操作方式','想記下的句子','開啟備忘錄','今天','旅遊雜誌']
  }[locale];
  const camera=kind==='image';
  const mark='<svg width="27" height="27" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><rect x="4" y="3" width="19" height="20" rx="4"/><path d="M4 9h19M9 14h9M9 18h5"/></svg>';
  by('book').innerHTML=mark+labels[6];
  document.body.insertAdjacentHTML('beforeend','<section id="notebook" hidden><aside><div class="logo">'+mark+labels[0]+'</div>'+
    [1,2,3].map(i=>'<div class="folder '+(i===(camera?2:3)?'active':'')+'">'+labels[i]+'<span>'+['','17','4','9'][i]+'</span></div>').join('')+
    '</aside><article id="paper"><div class="date">'+labels[7]+'</div><h2>'+labels[camera?4:5]+'</h2><div id="sheet"><span class="insertion"></span></div></article></section>');
  by('book').onclick=()=>{by('notebook').hidden=false;report('notebook')};
  window.receivePaste=async value=>{
    if(by('notebook').hidden)throw new Error('No active note');
    if(camera) {
      const image=new Image();image.src=value;await image.decode();by('sheet').replaceChildren(image);
      report('pasted',{width:image.naturalWidth,height:image.naturalHeight});
    } else {
      const text=document.createElement('div');text.textContent=value;text.className='quotation'+(value.length>120?' long':'');text.lang=source;
      const cite=document.createElement('div');cite.className='citation';cite.textContent=labels[8]+'    /    06';
      by('sheet').replaceChildren(text,cite);report('pasted',{length:value.length});
    }
    return true;
  }
}
