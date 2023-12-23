<template>
	<view>
		<uni-card style="padding-top: 12rpx;">
			<view class="uni-input-wrapper">
				<input 
					:value="value" @input="valueInput" maxlength="14"
					class="uni-input" focus type="digit" placeholder="输入需要转换的金额"  />
				<text class="uni-icon" v-if="showClearIcon" @click="clearIcon">
					<u-icon name="close-circle" size="40" color="#909399"></u-icon>
				</text>
			</view>
		</uni-card>
		<u-divider type="primary" borderColor="success" halfWidth="95%">转换结果</u-divider>
		<uni-card style="padding-top: 12rpx;">
			<view class="uni-input-wrapper" >
				<!-- #ifdef H5 -->
				<input
					@click="copyToClipboard"
					class="uni-input" :value="result" readonly placeholder="点击复制结果到粘贴板"  />
				<!-- #endif -->
				<!-- #ifndef H5 -->
				<input
				   	@click="copyToClipboard"
				   	class="uni-input" :value="result" disabled placeholder="点击复制结果到粘贴板"  />
				<!-- #endif -->
			</view>
		</uni-card>
	</view>
</template>

<script>
	import { convertCurrency } from "./lib"
	export default {
		data() {
			return {
				result: '',
				value: '',
				showClearIcon: false,
			}
		},
		methods: {
			valueInput: function(event) {
			    this.value = event.detail.value.trim();
				// 判断清除按钮是否显示
			    if (this.value.length > 0) {
			        this.showClearIcon = true;
			    } else {
			        this.showClearIcon = false;
			    }
				// 转成大写
				let v = this.value;
				if ( v != "") {
				  // 去掉空格 去掉 `,` (有使用 ,做分隔展示的情况 )
				  v = v.replace(/,/g,'').replace(/\s/g,'');
				  // 判断是否是 全数字
				  if(/^[0-9\.]+$/.test(v)) {
					this.result = convertCurrency(v);
				  }
				}
			},
			clearIcon: function() {
			    this.value = '';
				this.result = '';
			    this.showClearIcon = false;
			},
			copyToClipboard: function() {
				if(this.result != '') {
					uni.setClipboardData({
						data: this.result, // 当前内容
						success: () => {
							uni.showToast({
								title: '结果已复制'
							})
							// 获取剪切板内容
							// uni.getClipboardData({
							// 	success: () => {
							// 		uni.showToast({
							// 			title: '结果已复制'
							// 		})
							// 	},
							// 	fail: () => {

							// 	}
							// });
						},
						fail() {
							uni.showToast({
								title: '复制失败'
							})
						}
					});
				}
			}
		}
	}
</script>

<style>
    .uni-input-wrapper {
        /* #ifndef APP-NVUE */
        display: flex;
        /* #endif */
        padding: 8px 13px;
        flex-direction: row;
        flex-wrap: nowrap;
        background-color: #FFFFFF;
    }
	.uni-input {
	    height: 28px;
	    line-height: 28px;
	    font-size: 15px;
	    padding: 0px;
	    flex: 1;
	    background-color: #FFFFFF;
	}
	
	.uni-icon {
	    font-family: uniicons;
	    font-size: 24px;
	    font-weight: normal;
	    font-style: normal;
	    width: 24px;
	    height: 24px;
	    line-height: 24px;
	    color: #999999;
	}
</style>
