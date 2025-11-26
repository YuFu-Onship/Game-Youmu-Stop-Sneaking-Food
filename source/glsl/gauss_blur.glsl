extern float sigma;
extern bool mode;
vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){
    if (sigma<=0){return Texel(tex,tc);}
    vec2 direction;
    if (mode){
        direction=vec2(1.0/love_ScreenSize.x,0.0);
    }else{
        direction=vec2(0.0,1.0/love_ScreenSize.y);
    }
    vec4 sum=vec4(0.0);
    float all_weight=0;
    int sample=int(ceil(sigma*3));
    for (int i=-sample; i<=sample; i++){
        float offset=float(i);
        float weight=exp(-offset*offset/(2*sigma*sigma));
        sum+=Texel(tex,tc+direction*offset)*weight;
        all_weight+=weight;
    }
    return sum/all_weight;
}