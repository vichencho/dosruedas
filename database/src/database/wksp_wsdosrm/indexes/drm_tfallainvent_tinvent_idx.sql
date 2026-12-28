create index wksp_wsdosrm.drm_tfallainvent_tinvent_idx on
    wksp_wsdosrm.drm_tfallainvent (
        fallainvent_tinvent
    );


-- sqlcl_snapshot {"hash":"c32aae0046ee7fca6692762780ddfcb460faff2e","type":"INDEX","name":"DRM_TFALLAINVENT_TINVENT_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TFALLAINVENT_TINVENT_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TFALLAINVENT</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>FALLAINVENT_TINVENT</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}